<script>
    import { onDestroy } from "svelte";
    import confetti from "canvas-confetti";
    import {
        playCorrectSound,
        playWrongSound,
        playBgMusic,
        stopBgMusic,
        playTimerSound,
        stopTimerSound,
        playBeforeLevelSound,
        stopBeforeLevelSound,
        stopAllSounds,
    } from "../js/sounds.js";

    export let session;
    export let disabled_options;
    export let current_question;
    export let selected_answer;
    export let timer_ends_at;
    export let timer_stopped;
    export let exact_time_remaining;
    export let answer_revealed;
    export let revealed_count = 0;

    let timeRemaining = null;
    let timerInterval;
    let timerSoundPlaying = false;
    let bgMusicPlaying = false;
    let lastQuestionId = null;

    $: if (
        current_question &&
        current_question.position !== lastQuestionId &&
        !answer_revealed
    ) {
        lastQuestionId = current_question.position;
        stopAllSounds();
        bgMusicPlaying = false;
        timerSoundPlaying = false;
        playBeforeLevelSound();

        setTimeout(() => {
            if (!answer_revealed && !bgMusicPlaying) {
                stopBeforeLevelSound();
                playBgMusic();
                bgMusicPlaying = true;
            }
        }, 4000);
    }

    $: if (timer_ends_at && current_question) {
        if (timerInterval) clearInterval(timerInterval);
        timeRemaining = Math.max(
            0,
            Math.ceil((timer_ends_at - Date.now()) / 1000),
        );

        if (timeRemaining > 0) {
            timerInterval = setInterval(() => {
                timeRemaining = Math.max(0, timeRemaining - 1);

                if (
                    timeRemaining <= 10 &&
                    timeRemaining > 0 &&
                    !timerSoundPlaying &&
                    !answer_revealed
                ) {
                    stopBgMusic();
                    bgMusicPlaying = false;
                    playTimerSound();
                    timerSoundPlaying = true;
                }

                if (timeRemaining === 0) {
                    clearInterval(timerInterval);
                    stopTimerSound();
                    timerSoundPlaying = false;
                }
            }, 1000);
        }
    }

    onDestroy(() => {
        if (timerInterval) clearInterval(timerInterval);
        stopAllSounds();
    });

    $: if (timer_stopped) {
        if (timerInterval) clearInterval(timerInterval);
        if (exact_time_remaining)
            timeRemaining = Math.ceil(exact_time_remaining / 1000);
        stopTimerSound();
        bgMusicPlaying = false;
        timerSoundPlaying = false;
    }

    function triggerConfetti() {
        const count = 200;
        const defaults = { origin: { y: 0.7 } };
        function fire(particleRatio, opts) {
            confetti(
                Object.assign({}, defaults, opts, {
                    particleCount: Math.floor(count * particleRatio),
                }),
            );
        }
        fire(0.25, { spread: 26, startVelocity: 55 });
        fire(0.2, { spread: 60 });
        fire(0.35, { spread: 100, decay: 0.91, scalar: 0.8 });
        fire(0.1, { spread: 120, startVelocity: 25, decay: 0.92, scalar: 1.2 });
        fire(0.1, { spread: 120, startVelocity: 45 });
    }

    $: if (answer_revealed) {
        stopBgMusic();
        stopTimerSound();
        bgMusicPlaying = false;
        timerSoundPlaying = false;

        setTimeout(() => {
            if (selected_answer === current_question.correct_answer) {
                playCorrectSound();
                triggerConfetti();
            } else {
                playWrongSound();
            }
        }, 100);
    }
</script>

<div
    class="h-screen w-full flex flex-col items-center justify-between py-12 relative overflow-hidden bg-gradient-to-br from-slate-950 via-slate-900 to-slate-950 text-white"
>
    <!-- Grid overlay -->
    <div
        class="fixed inset-0 opacity-10 pointer-events-none"
        style="background-image: linear-gradient(90deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%), linear-gradient(0deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%); background-size: 60px 60px;"
    ></div>

    <!-- Score badge -->
    <div
        class="fixed right-8 top-8 bg-black/60 border-2 border-cyan-400 rounded-xl px-5 py-2 text-center backdrop-blur-sm z-50"
    >
        <div class="text-[10px] font-semibold tracking-widest text-cyan-400">
            SCORE
        </div>
        <div class="text-3xl font-mono font-bold">{session.score}</div>
    </div>

    <!-- Top section: Result or Logo -->
    <div class="relative z-10">
        {#if answer_revealed}
            {#if selected_answer == current_question.correct_answer}
                <div
                    class="mt-12 text-5xl font-bold font-mono px-12 py-6 rounded-2xl border-4 border-green-400 bg-green-900/80 text-green-400 shadow-[0_0_40px_rgba(74,222,128,0.6)] animate-pulse-green"
                >
                    ✓ Correct Answer!
                </div>
            {:else if selected_answer == null}
                <div
                    class="mt-12 text-5xl font-bold font-mono px-12 py-6 rounded-2xl border-4 border-yellow-400 bg-yellow-900/80 text-yellow-400 shadow-[0_0_40px_rgba(250,204,21,0.6)]"
                >
                    ⏱ Time's Up!
                </div>
            {:else}
                <div
                    class="mt-12 text-5xl font-bold font-mono px-12 py-6 rounded-2xl border-4 border-red-400 bg-red-900/80 text-red-400 shadow-[0_0_40px_rgba(248,113,113,0.6)]"
                >
                    ✗ Wrong Answer!
                </div>
            {/if}
        {:else if current_question.image_url}
            <img
                src={current_question.image_url}
                alt="question pic"
                class="max-h-[30vh] rounded-xl border-2 border-cyan-400/50 shadow-lg shadow-cyan-500/20"
            />
        {:else}
            <div class="flex items-center gap-6">
                <img
                    src="/images/dpslogo.png"
                    alt="DPS logo"
                    width="120"
                    class="drop-shadow-lg"
                />
                <div>
                    <h2
                        class="text-5xl font-bold tracking-wider drop-shadow-[0_0_20px_rgba(34,211,238,0.5)]"
                    >
                        SCIENCE QUIZ
                    </h2>
                    <h3
                        class="text-4xl text-cyan-300 font-light tracking-widest"
                    >
                        2025-26
                    </h3>
                </div>
            </div>
        {/if}
    </div>

    <!-- Main quiz area -->
    <div class="w-full px-12 relative z-10">
        <!-- Header row: Q number, Timer, Lifeline -->
        <div class="flex items-baseline justify-between w-full">
            <!-- Question badge -->
            <div class="pb-2">
                <div
                    class="bg-black/50 border-2 border-cyan-400/40 flex items-center rounded-lg px-4 py-2 backdrop-blur-sm"
                >
                    <span
                        class="text-3xl font-semibold tracking-widest text-cyan-400"
                        >Q-3</span
                    >
                    <span class="text-2xl text-cyan-300 ml-1"
                        >• {current_question.points} pts</span
                    >
                </div>
            </div>

            <!-- Timer dome -->
            <div
                class="w-56 h-28 -translate-x-[27%] rounded-t-full border-3 border-cyan-400 border-b-0 bg-gradient-to-b from-black/70 to-slate-900/90 flex items-end justify-center pb-2 shadow-[0_0_30px_rgba(34,211,238,0.3)]"
            >
                <div
                    class="text-7xl font-mono font-bold drop-shadow-[0_0_20px_rgba(34,211,238,0.5)]"
                >
                    {timeRemaining != null
                        ? timeRemaining
                        : current_question.time}
                </div>
            </div>

            <!-- Lifeline button -->
            <div>
                <button
                    disabled={session.lifeline_1_used}
                    class="relative bg-black/50 border-2 border-cyan-400/40 rounded-lg p-3 text-cyan-400 transition-all hover:bg-cyan-400/10 hover:shadow-[0_0_20px_rgba(34,211,238,0.3)] disabled:opacity-50"
                >
                    <svg
                        xmlns="http://www.w3.org/2000/svg"
                        width="44"
                        height="44"
                        viewBox="0 0 24 24"
                    >
                        <path
                            fill="none"
                            stroke="currentColor"
                            stroke-linecap="round"
                            stroke-linejoin="round"
                            stroke-width="2"
                            d="M14 10v4a2 2 0 1 0 4 0v-4a2 2 0 1 0-4 0m-8 5a1 1 0 0 0 1 1h2a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1H6V8h4"
                        />
                    </svg>
                    {#if session.lifeline_1_used}
                        <span
                            class="absolute top-0 left-1/2 h-16 w-1 bg-red-500 -translate-x-1/2 rotate-45"
                        ></span>
                        <span
                            class="absolute top-0 left-1/2 h-16 w-1 bg-red-500 -translate-x-1/2 -rotate-45"
                        ></span>
                    {/if}
                </button>
            </div>
        </div>

        <!-- Question panel -->
        <div class="flex h-[min(165px,16vh)]">
            <div
                class="relative flex-1 {current_question.content.length > 69
                    ? 'text-4xl'
                    : 'text-5xl'} font-medium flex items-center justify-center text-center bg-slate-900/90 border-3 border-cyan-400/40 rounded-xl backdrop-blur-sm drop-shadow-lg"
            >
                {current_question.content}
            </div>
        </div>

        <!-- Options grid -->
        <div class="grid grid-cols-2 justify-center gap-4 mt-4">
            {#each current_question.options as option, i}
                {#if i < revealed_count}
                    <button
                        class="flex max-h-[min(120px,12vh)] {disabled_options.some(
                            (x) => x == i,
                        )
                            ? 'opacity-30'
                            : ''}"
                    >
                        <div
                            class="flex-1 text-4xl font-medium flex items-center min-h-[min(120px,12vh)] bg-slate-900/90 border-3 rounded-xl backdrop-blur-sm transition-all
                            {answer_revealed
                                ? i == current_question.correct_answer
                                    ? 'border-green-400 bg-green-900/70 shadow-[0_0_30px_rgba(74,222,128,0.4)]'
                                    : selected_answer == i
                                      ? 'border-red-400 bg-red-900/70 shadow-[0_0_30px_rgba(248,113,113,0.4)]'
                                      : 'border-cyan-400/30'
                                : 'border-cyan-400/30 hover:border-cyan-400/60 hover:shadow-[0_0_20px_rgba(34,211,238,0.2)]'}"
                        >
                            <span class="pl-4 font-mono font-bold text-cyan-400"
                                >[{String.fromCharCode(65 + i)}]</span
                            >
                            <span class="flex-1 text-center">{option}</span>
                        </div>
                    </button>
                {:else}
                    <div
                        class="flex max-h-[min(120px,12vh)] items-center justify-center text-4xl font-medium p-6 bg-slate-900/60 border-3 border-slate-700/30 rounded-xl opacity-60"
                    >
                        <span class="pl-4 font-mono font-bold text-cyan-400"
                            >[{String.fromCharCode(65 + i)}]</span
                        >
                        <span class="flex-1 text-center text-cyan-700"></span>
                    </div>
                {/if}
            {/each}
        </div>
    </div>
</div>

<style>
    /* Only custom animations */
    @keyframes pulse-green {
        0%,
        100% {
            box-shadow: 0 0 40px rgba(74, 222, 128, 0.6);
        }
        50% {
            box-shadow: 0 0 60px rgba(74, 222, 128, 0.9);
        }
    }
    .animate-pulse-green {
        animation: pulse-green 1s ease-in-out infinite;
    }

    /* Border-3 utility (Tailwind doesn't have border-3 by default) */
    .border-3 {
        border-width: 3px;
    }
</style>
