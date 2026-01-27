<script>
    import { onMount, afterUpdate } from "svelte";

    export let session;
    // export let feud;
    export let current_question;
    export let strikes = 0;
    export let multiplier = 1;

    const MAX_STRIKES = 3;

    // Strike overlay state
    let showStrikeOverlay = false;
    let strikeOverlayCount = 0;

    // Track previous values for detecting changes
    let previousStrikes = null;
    let previousRevealedAnswers = null;
    let previousQuestionId = null;
    let mounted = false;

    // Sound functions
    function playStrikeSound() {
        const sound = new Audio("/sounds/strike.mp3");
        sound.volume = 1.0;
        sound.play().catch((e) => console.log("Strike sound failed:", e));
    }

    function playRevealSound() {
        const sound = new Audio("/sounds/reveal.mp3");
        sound.volume = 1.0;
        sound.play().catch((e) => console.log("Reveal sound failed:", e));
    }

    onMount(() => {
        // Set initial tracking values (don't trigger on mount)
        previousStrikes = strikes;
        previousRevealedAnswers = new Set(session.revealed_answers || []);
        previousQuestionId = current_question?.id;
        mounted = true;
    });

    afterUpdate(() => {
        if (!mounted) return;

        // Check for question change (reset tracking)
        if (current_question?.id !== previousQuestionId) {
            previousQuestionId = current_question?.id;
            previousStrikes = 0;
            previousRevealedAnswers = new Set();
            return;
        }

        // Check for strike changes (only trigger on increase, not reset)
        if (previousStrikes !== null && strikes > previousStrikes) {
            triggerStrikeAnimation(strikes);
        }
        previousStrikes = strikes;

        // Check for new revealed answers
        const currentRevealed = new Set(session.revealed_answers || []);
        if (previousRevealedAnswers !== null) {
            for (const answerId of currentRevealed) {
                if (!previousRevealedAnswers.has(answerId)) {
                    playRevealSound();
                    break; // Only play once even if multiple revealed
                }
            }
        }
        previousRevealedAnswers = currentRevealed;
    });

    $: flippedCards = new Set(session.revealed_answers);

    function isRevealed(answerId) {
        return flippedCards.has(answerId);
    }

    function triggerStrikeAnimation(currentStrikes) {
        strikeOverlayCount = currentStrikes;
        showStrikeOverlay = true;

        // Play strike sound
        playStrikeSound();

        // Hide overlay after animation
        setTimeout(() => {
            showStrikeOverlay = false;
        }, 1500);
    }

    // Get actual answers only (no padding) for proper numbering
    $: realAnswers = current_question?.answers || [];

    // Pad to minimum 8, ensure even for display
    function getPaddedAnswers(answers) {
        if (!answers) return [];
        let qNum = answers.length;
        qNum = qNum < 8 ? 8 : qNum;
        qNum = qNum % 2 !== 0 ? qNum + 1 : qNum;

        const padded = [...answers];
        while (padded.length < qNum) {
            padded.push(null);
        }
        return padded;
    }

    $: paddedAnswers = getPaddedAnswers(realAnswers);
    $: halfwayPoint = Math.ceil(paddedAnswers.length / 2);

    // Track which number each answer should display
    // Only real answers get numbers, empty slots don't
    function getAnswerNumber(answer) {
        if (!answer) return null;
        const idx = realAnswers.findIndex((a) => a.id === answer.id);
        return idx >= 0 ? idx + 1 : null;
    }
</script>

<!-- Strike Overlay -->
{#if showStrikeOverlay}
    <div class="strike-overlay">
        <div class="strike-x-container">
            {#each Array(strikeOverlayCount) as _, i}
                <img
                    src="/images/X.png"
                    alt="Strike"
                    class="strike-x-image"
                    style="animation-delay: {i * 0.1}s"
                />
            {/each}
        </div>
    </div>
{/if}

<!-- Main wrapper with gradient background -->
<div
    class="min-h-screen w-full bg-gradient-to-b from-[#7dd3a8] to-[#14533c] p-5 box-border flex items-center justify-center relative"
>
    <!-- Multiplier Display (top right corner of screen) -->
    <div
        class="fixed top-5 right-5 w-[100px] h-[100px] bg-gradient-to-b from-[#fbbf24] via-[#f59e0b] via-[49%] to-[#d97706] border-[4px] border-white rounded-xl flex flex-col items-center justify-center shadow-[0_4px_20px_rgba(0,0,0,0.5)] z-50 max-sm:w-[70px] max-sm:h-[70px] max-sm:top-3 max-sm:right-3"
    >
        <div class="text-[12px] font-bold opacity-90 max-sm:text-[9px]">
            Round {session.current_position || 1}
        </div>
        <div class="text-[52px] font-bold leading-none max-sm:text-[36px]">
            x{multiplier}
        </div>
    </div>

    <!-- Game board with oval shape and circle pattern background -->
    <div
        class="game-board relative w-full max-w-[1100px] min-h-[700px] bg-[#14533c] border-[6px] border-[#0d3d2c] rounded-[40%/50%] px-[120px] py-[100px] pb-[80px] box-border shadow-[0_4px_30px_rgba(0,0,0,0.4),inset_0_0_60px_rgba(0,0,0,0.2)] max-md:px-[80px] max-md:py-[90px] max-md:pb-[60px] max-md:rounded-[30px] max-sm:px-5 max-sm:py-[80px] max-sm:pb-10 max-sm:rounded-[20px] max-sm:min-h-0"
        style="background-image: url('/images/feud-bg.svg'); background-repeat: repeat; background-position: center;"
    >
        <!-- Strike Display -->
        <div
            class="absolute top-[40px] right-[250px] flex gap-2 max-md:right-[80px] max-sm:top-[15px] max-sm:right-[15px] max-sm:gap-1"
        >
            {#each Array(MAX_STRIKES) as _, i}
                <div
                    class="strike-box w-[50px] h-[50px] border-[3px] border-[#555] rounded-lg flex items-center justify-center text-[32px] font-bold text-[#555] [text-shadow:none] transition-all duration-300 max-md:w-10 max-md:h-10 max-md:text-[26px] max-sm:w-8 max-sm:h-8 max-sm:text-[20px]"
                    class:strike-active={i < strikes}
                >
                    ✕
                </div>
            {/each}
        </div>

        <!-- Board Score (center top) -->
        <div
            class="score-box absolute top-[25px] left-1/2 -translate-x-1/2 w-[140px] h-[90px] border-[3px] border-white rounded-lg flex items-center justify-center text-[56px] font-bold text-white font-[Arial_Black,Helvetica,sans-serif] [text-shadow:2px_2px_4px_rgba(0,0,0,0.8)] shadow-[inset_0_2px_15px_rgba(0,0,0,0.4),0_4px_10px_rgba(0,0,0,0.3)] max-md:w-[110px] max-md:h-[70px] max-md:text-[44px] max-sm:w-[90px] max-sm:h-[60px] max-sm:text-[36px]"
        >
            {session.board_score * multiplier || 0}
        </div>

        <!-- Team 1 Score (left) -->
        <div
            class="score-box absolute top-1/2 -translate-y-1/2 left-[15px] w-[100px] h-[120px] border-[3px] border-white rounded-lg flex flex-col items-center justify-center p-[10px] text-white font-[Arial_Black,Helvetica,sans-serif] [text-shadow:2px_2px_4px_rgba(0,0,0,0.8)] shadow-[inset_0_2px_15px_rgba(0,0,0,0.4),0_4px_10px_rgba(0,0,0,0.3)] max-md:w-[70px] max-md:h-[90px] max-sm:w-[60px] max-sm:h-[80px]"
        >
            <div
                class="text-[42px] font-bold max-md:text-[32px] max-sm:text-[26px]"
            >
                {session.team1_score || 0}
            </div>
        </div>

        <!-- Team 2 Score (right) -->
        <div
            class="score-box absolute top-1/2 -translate-y-1/2 right-[15px] w-[100px] h-[120px] border-[3px] border-white rounded-lg flex flex-col items-center justify-center p-[10px] text-white font-[Arial_Black,Helvetica,sans-serif] [text-shadow:2px_2px_4px_rgba(0,0,0,0.8)] shadow-[inset_0_2px_15px_rgba(0,0,0,0.4),0_4px_10px_rgba(0,0,0,0.3)] max-md:w-[70px] max-md:h-[90px] max-sm:w-[60px] max-sm:h-[80px]"
        >
            <div
                class="text-[42px] font-bold max-md:text-[32px] max-sm:text-[26px]"
            >
                {session.team2_score || 0}
            </div>
        </div>

        <!-- Question Display -->
        <div
            class="bg-[#e8f5e9] border-2 border-[#0d3d2c] rounded-lg p-5 mb-5 min-h-[80px] flex items-center justify-center shadow-[inset_0_2px_15px_rgba(0,0,0,0.2)] max-sm:min-h-[60px] max-sm:p-[15px]"
        >
            <span
                class="font-[Arial,Helvetica,sans-serif] text-[24px] font-bold text-[#0d3d2c] text-center leading-[1.3] max-md:text-[20px] max-sm:text-[16px]"
                >{current_question?.text || "Waiting for question..."}</span
            >
        </div>

        <!-- Answer Cards -->
        <div class="flex gap-[10px] p-2 rounded max-sm:flex-col">
            <div class="flex-1 flex flex-col gap-[6px]">
                {#each paddedAnswers.slice(0, halfwayPoint) as answer}
                    <div
                        class="card-holder h-[54px] bg-black border-[3px] border-white rounded relative overflow-hidden"
                        class:empty={!answer}
                    >
                        {#if answer}
                            <div
                                class="card w-full h-full relative [transform-style:preserve-3d] transition-transform duration-[800ms] [transition-timing-function:cubic-bezier(0.175,0.885,0.32,1.275)]"
                                class:flipped={isRevealed(answer.id)}
                            >
                                <div
                                    class="card-front absolute w-full h-full [backface-visibility:hidden] flex items-center justify-center border-2 border-[#0d3d2c] box-border"
                                >
                                    <span
                                        class="card-number w-[38px] h-[38px] border-2 border-[#0d3d2c] rounded-full flex items-center justify-center font-[Arial_Black,Helvetica,sans-serif] text-[22px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.8)]"
                                        >{getAnswerNumber(answer)}</span
                                    >
                                </div>
                                <div
                                    class="card-back absolute w-full h-full [backface-visibility:hidden] flex items-center justify-between border-2 border-[#0d3d2c] box-border [transform:rotateX(180deg)] px-[10px]"
                                >
                                    <span
                                        class="font-[Arial,Helvetica,sans-serif] text-[20px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.8)] flex-1 text-left overflow-hidden text-ellipsis whitespace-nowrap max-sm:text-[16px]"
                                        >{answer.text}</span
                                    >
                                    <span
                                        class="answer-points min-w-[50px] h-full border-l-2 border-[#0d3d2c] flex items-center justify-center font-[Arial_Black,Helvetica,sans-serif] text-[20px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.8)] -mr-[10px] max-sm:text-[16px] max-sm:min-w-[40px]"
                                        >{answer.points}</span
                                    >
                                </div>
                            </div>
                        {:else}
                            <div
                                class="card-empty-bg w-full h-full border-2 border-[#0d3d2c] box-border"
                            ></div>
                        {/if}
                    </div>
                {/each}
            </div>
            <div class="flex-1 flex flex-col gap-[6px]">
                {#each paddedAnswers.slice(halfwayPoint) as answer}
                    <div
                        class="card-holder h-[54px] bg-black border-[3px] border-white rounded relative overflow-hidden"
                        class:empty={!answer}
                    >
                        {#if answer}
                            <div
                                class="card w-full h-full relative [transform-style:preserve-3d] transition-transform duration-[800ms] [transition-timing-function:cubic-bezier(0.175,0.885,0.32,1.275)]"
                                class:flipped={isRevealed(answer.id)}
                            >
                                <div
                                    class="card-front absolute w-full h-full [backface-visibility:hidden] flex items-center justify-center border-2 border-[#0d3d2c] box-border"
                                >
                                    <span
                                        class="card-number w-[38px] h-[38px] border-2 border-[#0d3d2c] rounded-full flex items-center justify-center font-[Arial_Black,Helvetica,sans-serif] text-[22px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.8)]"
                                        >{getAnswerNumber(answer)}</span
                                    >
                                </div>
                                <div
                                    class="card-back absolute w-full h-full [backface-visibility:hidden] flex items-center justify-between border-2 border-[#0d3d2c] box-border [transform:rotateX(180deg)] px-[10px]"
                                >
                                    <span
                                        class="font-[Arial,Helvetica,sans-serif] text-[20px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.8)] flex-1 text-left overflow-hidden text-ellipsis whitespace-nowrap max-sm:text-[16px]"
                                        >{answer.text}</span
                                    >
                                    <span
                                        class="answer-points min-w-[50px] h-full border-l-2 border-[#0d3d2c] flex items-center justify-center font-[Arial_Black,Helvetica,sans-serif] text-[20px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.8)] -mr-[10px] max-sm:text-[16px] max-sm:min-w-[40px]"
                                        >{answer.points}</span
                                    >
                                </div>
                            </div>
                        {:else}
                            <div
                                class="card-empty-bg w-full h-full border-2 border-[#0d3d2c] box-border"
                            ></div>
                        {/if}
                    </div>
                {/each}
            </div>
        </div>
    </div>
</div>

<style>
    /* Strike Overlay - Full screen X display */
    .strike-overlay {
        position: fixed;
        top: 0;
        left: 0;
        width: 100vw;
        height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        z-index: 9999;
        pointer-events: none;
        animation: overlay-fade 1.5s ease-out forwards;
    }

    @keyframes overlay-fade {
        0% {
            opacity: 0;
        }
        10% {
            opacity: 1;
        }
        70% {
            opacity: 1;
        }
        100% {
            opacity: 0;
        }
    }

    .strike-x-container {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 20px;
    }

    .strike-x-image {
        width: clamp(150px, 25vw, 300px);
        height: auto;
        animation: x-slam 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards;
        filter: drop-shadow(0 0 20px rgba(255, 0, 0, 0.8))
            drop-shadow(0 0 40px rgba(255, 0, 0, 0.5));
    }

    @keyframes x-slam {
        0% {
            transform: scale(3);
            opacity: 0;
        }
        50% {
            transform: scale(0.9);
        }
        75% {
            transform: scale(1.05);
        }
        100% {
            transform: scale(1);
            opacity: 1;
        }
    }

    /* Gradients that are complex to express in Tailwind */
    .score-box {
        background: linear-gradient(
            to bottom,
            #5cb88a 0%,
            #2d8a5e 49%,
            #2d9a68 50%,
            #14533c 100%
        );
    }

    .strike-box {
        background: linear-gradient(
            to bottom,
            #666 0%,
            #444 49%,
            #333 50%,
            #222 100%
        );
    }

    .strike-active {
        background: linear-gradient(
            to bottom,
            #ff6b6b 0%,
            #ee5a5a 49%,
            #dd4444 50%,
            #cc3333 100%
        ) !important;
        border-color: #fff !important;
        color: #fff !important;
        text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.8) !important;
        animation: strike-pop 0.3s ease;
    }

    @keyframes strike-pop {
        0% {
            transform: scale(1);
        }
        50% {
            transform: scale(1.3);
        }
        100% {
            transform: scale(1);
        }
    }

    .card-front {
        background: linear-gradient(
            to bottom,
            #5cb88a 0%,
            #2d8a5e 49%,
            #2d9a68 50%,
            #14533c 100%
        );
    }

    .card-number {
        background: linear-gradient(
            to bottom,
            #4aa87a 0%,
            #1d6a4e 49%,
            #158650 50%,
            #0d3627 100%
        );
    }

    .card-back {
        background: linear-gradient(
            to bottom,
            #c8e9d4 0%,
            #7dc9a0 17%,
            #4ab57d 50%,
            #2da066 51%,
            #35b074 59%,
            #45c98a 71%,
            #2da066 84%,
            #1a6b45 100%
        );
    }

    .answer-points {
        background: linear-gradient(
            to bottom,
            #a8ddc0 0%,
            #5cb88a 17%,
            #3aa06d 50%,
            #2d8a5e 51%,
            #35a06a 59%,
            #40b878 71%,
            #2d8a5e 84%,
            #145538 100%
        );
    }

    .card-empty-bg {
        background: linear-gradient(
            to bottom,
            #5cb88a 0%,
            #2d8a5e 49%,
            #2d9a68 50%,
            #14533c 100%
        );
    }

    /* Card flip animation */
    .card.flipped {
        transform: rotateX(180deg);
    }
</style>
