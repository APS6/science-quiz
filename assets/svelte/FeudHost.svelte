<script>
    export let live;
    export let session;
    // export let feud;
    export let current_question;
    export let strikes = 0;
    export let multiplier = 1;

    const MAX_STRIKES = 3;

    $: flippedCards = new Set(session.revealed_answers);

    function revealAnswer(answerId, points) {
        live.pushEvent(
            "reveal_answer",
            { answer_id: answerId, points: points },
            () => {},
        );
    }

    function awardPoints(team) {
        live.pushEvent("award_points", { team: team }, () => {});
    }

    function nextQuestion() {
        live.pushEvent("next_question", {}, () => {});
    }

    function addStrike() {
        if (strikes < MAX_STRIKES) {
            live.pushEvent("add_strike", {}, () => {});
        }
    }

    function resetStrikes() {
        live.pushEvent("reset_strikes", {}, () => {});
    }

    function isRevealed(answerId) {
        return flippedCards.has(answerId);
    }

    // Get answers - only real answers, no padding for host
    function getAnswers(answers) {
        if (!answers) return [];
        return answers;
    }

    // Split into two columns
    $: answers = getAnswers(current_question?.answers || []);
    $: halfwayPoint = Math.ceil(answers.length / 2);
    $: column1 = answers.slice(0, halfwayPoint);
    $: column2 = answers.slice(halfwayPoint);
</script>

<div
    class="min-h-screen w-full bg-gradient-to-b from-[#a7dfbc] to-[#14533c] p-5 box-border flex items-center justify-center relative"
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
        class="game-board relative w-full max-w-[1100px] min-h-[700px] bg-[#14533c] border-[6px] border-[#0d3627] rounded-[40%/50%] px-[140px] py-[100px] pb-[120px] box-border shadow-[0_8px_32px_rgba(0,0,0,0.4),inset_0_0_60px_rgba(0,0,0,0.2)] font-[Helvetica_Neue,Helvetica,Arial,sans-serif] text-white [text-shadow:2px_2px_4px_rgba(0,0,0,0.8)] max-md:px-[100px] max-md:py-[90px] max-md:pb-[110px] max-md:rounded-[30px] max-sm:px-5 max-sm:py-[80px] max-sm:pb-[120px] max-sm:rounded-[20px] max-sm:min-h-0"
        style="background-image: url('/images/feud-bg.svg'); background-repeat: repeat; background-position: center;"
    >
        <!-- Strike Display -->
        <div
            class="absolute top-[40px] right-[250px] flex gap-2 max-md:right-[100px] max-sm:top-[15px] max-sm:right-5 max-sm:gap-1"
        >
            {#each Array(MAX_STRIKES) as _, i}
                <div
                    class="w-[50px] h-[50px] bg-gradient-to-b from-[#666] via-[#444] to-[#222] border-[3px] border-[#555] rounded-lg flex items-center justify-center text-[32px] font-bold text-[#555] [text-shadow:none] transition-all duration-300 max-md:w-10 max-md:h-10 max-md:text-[26px] max-sm:w-8 max-sm:h-8 max-sm:text-[20px]"
                    class:strike-active={i < strikes}
                >
                    ✕
                </div>
            {/each}
        </div>

        <!-- Board Score (top center) -->
        <div
            class="absolute top-[30px] left-1/2 -translate-x-1/2 w-[140px] h-[90px] bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] via-[49%] to-[#14533c] border-[3px] border-white rounded-lg flex items-center justify-center text-[56px] font-bold shadow-[inset_0_2px_20px_rgba(0,0,0,0.4),0_4px_12px_rgba(0,0,0,0.3)] max-md:w-[100px] max-md:h-[70px] max-md:text-[40px] max-sm:w-[80px] max-sm:h-[55px] max-sm:text-[32px] max-sm:top-[15px]"
        >
            <span>{session.board_score * multiplier}</span>
        </div>

        <!-- Team 1 Score (left side) -->
        <div
            class="absolute top-1/2 -translate-y-1/2 left-5 w-[100px] h-[120px] bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] via-[49%] to-[#14533c] border-[3px] border-white rounded-lg flex flex-col items-center justify-center text-[42px] font-bold shadow-[inset_0_2px_20px_rgba(0,0,0,0.4),0_4px_12px_rgba(0,0,0,0.3)] max-md:w-[70px] max-md:h-[90px] max-md:text-[32px] max-md:left-[10px] max-sm:w-[50px] max-sm:h-[70px] max-sm:text-[24px]"
        >
            <span>{session.team1_score}</span>
        </div>

        <!-- Team 2 Score (right side) -->
        <div
            class="absolute top-1/2 -translate-y-1/2 right-5 w-[100px] h-[120px] bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] via-[49%] to-[#14533c] border-[3px] border-white rounded-lg flex flex-col items-center justify-center text-[42px] font-bold shadow-[inset_0_2px_20px_rgba(0,0,0,0.4),0_4px_12px_rgba(0,0,0,0.3)] max-md:w-[70px] max-md:h-[90px] max-md:text-[32px] max-md:right-[10px] max-sm:w-[50px] max-sm:h-[70px] max-sm:text-[24px]"
        >
            <span>{session.team2_score}</span>
        </div>

        <!-- Question -->
        <div
            class="w-full min-h-[80px] bg-[#e8f5ec] border-2 border-[#0d3627] rounded-md p-4 px-5 mb-5 box-border flex items-center justify-center text-center text-[24px] font-semibold text-[#0d3627] [text-shadow:none] shadow-[inset_0_2px_15px_rgba(0,0,0,0.15)] max-md:text-[20px] max-md:min-h-[60px] max-sm:text-[16px] max-sm:min-h-[50px] max-sm:p-3"
        >
            <span>{current_question?.text || "Loading question..."}</span>
        </div>

        <!-- Answer Columns - Host always sees answers -->
        <div class="flex gap-2 p-[6px] rounded max-sm:flex-col">
            <div class="flex-1 flex flex-col gap-[6px]">
                {#each column1 as answer, index}
                    <div
                        class="answer-card relative h-[54px] border-[3px] border-white rounded flex items-center px-3 gap-[10px] transition-all duration-200 max-sm:h-12 max-sm:px-2"
                        class:revealed={isRevealed(answer.id)}
                        class:clickable={!isRevealed(answer.id)}
                        on:click={() =>
                            !isRevealed(answer.id) &&
                            revealAnswer(answer.id, answer.points)}
                        on:keydown={(e) =>
                            e.key === "Enter" &&
                            !isRevealed(answer.id) &&
                            revealAnswer(answer.id, answer.points)}
                        role="button"
                        tabindex={!isRevealed(answer.id) ? 0 : -1}
                    >
                        <span
                            class="w-8 h-8 bg-gradient-to-b from-[#4aa87a] via-[#1d6a4e] via-[49%] to-[#0d3627] border-2 border-[#0d3627] rounded-full flex items-center justify-center text-[18px] font-bold shrink-0 max-sm:w-[26px] max-sm:h-[26px] max-sm:text-[14px]"
                            >{index + 1}</span
                        >
                        <span
                            class="text-[18px] font-semibold flex-1 text-left overflow-hidden text-ellipsis whitespace-nowrap max-sm:text-[14px]"
                            >{answer.text}</span
                        >
                        <span
                            class="w-[45px] h-[38px] flex items-center justify-center text-[20px] font-bold bg-gradient-to-b from-[#a8ddc0] via-[#5cb88a] via-[17%] to-[#145538] border-2 border-[#0d3627] rounded shrink-0 max-sm:text-[16px] max-sm:w-[38px] max-sm:h-8"
                            >{answer.points}</span
                        >
                        {#if isRevealed(answer.id)}
                            <div
                                class="absolute -top-2 -right-2 w-6 h-6 bg-[#22c55e] border-2 border-white rounded-full flex items-center justify-center text-[14px] font-bold text-white shadow-[0_2px_6px_rgba(0,0,0,0.3)]"
                            >
                                ✓
                            </div>
                        {/if}
                    </div>
                {/each}
            </div>
            <div class="flex-1 flex flex-col gap-[6px]">
                {#each column2 as answer, index}
                    <div
                        class="answer-card relative h-[54px] border-[3px] border-white rounded flex items-center px-3 gap-[10px] transition-all duration-200 max-sm:h-12 max-sm:px-2"
                        class:revealed={isRevealed(answer.id)}
                        class:clickable={!isRevealed(answer.id)}
                        on:click={() =>
                            !isRevealed(answer.id) &&
                            revealAnswer(answer.id, answer.points)}
                        on:keydown={(e) =>
                            e.key === "Enter" &&
                            !isRevealed(answer.id) &&
                            revealAnswer(answer.id, answer.points)}
                        role="button"
                        tabindex={!isRevealed(answer.id) ? 0 : -1}
                    >
                        <span
                            class="w-8 h-8 bg-gradient-to-b from-[#4aa87a] via-[#1d6a4e] via-[49%] to-[#0d3627] border-2 border-[#0d3627] rounded-full flex items-center justify-center text-[18px] font-bold shrink-0 max-sm:w-[26px] max-sm:h-[26px] max-sm:text-[14px]"
                            >{halfwayPoint + index + 1}</span
                        >
                        <span
                            class="text-[18px] font-semibold flex-1 text-left overflow-hidden text-ellipsis whitespace-nowrap max-sm:text-[14px]"
                            >{answer.text}</span
                        >
                        <span
                            class="w-[45px] h-[38px] flex items-center justify-center text-[20px] font-bold bg-gradient-to-b from-[#a8ddc0] via-[#5cb88a] via-[17%] to-[#145538] border-2 border-[#0d3627] rounded shrink-0 max-sm:text-[16px] max-sm:w-[38px] max-sm:h-8"
                            >{answer.points}</span
                        >
                        {#if isRevealed(answer.id)}
                            <div
                                class="absolute -top-2 -right-2 w-6 h-6 bg-[#22c55e] border-2 border-white rounded-full flex items-center justify-center text-[14px] font-bold text-white shadow-[0_2px_6px_rgba(0,0,0,0.3)]"
                            >
                                ✓
                            </div>
                        {/if}
                    </div>
                {/each}
            </div>
        </div>

        <!-- Control Buttons -->
        <div
            class="absolute bottom-[50px] left-1/2 -translate-x-1/2 flex gap-2 max-md:flex-wrap max-md:justify-center max-md:gap-[6px] max-sm:bottom-[25px] max-sm:px-[10px]"
        >
            <button
                class="h-[50px] px-6 text-[16px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.6)] bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] via-[49%] to-[#14533c] border-[3px] border-white cursor-pointer shadow-[0_4px_12px_rgba(0,0,0,0.3)] transition-all duration-200 hover:brightness-[1.15] hover:-translate-y-0.5 active:translate-y-0 active:brightness-95 rounded-l-[30px] rounded-r-none max-md:h-11 max-md:px-4 max-md:text-[14px] max-sm:h-10 max-sm:px-3 max-sm:text-[12px] max-sm:rounded-l-[20px]"
                on:click={() => awardPoints(1)}
            >
                Award Team 1
            </button>
            <button
                class="h-[50px] px-6 text-[16px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.6)] bg-gradient-to-b from-[#ff6b6b] via-[#ee5a5a] via-[49%] to-[#cc3333] border-[3px] border-white cursor-pointer shadow-[0_4px_12px_rgba(0,0,0,0.3)] transition-all duration-200 hover:brightness-[1.15] hover:-translate-y-0.5 active:translate-y-0 active:brightness-95 rounded max-md:h-11 max-md:px-4 max-md:text-[14px] max-sm:h-10 max-sm:px-3 max-sm:text-[12px]"
                on:click={addStrike}
            >
                Strike
            </button>
            <button
                class="h-[50px] px-4 text-[14px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.6)] bg-gradient-to-b from-[#888] via-[#666] via-[49%] to-[#444] border-[3px] border-white cursor-pointer shadow-[0_4px_12px_rgba(0,0,0,0.3)] transition-all duration-200 hover:brightness-[1.15] hover:-translate-y-0.5 active:translate-y-0 active:brightness-95 rounded max-md:h-11 max-md:px-4 max-md:text-[14px] max-sm:h-10 max-sm:px-3 max-sm:text-[12px]"
                on:click={resetStrikes}
            >
                Clear
            </button>
            <button
                class="h-[50px] px-6 text-[16px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.6)] bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] via-[49%] to-[#14533c] border-[3px] border-white cursor-pointer shadow-[0_4px_12px_rgba(0,0,0,0.3)] transition-all duration-200 hover:brightness-[1.15] hover:-translate-y-0.5 active:translate-y-0 active:brightness-95 rounded max-md:h-11 max-md:px-4 max-md:text-[14px] max-sm:h-10 max-sm:px-3 max-sm:text-[12px]"
                on:click={() => nextQuestion()}
            >
                Next Question
            </button>
            <button
                class="h-[50px] px-6 text-[16px] font-bold text-white [text-shadow:1px_1px_3px_rgba(0,0,0,0.6)] bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] via-[49%] to-[#14533c] border-[3px] border-white cursor-pointer shadow-[0_4px_12px_rgba(0,0,0,0.3)] transition-all duration-200 hover:brightness-[1.15] hover:-translate-y-0.5 active:translate-y-0 active:brightness-95 rounded-r-[30px] rounded-l-none max-md:h-11 max-md:px-4 max-md:text-[14px] max-sm:h-10 max-sm:px-3 max-sm:text-[12px] max-sm:rounded-r-[20px]"
                on:click={() => awardPoints(2)}
            >
                Award Team 2
            </button>
        </div>
    </div>
</div>

<style>
    /* Styles that are difficult to express in Tailwind */
    .answer-card {
        background: linear-gradient(
            to bottom,
            #5cb88a 0%,
            #2d8a5e 49%,
            #259660 50%,
            #14533c 100%
        );
    }

    .answer-card.clickable {
        cursor: pointer;
        opacity: 0.85;
    }

    .answer-card.clickable:hover {
        opacity: 1;
        filter: brightness(1.1);
    }

    .answer-card.revealed {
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
</style>
