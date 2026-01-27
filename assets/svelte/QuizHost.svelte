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
        });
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
    class="min-h-screen w-full text-black bg-[#14533C] flex flex-col items-center justify-between py-12"
>
    <div
        class="fixed right-8 top-8 text-3xl font-bold text-white bg-green-500 rounded-lg p-2"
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
            <img src="/images/dpslogo.png" alt="DPS Mathematics day quiz" />
        {/if}
    </div>
    <div class="w-full px-12">
        <div class="flex items-baseline justify-between w-full px-4">
            <div class="pb-2">
                <div class="bg-neutral-200 text-3xl font-semibold p-2 rounded">
                    Q{current_question.position} -
                    {current_question.points} points
                </div>
            </div>
            <div
                class="w-56 h-28 translate-x-[-13%] bg-neutral-200 text-7xl font-bold px-4 pb-2 rounded-tr-full rounded-tl-full flex items-end justify-center border-4 border-black"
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

                <button
                    disabled={session.lifeline_2_used}
                    on:click={() => useLifeline("audience_poll")}
                    class={`bg-neutral-300 p-3 rounded relative `}
                    ><svg
                        xmlns="http://www.w3.org/2000/svg"
                        width="44"
                        height="44"
                        viewBox="0 0 24 24"
                        ><!-- Icon from Akar Icons by Arturo Wibawa - https://github.com/artcoholic/akar-icons/blob/master/LICENSE --><g
                            fill="none"
                            stroke="currentColor"
                            stroke-width="2"
                            ><path
                                stroke-linecap="round"
                                stroke-linejoin="round"
                                d="m16.719 19.752l-.64-5.124A3 3 0 0 0 13.101 12h-2.204a3 3 0 0 0-2.976 2.628l-.641 5.124A2 2 0 0 0 9.266 22h5.468a2 2 0 0 0 1.985-2.248"
                            /><circle cx="12" cy="5" r="3" /><circle
                                cx="4"
                                cy="9"
                                r="2"
                            /><circle cx="20" cy="9" r="2" /><path
                                stroke-linecap="round"
                                stroke-linejoin="round"
                                d="M4 14h-.306a2 2 0 0 0-1.973 1.671l-.333 2A2 2 0 0 0 3.361 20H7m13-6h.306a2 2 0 0 1 1.973 1.671l.333 2A2 2 0 0 1 20.639 20H17"
                            /></g
                        ></svg
                    >
                    {#if session.lifeline_2_used}
                        <span
                            class="absolute top-0 left-1/2 h-16 w-1 bg-red-500 -translate-x-1/2 rotate-45"
                        ></span>
                        <span
                            class="absolute top-0 left-1/2 h-16 w-1 bg-red-500 -translate-x-1/2 -rotate-45"
                        ></span>
                    {/if}</button
                >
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
            <div class="flex flex-wrap gap-4 mt-4">
                {#each current_question.options as option, i}
                    <button
                        on:click={() => !answerLocked && selectAnswer(i)}
                        disabled={answerLocked ||
                            disabled_options.some((x) => x == i)}
                        class={`w-[calc(50%-16px)] flex items-center justify-center text-4xl font-medium p-6 rounded-lg border-4 border-black transition-all min-h-[min(120px,12vh)] ${
                            disabled_options.some((x) => x == i)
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
                {/each}
            </div>
        </div>
        <div class="flex justify-center gap-4 mt-6">
            <button
                on:click={() => toggleTimer()}
                class="bg-yellow-500 hover:bg-yellow-600 text-black font-semibold py-3 px-8 rounded-lg border-4 border-black transition-all"
            >
                {timerStopped ? "Resume" : "Stop"} Timer
            </button>
            {#if selectedAnswer != null && !answerLocked}
                <button
                    on:click={() => lockAnswer()}
                    class="bg-blue-500 hover:bg-blue-600 text-white font-semibold py-3 px-8 rounded-lg border-4 border-black transition-all"
                    >Lock Answer</button
                >
            {/if}
            {#if answerLocked}
                <button
                    on:click={() => nextQuestion()}
                    class="bg-green-500 hover:bg-green-600 text-white font-semibold py-3 px-8 rounded-lg border-4 border-black transition-all"
                    >Next Question</button
                >
            {/if}
        </div>
    </div>
</div>
