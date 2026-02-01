<script>
    import { onDestroy } from "svelte";

    export let live;
    export let session;
    export let disabled_options;
    export let current_question;
    export let timer_ends_at;

    let timerStopped = true;
    let selectedAnswer = null;
    let answerLocked = false;
    let timeRemaining = null;
    let timerInterval;
    let revealedCount = 0;

    $: if (timer_ends_at && current_question && !timerStopped) {
        if (timerInterval) clearInterval(timerInterval);
        timeRemaining = Math.ceil((timer_ends_at - Date.now()) / 1000);

        timerInterval = setInterval(() => {
            timeRemaining = Math.max(0, timeRemaining - 1);
            if (timeRemaining === 0) {
                if (!answerLocked) {
                    lockAnswer();
                }
            }
        }, 1000);
    }

    onDestroy(() => {
        if (timerInterval) clearInterval(timerInterval);
    });

    function selectAnswer(i) {
        selectedAnswer = i;
    }

    function nextQuestion() {
        live.pushEvent("next_question", { answer: selectedAnswer }, () => {
            selectedAnswer = null;
            answerLocked = false;
            timerStopped = true;
            timeRemaining = null;
            revealedCount = 0;
        });
    }

    function revealNextOption() {
        if (revealedCount < current_question.options.length) {
            revealedCount++;
            live.pushEvent(
                "reveal_option",
                { revealed_count: revealedCount },
                () => {},
            );

            if (
                revealedCount === current_question.options.length &&
                timerStopped
            ) {
                toggleTimer();
            }
        }
    }

    function useLifeline(lifeline) {
        live.pushEvent("use_lifeline", { lifeline }, () => {});
    }

    function lockAnswer() {
        answerLocked = true;
        timerStopped = true;
        if (timerInterval) clearInterval(timerInterval);

        live.pushEvent(
            "answer_selected",
            { answer: selectedAnswer, time_remaining: timeRemaining },
            () => {},
        );
    }

    function toggleTimer() {
        if (!timerStopped) {
            const exactTimeRemaining = timer_ends_at - Date.now();
            timerStopped = true;
            timeRemaining = Math.ceil(exactTimeRemaining / 1000);
            if (timerInterval) clearInterval(timerInterval);

            live.pushEvent(
                "stop_timer",
                { time_remaining: exactTimeRemaining },
                () => {},
            );
        } else {
            const msRemaining =
                timeRemaining != null
                    ? timeRemaining * 1000
                    : current_question.time * 1000;
            timerStopped = false;
            live.pushEvent("resume_timer", { time_remaining: msRemaining });
        }
    }
</script>

<div
    class="min-h-screen w-full flex flex-col items-center justify-between py-12 relative overflow-hidden bg-gradient-to-br from-slate-950 via-slate-900 to-slate-950 text-white"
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

    <!-- Top section: Logo or Image -->
    <div class="relative z-10">
        {#if current_question.image_url}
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
                        >Q-{current_question.position}</span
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
            <div class="flex gap-2">
                <button
                    disabled={session.lifeline_1_used}
                    on:click={() => useLifeline("5050")}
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
        <div class="relative flex min-h-[min(165px,16vh)] py-2">
            <div
                class="flex-1 {current_question.content.length > 69
                    ? 'text-4xl'
                    : 'text-5xl'} font-medium flex items-center justify-center text-center bg-slate-900/90 border-3 border-cyan-400/40 rounded-xl backdrop-blur-sm"
            >
                {current_question.content}
            </div>
        </div>

        <!-- Options grid -->
        <div class="grid grid-cols-2 gap-4 mt-4">
            {#each current_question.options as option, i}
                {#if i < revealedCount}
                    <button
                        on:click={() => !answerLocked && selectAnswer(i)}
                        disabled={answerLocked ||
                            disabled_options.some((x) => x == i) ||
                            (revealedCount > 0 && i >= revealedCount)}
                        class="flex items-center justify-center text-4xl font-medium p-6 rounded-xl border-3 transition-all min-h-[min(120px,12vh)]
                            {revealedCount > 0 && i >= revealedCount
                            ? 'opacity-0'
                            : disabled_options.some((x) => x == i)
                              ? 'opacity-30 bg-slate-800 border-slate-600'
                              : answerLocked
                                ? i == current_question.correct_answer
                                    ? 'bg-green-900/70 border-green-400 shadow-[0_0_30px_rgba(74,222,128,0.4)]'
                                    : selectedAnswer == i
                                      ? 'bg-red-900/70 border-red-400 shadow-[0_0_30px_rgba(248,113,113,0.4)]'
                                      : 'bg-slate-800/80 border-cyan-400/30'
                                : selectedAnswer == i
                                  ? 'bg-indigo-900/70 border-indigo-400 shadow-[0_0_20px_rgba(129,140,248,0.4)]'
                                  : 'bg-slate-800/80 border-cyan-400/30 hover:border-cyan-400/60 hover:shadow-[0_0_15px_rgba(34,211,238,0.2)]'}"
                    >
                        <span class="pl-4 font-mono font-bold text-cyan-400"
                            >[{String.fromCharCode(65 + i)}]</span
                        >
                        <span class="flex-1 text-center">{option}</span>
                    </button>
                {:else}
                    <div
                        class="flex items-center justify-center text-4xl font-medium p-6 rounded-xl border-3 border-slate-700/30 transition-all min-h-[min(120px,12vh)] bg-slate-900/60 opacity-50"
                    >
                        <span class="pl-4 font-mono font-bold text-cyan-400"
                            >[{String.fromCharCode(65 + i)}]</span
                        >
                        <span class="flex-1 text-center"></span>
                    </div>
                {/if}
            {/each}
        </div>

        <!-- Control buttons -->
        <div class="flex justify-center gap-4 mt-6">
            {#if revealedCount < current_question.options.length}
                <button
                    on:click={() => revealNextOption()}
                    class="px-8 py-3 font-semibold rounded-lg border-2 transition-all bg-gradient-to-r from-cyan-700 to-cyan-600 border-cyan-400 shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50"
                >
                    Reveal Next ({revealedCount}/{current_question.options
                        .length})
                </button>
            {:else}
                <button
                    on:click={() => toggleTimer()}
                    class="px-8 py-3 font-semibold rounded-lg border-2 transition-all bg-gradient-to-r from-cyan-700 to-cyan-600 border-cyan-400 shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50"
                >
                    {timerStopped ? "Resume" : "Stop"} Timer
                </button>
            {/if}

            {#if selectedAnswer != null && !answerLocked}
                <button
                    on:click={() => lockAnswer()}
                    class="px-8 py-3 font-semibold rounded-lg border-2 transition-all bg-gradient-to-r from-amber-600 to-amber-500 border-amber-400 shadow-lg shadow-amber-500/30 hover:shadow-amber-500/50"
                >
                    Lock Answer
                </button>
            {/if}

            {#if answerLocked}
                <button
                    on:click={() => nextQuestion()}
                    class="px-8 py-3 font-semibold rounded-lg border-2 transition-all bg-gradient-to-r from-green-700 to-green-600 border-green-400 shadow-lg shadow-green-500/30 hover:shadow-green-500/50"
                >
                    Next Question →
                </button>
            {/if}
        </div>
    </div>
</div>

<style>
    .border-3 {
        border-width: 3px;
    }
</style>
