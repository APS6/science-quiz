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
    class="h-screen w-full text-black bg-[#14533C] flex flex-col items-center justify-between py-12"
>
    <div
        class="fixed right-8 top-8 text-3xl font-bold text-white bg-green-500 rounded-lg p-2"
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
            <img src="/images/dpslogo.png" alt="DPS Mathematics day quiz" />
        {/if}
    </div>
    <div class="w-full px-12">
        <div class="flex items-baseline justify-between w-full px-32">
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

                <button
                    disabled={session.lifeline_2_used}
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
            <div class="flex h-[min(165px,16vh)]">
                <svg
                    class="rotate-180 text-neutral-200 h-full w-auto"
                    viewBox="0 0 128 169"
                    fill="none"
                    xmlns="http://www.w3.org/2000/svg"
                >
                    <path
                        fill-rule="evenodd"
                        clip-rule="evenodd"
                        d="M0 4V165C4.64118 165 9.25687 164.314 13.6975 162.964L20.0622 161.03C30.9262 157.728 40.8073 151.796 48.8292 143.76L92.2705 100.242C97.0639 95.4403 102.539 91.3717 108.52 88.1677L113.5 85.5L111.177 84.4212C103.459 80.838 96.4704 75.8581 90.5639 69.733L48.4158 26.0238C40.6614 17.9822 31.0705 11.9437 20.4672 8.42706L13.8754 6.24089C9.39988 4.75658 4.71521 4 0 4Z"
                        fill="currentColor"
                    />
                    <path
                        d="M0 2C4.71521 2 9.39988 2.75658 13.8754 4.24089L20.4624 6.42549C31.0688 9.94311 40.6621 15.9841 48.4176 24.029L89.911 67.071C97.9752 75.4362 108.021 81.6294 119.117 85.0763L120 85.3505L118.897 85.6931C107.941 89.0965 98.0065 95.178 89.9925 103.387L49.0048 145.373C40.874 153.702 30.7684 159.839 19.6284 163.212L13.9318 164.937C9.41432 166.305 4.72002 167 0 167"
                        stroke="black"
                        stroke-width="4"
                        vector-effect="non-scaling-stroke"
                    />
                </svg>

                <div
                    class={`relative flex-1 bg-neutral-200 ${current_question.content.length > 69 ? "text-4xl" : "text-5xl"} font-medium flex items-center justify-center text-center border-t-4 border-b-4 border-black`}
                >
                    {current_question.content}
                </div>

                <svg
                    class="text-neutral-200 h-full w-auto"
                    viewBox="0 0 127 169"
                    fill="none"
                    xmlns="http://www.w3.org/2000/svg"
                >
                    <path
                        fill-rule="evenodd"
                        clip-rule="evenodd"
                        d="M0 4V165C4.64118 165 9.25687 164.314 13.6975 162.964L20.0622 161.03C30.9262 157.728 40.8073 151.796 48.8292 143.76L92.2705 100.242C97.0639 95.4403 102.539 91.3717 108.52 88.1677L113.5 85.5L111.177 84.4212C103.459 80.838 96.4704 75.8581 90.5639 69.733L48.4158 26.0238C40.6614 17.9822 31.0705 11.9437 20.4672 8.42706L13.8754 6.24089C9.39988 4.75658 4.71521 4 0 4Z"
                        fill="currentColor"
                    />
                    <path
                        d="M0 2C4.71521 2 9.39988 2.75658 13.8754 4.24089L20.4624 6.42549C31.0688 9.94311 40.6621 15.9841 48.4176 24.029L89.911 67.071C97.9752 75.4362 108.021 81.6294 119.117 85.0763L120 85.3505L118.897 85.6931C107.941 89.0965 98.0065 95.178 89.9925 103.387L49.0048 145.373C40.874 153.702 30.7684 159.839 19.6284 163.212L13.9318 164.937C9.41432 166.305 4.72002 167 0 167"
                        stroke="black"
                        stroke-width="4"
                        vector-effect="non-scaling-stroke"
                    />
                </svg>
            </div>
            <div class="flex flex-wrap gap-4 mt-4">
                {#each current_question.options as option, i}
                    <button
                        class={` w-[calc(50%-16px)] flex max-h-[min(120px,12vh)] ${disabled_options.some((x) => x == i) ? "opacity-30" : ""}`}
                    >
                        <svg
                            class={`h-full w-auto ${answer_revealed ? (i == current_question.correct_answer ? "text-green-400" : selected_answer == i ? "text-red-400" : "text-neutral-200") : "text-neutral-200"}`}
                            viewBox="0 0 114 124"
                            fill="none"
                            xmlns="http://www.w3.org/2000/svg"
                        >
                            <g clip-path="url(#clip0_27_16)">
                                <path
                                    fill-rule="evenodd"
                                    clip-rule="evenodd"
                                    d="M115 4V120C110.704 120 106.424 119.505 102.247 118.527L96.845 117.26C86.9054 114.931 77.6278 110.457 69.6948 104.167L34.0527 75.9093C26.2248 69.703 17.0861 65.2634 7.29214 62.9086L6 62.5979L7.07712 62.3389C17.0092 59.951 26.2655 55.4193 34.1639 49.078L70.1809 20.1613C77.8005 14.0439 86.6872 9.60787 96.2306 7.15816L102.281 5.60516C106.432 4.53949 110.707 4 115 4Z"
                                    fill="currentColor"
                                />
                                <path
                                    d="M115 2C110.668 2 106.354 2.55809 102.164 3.66051L96.0584 5.26706C86.4274 7.80124 77.4592 12.3902 69.7697 18.7186L39.6118 43.5385C35.4993 46.923 31.0087 49.8201 26.2298 52.1717L5 62.6185L26.1517 72.907C30.9082 75.2206 35.3829 78.0734 39.4876 81.4094L69.2792 105.621C77.2849 112.128 86.6477 116.756 96.6784 119.166L102.13 120.476C106.345 121.488 110.665 122 115 122"
                                    stroke="black"
                                    stroke-width="4"
                                    vector-effect="non-scaling-stroke"
                                />
                            </g>
                            <defs>
                                <clipPath id="clip0_27_16">
                                    <rect
                                        width="115"
                                        height="124"
                                        fill="white"
                                        transform="matrix(-1 0 0 1 115 0)"
                                    />
                                </clipPath>
                            </defs>
                        </svg>

                        <div
                            class={`flex-1  text-4xl font-medium flex items-center border-t-4 border-b-4 border-black  ${answer_revealed ? (i == current_question.correct_answer ? "bg-green-400" : selected_answer == i ? "bg-red-400" : "bg-neutral-200") : "bg-neutral-200"} `}
                        >
                            <span class="pl-4 font-semibold"
                                >{String.fromCharCode(65 + i)}:</span
                            >
                            <span class="flex-1 text-center">{option}</span>
                        </div>

                        <svg
                            class={`h-full w-auto ${answer_revealed ? (i == current_question.correct_answer ? "text-green-400" : selected_answer == i ? "text-red-400" : "text-neutral-200") : "text-neutral-200"}`}
                            viewBox="0 0 115 124"
                            fill="none"
                            xmlns="http://www.w3.org/2000/svg"
                        >
                            <g clip-path="url(#clip0_23_68)">
                                <path
                                    fill-rule="evenodd"
                                    clip-rule="evenodd"
                                    d="M0 4V120C4.29572 120 8.57643 119.505 12.7533 118.527L18.155 117.26C28.0946 114.931 37.3722 110.457 45.3052 104.167L80.9473 75.9093C88.7752 69.703 97.9139 65.2634 107.708 62.9086L109 62.5979L107.923 62.3389C97.9908 59.951 88.7345 55.4193 80.8361 49.078L44.8191 20.1613C37.1995 14.0439 28.3128 9.60787 18.7694 7.15816L12.7193 5.60516C8.56782 4.53949 4.29285 4 0 4Z"
                                    fill="currentColor"
                                />
                                <path
                                    d="M0 2C4.33223 2 8.64642 2.55809 12.836 3.66051L18.9416 5.26706C28.5726 7.80124 37.5408 12.3902 45.2303 18.7186L75.3882 43.5385C79.5007 46.923 83.9913 49.8201 88.7702 52.1717L110 62.6185L88.8483 72.907C84.0918 75.2206 79.6171 78.0734 75.5124 81.4094L45.7208 105.621C37.7151 112.128 28.3523 116.756 18.3216 119.166L12.8703 120.476C8.65511 121.488 4.33513 122 0 122"
                                    stroke="black"
                                    stroke-width="4"
                                    vector-effect="non-scaling-stroke"
                                />
                            </g>
                            <defs>
                                <clipPath id="clip0_23_68">
                                    <rect
                                        width="115"
                                        height="124"
                                        fill="white"
                                    />
                                </clipPath>
                            </defs>
                        </svg>
                    </button>
                {/each}
            </div>
        </div>
    </div>
</div>
