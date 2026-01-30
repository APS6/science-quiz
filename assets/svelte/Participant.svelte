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
    export let revealed_count = 0; // 0 means show all options

    let timeRemaining = null;
    let timerInterval;
    let timerSoundPlaying = false;
    let bgMusicPlaying = false;
    let lastQuestionId = null;

    // Play before_level sound once at the start of a new question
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

        // Start background music after a short delay to let before_level play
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

                // Play timer sound in last 10 seconds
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
        // Stop all music when timer is stopped
        stopTimerSound();
        bgMusicPlaying = false;
        timerSoundPlaying = false;
    }

    function triggerConfetti() {
        const count = 200;
        const defaults = {
            origin: { y: 0.7 },
        };

        function fire(particleRatio, opts) {
            confetti(
                Object.assign({}, defaults, opts, {
                    particleCount: Math.floor(count * particleRatio),
                }),
            );
        }

        fire(0.25, {
            spread: 26,
            startVelocity: 55,
        });

        fire(0.2, {
            spread: 60,
        });

        fire(0.35, {
            spread: 100,
            decay: 0.91,
            scalar: 0.8,
        });

        fire(0.1, {
            spread: 120,
            startVelocity: 25,
            decay: 0.92,
            scalar: 1.2,
        });

        fire(0.1, {
            spread: 120,
            startVelocity: 45,
        });
    }

    $: if (answer_revealed) {
        // Stop background/timer music when answer is revealed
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
    class="h-screen w-full text-black bg-blue-950 flex flex-col items-center justify-between py-12"
>
    <div
        class="fixed right-8 top-8 text-3xl font-bold text-white bg-blue-500 rounded-lg p-2"
    >
        {session.score}
    </div>
    <div>
        {#if answer_revealed}
            {#if selected_answer == current_question.correct_answer}
                <div
                    class="text-6xl font-bold text-green-400 bg-green-900/80 px-12 py-6 mt-12 rounded-2xl border-4 border-green-400 shadow-2xl animate-bounce"
                >
                    ✓ Correct Answer!
                </div>
            {:else if selected_answer == null}
                <div
                    class="text-6xl font-bold text-yellow-400 bg-yellow-900/80 px-12 py-6 mt-12 rounded-2xl border-4 border-yellow-400 shadow-2xl"
                >
                    ⏱ Time's Up!
                </div>
            {:else}
                <div
                    class="text-6xl font-bold text-red-400 bg-red-900/80 px-12 py-6 mt-12 rounded-2xl border-4 border-red-400 shadow-2xl"
                >
                    ✗ Wrong Answer!
                </div>
            {/if}
        {:else if current_question.image_url}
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
                    Q{current_question.position}
                </div>
            </div>
            <div
                class="w-56 h-28 translate-x-[5%] bg-neutral-200 text-7xl font-bold px-4 pb-2 rounded-tr-full rounded-tl-full flex items-end justify-center border-4 border-black"
            >
                {timeRemaining != null ? timeRemaining : current_question.time}
            </div>
            <div>
                <button
                    disabled={session.lifeline_1_used}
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
            <div class="flex h-[min(165px,16vh)]">
                <div
                    class={`relative flex-1 bg-neutral-200 ${current_question.content.length > 69 ? "text-4xl" : "text-5xl"} font-medium flex items-center justify-center text-center border-4 border-black rounded-lg`}
                >
                    {current_question.content}
                </div>
            </div>
            <div class="grid grid-cols-2 justify-center gap-4 mt-4">
                {#each current_question.options as option, i}
                    {#if i < revealed_count}
                        <button
                            class={`flex max-h-[min(120px,12vh)] ${disabled_options.some((x) => x == i) ? "opacity-30" : ""}`}
                        >
                            <div
                                class={`flex-1 text-4xl font-medium flex items-center border-4 border-black rounded-lg min-h-[min(120px,12vh)]  ${answer_revealed ? (i == current_question.correct_answer ? "bg-green-400" : selected_answer == i ? "bg-red-400" : "bg-neutral-200") : "bg-neutral-200"} `}
                            >
                                <span class="pl-4 font-semibold"
                                    >{String.fromCharCode(65 + i)}:</span
                                >
                                <span class="flex-1 text-center">{option}</span>
                            </div>
                        </button>
                    {:else}
                        <div
                            class="flex max-h-[min(120px,12vh)] items-center justify-center bg-neutral-400/50 rounded-lg border-4 border-black text-4xl font-medium p-6"
                        >
                            <span class="pl-4 font-semibold"
                                >{String.fromCharCode(65 + i)}:</span
                            >
                            <span class="flex-1 text-center text-neutral-600"
                            ></span>
                        </div>
                    {/if}
                {/each}
            </div>
        </div>
    </div>
</div>
