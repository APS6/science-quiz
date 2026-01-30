<script>
    import { onDestroy } from "svelte";

    export let live;
    export let game_session;
    export let current_round;
    export let current_question;
    export let revealed_count;
    export let timer_ends_at;
    export let teams;
    export let answers = []; // Real-time answers as they come in

    let timeRemaining = null;
    let timerInterval;

    const houseColors = {
        ganges: {
            bg: "bg-[rgb(191,20,20)]",
            light: "bg-red-100",
            text: "text-red-500",
        },
        satluj: {
            bg: "bg-[rgb(17,161,75)]",
            light: "bg-green-100",
            text: "text-green-500",
        },
        chenab: {
            bg: "bg-[rgb(204,157,26)]",
            light: "bg-yellow-100",
            text: "text-yellow-500",
        },
        yamuna: {
            bg: "bg-[rgb(27,97,202)]",
            light: "bg-blue-100",
            text: "text-blue-500",
        },
    };

    // Timer
    $: if (timer_ends_at) {
        if (timerInterval) clearInterval(timerInterval);

        const updateTimer = () => {
            const endTime = new Date(timer_ends_at).getTime();
            const now = Date.now();
            timeRemaining = Math.max(0, Math.ceil((endTime - now) / 1000));
        };

        updateTimer();
        timerInterval = setInterval(updateTimer, 100);
    } else {
        timeRemaining = null;
    }

    onDestroy(() => {
        if (timerInterval) clearInterval(timerInterval);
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

    // Sort answers by time for display order
    $: sortedAnswers = [...answers].sort(
        (a, b) => (a.time_ms || 999999) - (b.time_ms || 999999),
    );

    // Leaderboard
    $: leaderboard = [...teams].sort((a, b) => b.total_score - a.total_score);
</script>

<div class="min-h-screen bg-blue-950 text-white">
    {#if game_session.status === "waiting"}
        <!-- Waiting screen -->
        <div class="h-screen flex flex-col items-center justify-center p-8">
            <h1 class="text-8xl font-bold mb-4">Science Quiz</h1>
            <h1 class="text-7xl font-bold mb-8">2025-26</h1>

            <button
                on:click={startGame}
                class="px-8 py-4 bg-blue-900 hover:bg-blue-800 rounded-xl text-lg font-bold transition-all"
            >
                Start Game
            </button>
        </div>
    {:else if game_session.status === "in_round"}
        <div class="flex h-screen">
            <!-- Main content -->
            <div class="flex-1 flex flex-col p-8">
                <!-- Round & Question header -->
                <div class="flex flex-col px-8">
                    <div class="flex justify-between items-center mb-6">
                        <div>
                            <h2 class="text-2xl opacity-60">
                                {current_round?.name || "Round"}
                            </h2>
                            <div class="opacity-60 text-xl">
                                Q{current_question?.position || 1} • {current_question?.points ||
                                    10} pts
                            </div>
                        </div>
                        <!-- Leaderboard -->
                        <div class="flex gap-4">
                            {#each leaderboard as team, i}
                                {@const colors = houseColors[team.house]}
                                <div
                                    class="flex items-center gap-3 p-3 rounded-lg bg-white/5"
                                >
                                    <div
                                        class="w-8 h-8 rounded-full {colors.bg} flex items-center justify-center font-bold"
                                    >
                                        {i + 1}
                                    </div>
                                    <div class="flex-1">
                                        <div class="font-medium">
                                            {team.name}
                                        </div>
                                    </div>
                                    <div class="font-mono font-bold text-lg">
                                        {team.total_score}
                                    </div>
                                </div>
                            {/each}
                        </div>
                        <!-- Timer -->
                        <div>
                            {#if timer_ends_at !== null}
                                <div
                                    class="text-6xl font-mono font-bold {timeRemaining <=
                                    5
                                        ? 'text-red-500 animate-pulse'
                                        : ''}"
                                >
                                    {timeRemaining ?? "--"}
                                </div>
                            {/if}
                        </div>
                    </div>
                </div>
                <div class="flex flex-col h-full justify-between">
                    <div class="flex flex-col h-full justify-center">
                        <!-- Question -->
                        {#if current_question}
                            {#if current_question.image_url}
                                <div class="mb-6 flex justify-center">
                                    <img
                                        src={current_question.image_url}
                                        alt=""
                                        class="max-h-64 rounded-xl"
                                    />
                                </div>
                            {/if}

                            <div class="text-5xl font-medium text-center mb-8">
                                {current_question.content}
                            </div>

                            <!-- Options -->
                            <div class="grid grid-cols-1 gap-4 mb-8">
                                {#each current_question.options as option, i}
                                    <div
                                        class="px-6 py-6 rounded-xl text-2xl transition-all
                                            {i < revealed_count
                                            ? 'bg-white/10'
                                            : 'bg-white/5 opacity-60'}
                                            {i ===
                                            current_question.correct_answer &&
                                        (answers.length >= 4 ||
                                            timeRemaining == 0)
                                            ? 'ring-4 ring-green-500 bg-green-500/30'
                                            : ''}"
                                    >
                                        <span class="font-bold mr-3 opacity-60"
                                            >{optionLetter(i)}.</span
                                        >
                                        {#if i < revealed_count}
                                            {option}
                                        {:else}
                                            <span class="opacity-30">...</span>
                                        {/if}
                                    </div>
                                {/each}
                            </div>
                        {/if}
                    </div>
                    {#if !timer_ends_at}
                        <button
                            on:click={revealOption}
                            class="w-fit mx-auto px-6 py-3 bg-blue-900 hover:bg-blue-800 rounded-lg font-semibold transition-all"
                        >
                            Reveal Option ({revealed_count}/{current_question
                                ?.options?.length || 4})
                        </button>
                    {/if}
                    <!-- Next question button (when all answered) -->
                    {#if answers.length >= 4 || timeRemaining == 0}
                        <button
                            on:click={nextQuestion}
                            class="w-fit mx-auto mt-6 px-8 py-4 bg-blue-900 hover:bg-blue-800 rounded-xl font-bold transition-all"
                        >
                            Next Question →
                        </button>
                    {/if}
                </div>
            </div>
        </div>

        <!-- Real-time result boxes -->
        {#if answers.length > 0}
            <div
                class="grid grid-cols-4 gap-4 mt-auto fixed top-1/2 left-[2.5vw] w-[95vw] -translate-y-1/2 z-50"
            >
                {#each sortedAnswers as answer, i}
                    {@const colors = houseColors[answer.house]}
                    <div
                        class="p-6 rounded-xl {colors.bg} text-white text-center animate-pop-in"
                    >
                        <div class="font-bold text-3xl">
                            {answer.team_name}
                        </div>
                        <div class="text-4xl my-2">
                            {answer.is_correct
                                ? "✓"
                                : answer.timed_out
                                  ? "⏱"
                                  : "✗"}
                        </div>
                        <div class="font-bold text-2xl">
                            +{answer.points_earned}
                        </div>
                        <div class="text-lg opacity-90">
                            {answer.timed_out
                                ? "Time up"
                                : formatTime(answer.time_ms)}
                        </div>
                    </div>
                {/each}
            </div>
        {/if}
    {:else if game_session.status === "round_end"}
        <div class="h-screen flex flex-col items-center justify-center">
            <h2 class="text-4xl font-bold mb-8">
                {current_round?.name} Complete!
            </h2>

            <div class="grid grid-cols-4 gap-6 mb-12">
                {#each leaderboard as team, i}
                    {@const colors = houseColors[team.house]}
                    <div
                        class="py-6 px-24 rounded-2xl {colors.bg} text-white text-center"
                    >
                        <div class="text-4xl mb-2">{getRankEmoji(i + 1)}</div>
                        <div class="font-bold text-2xl">{team.name}</div>
                        <div class="text-4xl font-mono mt-4">
                            {team.total_score}
                        </div>
                    </div>
                {/each}
            </div>

            <button
                on:click={nextRound}
                class="px-6 py-4 bg-blue-900 hover:bg-blue-800 rounded-xl text-lg font-bold transition-all"
            >
                Next Round →
            </button>
        </div>
    {:else if game_session.status === "finished"}
        <div class="h-screen flex flex-col items-center justify-center p-8">
            <h1 class="text-5xl font-bold mb-8">Final Results</h1>

            <div class="grid grid-cols-4 gap-6">
                {#each leaderboard as team, i}
                    {@const colors = houseColors[team.house]}
                    <div
                        class="p-12 rounded-2xl {colors.bg} text-white text-center {i ===
                        0
                            ? 'scale-110 ring-4 ring-yellow-400'
                            : ''}"
                    >
                        <div class="text-5xl mb-3">{getRankEmoji(i + 1)}</div>
                        <div class="font-bold text-3xl">{team.name}</div>
                        <div class="text-5xl font-mono mt-4">
                            {team.total_score}
                        </div>
                    </div>
                {/each}
            </div>
        </div>
    {/if}
</div>

<style>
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
