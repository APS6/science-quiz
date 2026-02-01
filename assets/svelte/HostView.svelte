<script>
    import { onDestroy } from "svelte";
    import {
        playQuizCountdown,
        stopQuizCountdown,
        playQuizCorrect,
        playQuizWrong,
        playNewQuestion,
        playRoundComplete,
    } from "../js/sounds.js";

    export let live;
    export let game_session;
    export let current_round;
    export let current_question;
    export let revealed_count;
    export let timer_ends_at;
    export let teams;
    export let answers = [];
    export let show_controls = true;
    export let enable_sounds = false;

    let timeRemaining = null;
    let timerInterval;
    let lastQuestionId = null;
    let countdownPlaying = false;

    const houseColors = {
        ganges: {
            bg: "bg-red-700/80",
            border: "border-red-400/60",
            light: "bg-red-100",
            text: "text-red-400",
        },
        satluj: {
            bg: "bg-green-700/80",
            border: "border-green-400/60",
            light: "bg-green-100",
            text: "text-green-400",
        },
        chenab: {
            bg: "bg-yellow-600/80",
            border: "border-yellow-400/60",
            light: "bg-yellow-100",
            text: "text-yellow-400",
        },
        yamuna: {
            bg: "bg-blue-700/80",
            border: "border-blue-400/60",
            light: "bg-blue-100",
            text: "text-blue-400",
        },
    };

    // Play new question sound when question changes
    $: if (
        enable_sounds &&
        current_question &&
        current_question.id !== lastQuestionId
    ) {
        lastQuestionId = current_question.id;
        stopQuizCountdown();
        countdownPlaying = false;
        playNewQuestion();
    }

    // Play countdown when timer starts (only during in_round status)
    $: if (
        enable_sounds &&
        game_session.status === "in_round" &&
        timer_ends_at &&
        !countdownPlaying &&
        answers.length < 4
    ) {
        countdownPlaying = true;
        playQuizCountdown();
    }

    // Stop countdown when round ends or game status changes
    $: if (enable_sounds && game_session.status !== "in_round" && countdownPlaying) {
        stopQuizCountdown();
        countdownPlaying = false;
    }

    // Only stop countdown sound when all 4 teams have answered early (before timer ends)
    // If timer ran out naturally, let the "uh oh" sound play for 2 more seconds
    $: if (enable_sounds && game_session.status === "in_round" && answers.length >= 4 && countdownPlaying) {
        const now = Date.now();
        const timerEndTime = timer_ends_at ? new Date(timer_ends_at).getTime() : 0;
        const timerExpired = now >= timerEndTime;
        
        if (timerExpired) {
            // Timer ran out - delay stopping to allow "uh oh" sound (2 seconds extra)
            setTimeout(() => {
                stopQuizCountdown();
                countdownPlaying = false;
            }, 2000);
        } else {
            // All teams answered early - stop immediately
            stopQuizCountdown();
            countdownPlaying = false;
        }
    }

    // Play correct/wrong sounds when answers come in
    $: if (enable_sounds && answers.length > 0) {
        const latestAnswer = answers[answers.length - 1];
        if (latestAnswer) {
            if (latestAnswer.is_correct) {
                playQuizCorrect();
            } else if (!latestAnswer.timed_out) {
                playQuizWrong();
            }
        }
    }

    // Play round complete sound
    $: if (enable_sounds && game_session?.status === "round_end") {
        countdownPlaying = false;
        playRoundComplete();
    }

    // Timer management
    $: if (timer_ends_at && answers.length < 4) {
        if (timerInterval) clearInterval(timerInterval);
        const updateTimer = () => {
            const endTime = new Date(timer_ends_at).getTime();
            const now = Date.now();
            timeRemaining = Math.max(0, Math.ceil((endTime - now) / 1000));
        };
        updateTimer();
        timerInterval = setInterval(updateTimer, 100);
    } else if (!timer_ends_at || answers.length >= 4) {
        if (timerInterval) {
            clearInterval(timerInterval);
            timerInterval = null;
        }
        timeRemaining = null;
    }

    onDestroy(() => {
        if (timerInterval) clearInterval(timerInterval);
        if (enable_sounds) {
            stopQuizCountdown();
        }
    });

    function revealOption() {
        live.pushEvent("reveal_option", {});
    }

    function nextQuestion() {
        live.pushEvent("next_question", {});
    }

    function startGame() {
        live.pushEvent("start_game", {});
    }

    function nextRound() {
        live.pushEvent("next_round", {});
    }

    function optionLetter(i) {
        return String.fromCharCode(65 + i);
    }

    function formatTime(ms) {
        if (!ms) return "--";
        return (ms / 1000).toFixed(1) + "s";
    }

    function getRankEmoji(rank) {
        if (rank === 1) return "🥇";
        if (rank === 2) return "🥈";
        if (rank === 3) return "🥉";
        return "🏅";
    }

    $: sortedAnswers = [...answers].sort(
        (a, b) => (a.time_ms || 999999) - (b.time_ms || 999999),
    );

    $: leaderboard = [...teams].sort((a, b) => b.total_score - a.total_score);
</script>

<div
    class="min-h-screen text-white relative bg-gradient-to-br from-slate-950 via-slate-900 to-slate-950"
>
    <!-- Simple grid overlay -->
    <div
        class="fixed inset-0 opacity-10 pointer-events-none"
        style="background-image: linear-gradient(90deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%), linear-gradient(0deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%); background-size: 60px 60px;"
    ></div>

    {#if game_session.status === "waiting"}
        <div
            class="h-screen flex flex-col items-center justify-center p-8 relative z-10"
        >
            <!-- Atom icon -->
            <div
                class="mb-8 p-6 rounded-full bg-black/30 border-2 border-cyan-400/40 shadow-lg shadow-cyan-500/20"
            >
                <svg
                    class="w-28 h-28 text-cyan-400 animate-spin-slow"
                    viewBox="0 0 100 100"
                >
                    <ellipse
                        cx="50"
                        cy="50"
                        rx="40"
                        ry="16"
                        fill="none"
                        stroke="currentColor"
                        stroke-width="2"
                    />
                    <ellipse
                        cx="50"
                        cy="50"
                        rx="40"
                        ry="16"
                        fill="none"
                        stroke="currentColor"
                        stroke-width="2"
                        style="transform: rotate(60deg); transform-origin: 50px 50px;"
                    />
                    <ellipse
                        cx="50"
                        cy="50"
                        rx="40"
                        ry="16"
                        fill="none"
                        stroke="currentColor"
                        stroke-width="2"
                        style="transform: rotate(-60deg); transform-origin: 50px 50px;"
                    />
                    <circle cx="50" cy="50" r="8" fill="currentColor" />
                </svg>
            </div>
            <h1
                class="text-8xl font-bold mb-4 tracking-wider drop-shadow-[0_0_30px_rgba(34,211,238,0.5)]"
            >
                SCIENCE QUIZ
            </h1>
            <h2 class="text-6xl font-light mb-12 text-cyan-300 tracking-widest">
                2025-26
            </h2>
            {#if show_controls}
                <button
                    on:click={startGame}
                    class="px-12 py-5 text-xl font-bold tracking-wider bg-gradient-to-r from-cyan-700 to-cyan-600 border-2 border-cyan-400 rounded-lg shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50 hover:-translate-y-1 transition-all"
                >
                    INITIALIZE
                </button>
            {:else}
                <div
                    class="px-12 py-5 text-xl font-semibold tracking-wider text-cyan-300/70"
                >
                    Waiting for host to start...
                </div>
            {/if}
        </div>
    {:else if game_session.status === "in_round"}
        <div class="flex min-h-screen relative z-10">
            <div class="flex-1 flex flex-col p-8">
                <!-- Header row -->
                <div class="flex justify-between items-center mb-6">
                    <!-- Module info -->
                    <div
                        class="bg-black/40 border border-cyan-400/30 rounded-lg px-6 py-4 backdrop-blur-sm"
                    >
                        <div
                            class="text-sm uppercase tracking-widest text-cyan-400 mb-1"
                        >
                            Current Module
                        </div>
                        <h2 class="text-2xl font-bold">
                            {current_round?.name || "Round"}
                        </h2>
                        <div class="text-cyan-300 text-lg font-mono mt-1">
                            Q{current_question?.position || 1} | {current_question?.points ||
                                10} pts
                        </div>
                    </div>
                    <!-- Leaderboard -->
                    <div class="flex gap-3">
                        {#each leaderboard as team, i}
                            {@const colors = houseColors[team.house]}
                            <div
                                class="flex items-center gap-3 p-3 rounded-lg border backdrop-blur-sm {colors.bg} {colors.border}"
                            >
                                <div
                                    class="w-8 h-8 rounded bg-black/30 flex items-center justify-center font-mono font-bold text-sm"
                                >
                                    #{i + 1}
                                </div>
                                <div class="font-semibold text-sm">
                                    {team.name}
                                </div>
                                <div
                                    class="font-mono font-bold text-lg bg-black/20 px-2 py-1 rounded"
                                >
                                    {team.total_score}
                                </div>
                            </div>
                        {/each}
                    </div>
                    <!-- Timer -->
                    {#if timer_ends_at !== null}
                        <div
                            class="bg-black/50 border-2 {timeRemaining <= 5
                                ? 'border-red-500'
                                : 'border-cyan-400'} rounded-xl px-6 py-3 text-center {timeRemaining <=
                            5
                                ? 'animate-pulse'
                                : ''}"
                        >
                            <div
                                class="text-xs font-semibold tracking-widest {timeRemaining <=
                                5
                                    ? 'text-red-400'
                                    : 'text-cyan-400'} mb-1"
                            >
                                TIME
                            </div>
                            <div
                                class="text-5xl font-mono font-bold {timeRemaining <=
                                5
                                    ? 'text-red-400'
                                    : 'text-white'}"
                            >
                                {timeRemaining ?? "--"}
                            </div>
                        </div>
                    {:else}
                        <div class="w-24"></div>
                    {/if}
                </div>

                <div class="flex flex-col h-full justify-between">
                    <div class="flex flex-col h-full justify-center">
                        {#if current_question}
                            {#if current_question.image_url}
                                <div class="mb-6 flex justify-center">
                                    <img
                                        src={current_question.image_url}
                                        alt=""
                                        class="max-h-64 rounded-xl border-2 border-cyan-400/50 shadow-lg shadow-cyan-500/20"
                                    />
                                </div>
                            {/if}

                            <div
                                class="text-5xl font-medium text-center mb-8 drop-shadow-lg"
                            >
                                {current_question.content}
                            </div>

                            <!-- Options -->
                            <div class="grid grid-cols-1 gap-4 mb-8">
                                {#each current_question.options as option, i}
                                    <div
                                        class="px-6 py-6 text-2xl rounded-xl backdrop-blur-sm transition-all border-2
                                        {answers.length >= 4
                                            ? i === current_question.correct_answer
                                                ? 'bg-green-900/70 border-green-400 shadow-[0_0_30px_rgba(74,222,128,0.4)]'
                                                : 'bg-slate-800/80 border-cyan-400/30'
                                            : i < revealed_count
                                                ? 'bg-slate-800/80 border-cyan-400/40'
                                                : 'bg-slate-800/40 border-slate-700/30 opacity-50'}"
                                    >
                                        <span
                                            class="font-mono font-bold mr-4 text-cyan-400"
                                            >[{optionLetter(i)}]</span
                                        >
                                        {#if i < revealed_count}
                                            {option}
                                        {:else}
                                            <span class="text-cyan-700"
                                                >...</span
                                            >
                                        {/if}
                                    </div>
                                {/each}
                            </div>
                        {/if}
                    </div>

                    {#if show_controls}
                        {#if !timer_ends_at}
                            <button
                                on:click={revealOption}
                                class="w-fit mx-auto px-8 py-4 font-semibold tracking-wide bg-gradient-to-r from-cyan-700 to-cyan-600 border-2 border-cyan-400 rounded-lg shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50 transition-all"
                            >
                                Reveal Option ({revealed_count}/{current_question
                                    ?.options?.length || 4})
                            </button>
                        {/if}

                        {#if answers.length >= 4}
                            <button
                                on:click={nextQuestion}
                                class="w-fit mx-auto mt-6 px-10 py-5 font-bold tracking-wider bg-gradient-to-r from-cyan-700 to-cyan-600 border-2 border-cyan-400 rounded-lg shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50 transition-all"
                            >
                                Next Question →
                            </button>
                        {/if}
                    {/if}
                </div>
            </div>
        </div>

        <!-- Result boxes -->
        {#if answers.length > 0}
            <div
                class="grid grid-cols-4 gap-4 fixed top-1/2 left-[2.5vw] w-[95vw] -translate-y-1/2 z-50"
            >
                {#each sortedAnswers as answer, i}
                    {@const colors = houseColors[answer.house]}
                    <div
                        class="p-6 rounded-2xl border-2 text-white text-center shadow-2xl animate-pop-in {colors.bg} {colors.border}"
                    >
                        <div class="font-bold text-3xl tracking-wide">
                            {answer.team_name}
                        </div>
                        <div class="text-4xl my-3 font-mono font-bold">
                            {answer.is_correct
                                ? "✓"
                                : answer.timed_out
                                  ? "⏱"
                                  : "✗"}
                        </div>
                        <div class="font-bold text-2xl font-mono">
                            +{answer.points_earned}
                        </div>
                        <div class="text-lg opacity-90 font-mono">
                            {answer.timed_out
                                ? "--"
                                : formatTime(answer.time_ms)}
                        </div>
                    </div>
                {/each}
            </div>
        {/if}
    {:else if game_session.status === "round_end"}
        <div
            class="h-screen flex flex-col items-center justify-center relative z-10"
        >
            <div
                class="bg-black/40 border border-cyan-400/40 rounded-lg px-8 py-3 mb-6 backdrop-blur-sm"
            >
                <span class="text-cyan-400 uppercase tracking-widest text-lg"
                    >Module Complete</span
                >
            </div>
            <h2
                class="text-5xl font-bold mb-12 tracking-wide drop-shadow-[0_0_20px_rgba(34,211,238,0.4)]"
            >
                {current_round?.name}
            </h2>

            <div class="grid grid-cols-4 gap-6 mb-12">
                {#each leaderboard as team, i}
                    {@const colors = houseColors[team.house]}
                    <div
                        class="py-8 px-16 rounded-2xl border-2 text-white text-center transition-all {colors.bg} {colors.border} {i ===
                        0
                            ? 'scale-105 shadow-xl shadow-yellow-500/30 border-yellow-400'
                            : ''}"
                    >
                        <div class="text-4xl mb-3">{getRankEmoji(i + 1)}</div>
                        <div class="font-bold text-2xl tracking-wide">
                            {team.name}
                        </div>
                        <div
                            class="text-4xl font-mono mt-4 bg-black/20 py-2 px-4 rounded"
                        >
                            {team.total_score}
                        </div>
                    </div>
                {/each}
            </div>

            {#if show_controls}
                <button
                    on:click={nextRound}
                    class="px-10 py-5 text-xl font-bold tracking-wider bg-gradient-to-r from-cyan-700 to-cyan-600 border-2 border-cyan-400 rounded-lg shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50 transition-all"
                >
                    Next Module →
                </button>
            {:else}
                <div
                    class="px-10 py-5 text-xl font-semibold tracking-wider text-cyan-300/70"
                >
                    Waiting for host to continue...
                </div>
            {/if}
        </div>
    {:else if game_session.status === "finished"}
        <div
            class="h-screen flex flex-col items-center justify-center p-8 relative z-10"
        >
            <div class="mb-12 text-center">
                <div
                    class="text-cyan-400 uppercase tracking-[0.3em] text-lg mb-2"
                >
                    Analysis Complete
                </div>
                <h1
                    class="text-6xl font-bold tracking-wider drop-shadow-[0_0_30px_rgba(34,211,238,0.5)]"
                >
                    FINAL RESULTS
                </h1>
            </div>

            <div class="grid grid-cols-4 gap-8">
                {#each leaderboard as team, i}
                    {@const colors = houseColors[team.house]}
                    <div
                        class="p-12 rounded-2xl border-2 text-white text-center transition-all {colors.bg} {colors.border} {i ===
                        0
                            ? 'scale-110 shadow-2xl shadow-yellow-500/40 border-yellow-400'
                            : ''}"
                    >
                        <div class="text-5xl mb-4">{getRankEmoji(i + 1)}</div>
                        <div class="font-bold text-3xl tracking-wide">
                            {team.name}
                        </div>
                        <div
                            class="text-5xl font-mono mt-6 bg-black/30 py-3 px-6 rounded-lg"
                        >
                            {team.total_score}
                        </div>
                        {#if i === 0}
                            <div
                                class="mt-4 text-lg font-bold tracking-widest text-yellow-400"
                            >
                                CHAMPION
                            </div>
                        {/if}
                    </div>
                {/each}
            </div>
        </div>
    {/if}
</div>

<style>
    /* Only keep animations that can't be done inline */
    @keyframes spin-slow {
        from {
            transform: rotate(0deg);
        }
        to {
            transform: rotate(360deg);
        }
    }
    .animate-spin-slow {
        animation: spin-slow 20s linear infinite;
    }

    @keyframes pop-in {
        0% {
            transform: translateY(-200px) scale(1);
            opacity: 0;
        }
        70% {
            transform: translateY(10px) scale(1.1);
        }
        100% {
            transform: translateY(0) scale(1);
            opacity: 1;
        }
    }
    .animate-pop-in {
        animation: pop-in 0.3s ease-out forwards;
    }
</style>
