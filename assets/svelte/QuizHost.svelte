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
    let revealedCount = 0; // How many options are revealed (0 = none, 4 = all)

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
            revealedCount = 0; // Reset for next question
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

            // Auto-start timer when all options are revealed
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
            // Starting or resuming timer
            // If timeRemaining is null, use full question time (first start)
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
    class="min-h-screen w-full text-black bg-blue-950 flex flex-col items-center justify-between py-12"
>
    <div
        class="fixed right-8 top-8 text-3xl font-bold text-white bg-blue-500 rounded-lg p-2"
    >
        {session.score}
    </div>
    <div>
        {#if current_question.image_url}
            <img
                src={current_question.image_url}
                alt="question pic"
                class="max-h-[30vh]"
            />
        {:else}
            <div class="flex items-center gap-4">
                <img src="/images/dpslogo.png" alt="DPS logo" width="120" />
                <div class="">
                    <h2 class="text-5xl text-white font-bold">Science Quiz</h2>
                    <h3 class="text-4xl text-white font-bold">2025-26</h3>
                </div>
            </div>
        {/if}
    </div>
    <div class="w-full px-12">
        <div class="flex items-baseline justify-between w-full">
            <div class="pb-2">
                <div class="bg-neutral-200 text-3xl font-semibold p-2 rounded">
                    Q{current_question.position} -
                    {current_question.points} points
                </div>
            </div>
            <div
                class="w-56 h-28 translate-x-[-27%] bg-neutral-200 text-7xl font-bold px-4 pb-2 rounded-tr-full rounded-tl-full flex items-end justify-center border-4 border-black"
            >
                {timeRemaining != null ? timeRemaining : current_question.time}
            </div>
            <div class="flex gap-2">
                <button
                    disabled={session.lifeline_1_used}
                    on:click={() => useLifeline("5050")}
                    class={`bg-neutral-300 p-3 rounded relative`}
                    ><svg
                        xmlns="http://www.w3.org/2000/svg"
                        width="44"
                        height="44"
                        viewBox="0 0 24 24"
                        ><!-- Icon from Tabler Icons by Paweł Kuna - https://github.com/tabler/tabler-icons/blob/master/LICENSE --><path
                            fill="none"
                            stroke="currentColor"
                            stroke-linecap="round"
                            stroke-linejoin="round"
                            stroke-width="2"
                            d="M14 10v4a2 2 0 1 0 4 0v-4a2 2 0 1 0-4 0m-8 5a1 1 0 0 0 1 1h2a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1H6V8h4"
                        /></svg
                    >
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
        <div>
            <div class="relative flex h-[min(165px,16vh)]">
                <div
                    class={`flex-1 bg-neutral-200 ${current_question.content.length > 69 ? "text-4xl" : "text-5xl"} font-medium flex items-center justify-center text-center border-4 border-black rounded-lg`}
                >
                    {current_question.content}
                </div>
            </div>
            <div class="grid grid-cols-2 gap-4 mt-4">
                {#each current_question.options as option, i}
                    {#if i < revealedCount}
                        <button
                            on:click={() => !answerLocked && selectAnswer(i)}
                            disabled={answerLocked ||
                                disabled_options.some((x) => x == i) ||
                                (revealedCount > 0 && i >= revealedCount)}
                            class={`flex items-center justify-center text-4xl font-medium p-6 rounded-lg border-4 border-black transition-all min-h-[min(120px,12vh)] ${
                                revealedCount > 0 && i >= revealedCount
                                    ? "opacity-0"
                                    : disabled_options.some((x) => x == i)
                                      ? "opacity-30 bg-neutral-200"
                                      : answerLocked
                                        ? i == current_question.correct_answer
                                            ? "bg-green-400"
                                            : selectedAnswer == i
                                              ? "bg-red-400"
                                              : "bg-neutral-200"
                                        : selectedAnswer == i
                                          ? "bg-indigo-400"
                                          : "bg-neutral-200 hover:bg-neutral-300"
                            }`}
                        >
                            <span class="pl-4 font-semibold"
                                >{String.fromCharCode(65 + i)}:</span
                            >
                            <span class="flex-1 text-center">{option}</span>
                        </button>
                    {:else}
                        <div
                            class="flex items-center justify-center text-4xl font-medium p-6 rounded-lg border-4 border-black transition-all min-h-[min(120px,12vh)] bg-neutral-400 opacity-50"
                        >
                            <span class="pl-4 font-semibold"
                                >{String.fromCharCode(65 + i)}:</span
                            >
                            <span class="flex-1 text-center"></span>
                        </div>
                    {/if}
                {/each}
            </div>
        </div>
        <div class="flex justify-center gap-4 mt-6">
            {#if revealedCount < current_question.options.length}
                <button
                    on:click={() => revealNextOption()}
                    class="bg-blue-800 hover:bg-blue-600 text-white font-semibold py-3 px-8 rounded-lg border-2 border-black transition-all"
                >
                    Reveal Next ({revealedCount}/{current_question.options
                        .length})
                </button>
            {:else}
                <button
                    on:click={() => toggleTimer()}
                    class="bg-blue-800 hover:bg-blue-700 text-white font-semibold py-3 px-8 rounded-lg border-2 border-black transition-all"
                >
                    {timerStopped ? "Resume" : "Stop"} Timer
                </button>
            {/if}

            {#if selectedAnswer != null && !answerLocked}
                <button
                    on:click={() => lockAnswer()}
                    class="bg-blue-800 hover:bg-blue-600 text-white font-semibold py-3 px-8 rounded-lg border-2 border-black transition-all"
                    >Lock Answer</button
                >
            {/if}
            {#if answerLocked}
                <button
                    on:click={() => nextQuestion()}
                    class="bg-blue-800 hover:bg-blue-600 text-white font-semibold py-3 px-8 rounded-lg border-2 border-black transition-all"
                    >Next Question</button
                >
            {/if}
        </div>
    </div>
</div>
