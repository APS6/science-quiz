<script>
    import { onDestroy } from "svelte";

    export let live; // Phoenix LiveView push events
    export let team;
    export let game_session;
    export let current_round;
    export let current_question;
    export let revealed_count;
    export let timer_ends_at;
    export let answer_locked;
    export let all_teams;
    export let answer_result = null;

    let selectedAnswer = null;
    let timeRemaining = null;
    let timerInterval;
    let answerSubmitted = false;
    let prevQuestionId = null;

    // Reset local state when question changes (answer_locked becomes false on new question)
    $: if (current_question && current_question.id !== prevQuestionId) {
        prevQuestionId = current_question.id;
        answerSubmitted = false;
        selectedAnswer = null;
        timeRemaining = null;
    }

    // House colors - dark theme versions
    const houseStyles = {
        ganges: {
            bg: "bg-red-900",
            accent: "bg-red-600",
            accentHover: "hover:bg-red-700",
            text: "text-red-400",
            border: "border-red-600",
            headerBg: "bg-red-950",
        },
        satluj: {
            bg: "bg-green-900",
            accent: "bg-green-600",
            accentHover: "hover:bg-green-700",
            text: "text-green-400",
            border: "border-green-600",
            headerBg: "bg-green-950",
        },
        chenab: {
            bg: "bg-yellow-900",
            accent: "bg-yellow-600",
            accentHover: "hover:bg-yellow-700",
            text: "text-yellow-400",
            border: "border-yellow-500",
            headerBg: "bg-yellow-950",
        },
        yamuna: {
            bg: "bg-blue-900",
            accent: "bg-blue-600",
            accentHover: "hover:bg-blue-700",
            text: "text-blue-400",
            border: "border-blue-600",
            headerBg: "bg-blue-950",
        },
    };

    $: style = houseStyles[team.house] || houseStyles.ganges;

    // Timer logic
    $: if (timer_ends_at && !answer_locked) {
        if (timerInterval) clearInterval(timerInterval);

        const updateTimer = () => {
            const endTime = new Date(timer_ends_at).getTime();
            const now = Date.now();
            timeRemaining = Math.max(0, Math.ceil((endTime - now) / 1000));

            if (timeRemaining === 0 && !answerSubmitted) {
                clearInterval(timerInterval);
                // Time's up! Submit timeout
                handleTimeUp();
            }
        };

        updateTimer();
        timerInterval = setInterval(updateTimer, 100);
    }

    $: if (answer_locked && timerInterval) {
        clearInterval(timerInterval);
    }

    onDestroy(() => {
        if (timerInterval) clearInterval(timerInterval);
    });

    function selectAnswer(index) {
        if (!answer_locked && !answerSubmitted) {
            selectedAnswer = index;
        }
    }

    function lockAnswer() {
        if (selectedAnswer !== null && !answerSubmitted) {
            answerSubmitted = true;

            // Calculate time taken
            let timeTaken = 0;
            if (timer_ends_at && current_round) {
                const totalTime = current_round.time_per_question * 1000;
                const endTime = new Date(timer_ends_at).getTime();
                const remaining = Math.max(0, endTime - Date.now());
                timeTaken = totalTime - remaining;
            }

            live.pushEvent("lock_answer", {
                answer: selectedAnswer,
                time_ms: Math.round(timeTaken),
            });
        }
    }

    function handleTimeUp() {
        if (!answerSubmitted) {
            if (selectedAnswer) {
                lockAnswer();
            } else {
                answerSubmitted = true;
                live.pushEvent("time_up", {});
            }
        }
    }

    function optionLetter(i) {
        return String.fromCharCode(65 + i);
    }
</script>

<div class="min-h-screen bg-slate-950 flex flex-col text-white">
    <!-- Header with house color -->
    <header
        class="p-4 flex justify-between items-center border-b {style.border} {style.headerBg}"
    >
        <div class="flex items-center gap-3">
            <div class="w-2 h-10 rounded {style.accent}"></div>
            <div>
                <h1 class="text-xl font-bold {style.text}">{team.name}</h1>
                {#if current_round}
                    <p class="text-sm text-slate-400">{current_round.name}</p>
                {/if}
            </div>
        </div>
        <div class="text-right">
            <div class="text-3xl font-bold {style.text}">
                {team.total_score}
            </div>
            <div class="text-xs text-slate-500">points</div>
        </div>
    </header>

    <!-- Main content -->
    <main class="flex-1 flex flex-col p-6">
        {#if game_session.status === "waiting"}
            <div class="flex-1 flex flex-col items-center justify-center">
                <h2 class="text-2xl font-bold {style.text} mb-2">Ready!</h2>
                <p class="text-slate-400">Waiting for game to start...</p>
            </div>
        {:else if game_session.status === "in_round" && current_question}
            <!-- Timer -->
            {#if timer_ends_at && !answer_locked}
                <div class="text-center mb-6">
                    <div
                        class="text-6xl font-mono font-bold {timeRemaining <= 5
                            ? 'text-red-500 animate-pulse'
                            : style.text}"
                    >
                        {timeRemaining ?? "--"}
                    </div>
                </div>
            {/if}

            <!-- Question -->
            {#if current_question.image_url}
                <div class="mb-4 flex justify-center">
                    <img
                        src={current_question.image_url}
                        alt=""
                        class="max-h-40 rounded-lg"
                    />
                </div>
            {/if}

            <div class="text-xl font-medium text-center mb-6 text-white">
                {current_question.content}
            </div>

            <!-- Options -->
            <div class="space-y-3 flex-1">
                {#each current_question.options as option, i}
                    {#if i < revealed_count}
                        <button
                            on:click={() => selectAnswer(i)}
                            disabled={answer_locked || answerSubmitted}
                            class="w-full p-4 rounded-xl text-left transition-all text-lg border-2
                                {selectedAnswer === i
                                ? 'bg-slate-600 text-white border-slate-400'
                                : 'bg-slate-800 border-slate-700 text-white'}
                                {answer_locked || answerSubmitted
                                ? 'opacity-60'
                                : 'hover:border-slate-500'}"
                        >
                            <span class="font-bold mr-3 {style.text}"
                                >{optionLetter(i)}.</span
                            >
                            {option}
                        </button>
                    {:else}
                        <div
                            class="w-full p-4 rounded-xl border-2 border-dashed border-slate-700 text-slate-600"
                        >
                            <span class="font-bold mr-3"
                                >{optionLetter(i)}.</span
                            >
                            ...
                        </div>
                    {/if}
                {/each}
            </div>

            <!-- Lock button -->
            {#if selectedAnswer !== null && !answer_locked && !answerSubmitted && revealed_count >= current_question.options.length}
                <button
                    on:click={lockAnswer}
                    class="mt-6 w-full py-4 bg-cyan-700 hover:bg-cyan-600 text-white rounded-xl text-xl font-bold
                        transition-all transform hover:scale-[1.02]"
                >
                    Lock Answer
                </button>
            {/if}

            {#if answer_locked || answerSubmitted}
                {#if answer_result}
                    <div class="mt-6 p-6 rounded-xl text-center {answer_result.is_correct ? 'bg-green-900/50 border-2 border-green-500' : answer_result.timed_out ? 'bg-yellow-900/50 border-2 border-yellow-500' : 'bg-red-900/50 border-2 border-red-500'}">
                        <div class="text-4xl mb-2">
                            {#if answer_result.is_correct}
                                ✓
                            {:else if answer_result.timed_out}
                                ⏱
                            {:else}
                                ✗
                            {/if}
                        </div>
                        <div class="text-2xl font-bold {answer_result.is_correct ? 'text-green-400' : answer_result.timed_out ? 'text-yellow-400' : 'text-red-400'}">
                            {#if answer_result.is_correct}
                                Correct!
                            {:else if answer_result.timed_out}
                                Time's Up!
                            {:else}
                                Wrong
                            {/if}
                        </div>
                        <div class="text-3xl font-mono font-bold mt-2 {answer_result.points_earned > 0 ? 'text-green-400' : 'text-slate-400'}">
                            +{answer_result.points_earned} pts
                        </div>
                    </div>
                {:else}
                    <div class="mt-6 text-center text-xl text-green-400">
                        ✓ Answer Locked
                    </div>
                {/if}
            {/if}
        {:else if game_session.status === "round_end"}
            <div class="flex-1 flex flex-col items-center justify-center">
                <h2 class="text-2xl font-bold {style.text} mb-4">
                    Module Complete!
                </h2>
                <div class="text-5xl font-mono font-bold {style.text}">
                    {team.total_score}
                </div>
                <p class="mt-4 text-slate-400">Waiting for next module...</p>
            </div>
        {:else if game_session.status === "finished"}
            <div class="flex-1 flex flex-col items-center justify-center">
                <h2 class="text-3xl font-bold {style.text} mb-2">Game Over!</h2>
                <div class="text-5xl font-mono font-bold {style.text}">
                    {team.total_score}
                </div>
            </div>
        {/if}
    </main>

    <!-- Mini scoreboard footer -->
    <footer class="p-3 border-t border-slate-800 bg-slate-900">
        <div class="flex justify-around">
            {#each all_teams as t}
                {@const tStyle = houseStyles[t.house] || houseStyles.ganges}
                <div class="text-center px-3">
                    <div class="text-xs {tStyle.text}">{t.name}</div>
                    <div
                        class="font-mono font-bold {t.id === team.id
                            ? 'text-white'
                            : 'text-slate-500'}"
                    >
                        {t.total_score}
                    </div>
                </div>
            {/each}
        </div>
    </footer>
</div>
