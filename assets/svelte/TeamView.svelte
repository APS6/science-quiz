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

    // House colors with tints
    const houseStyles = {
        ganges: {
            bg: "bg-red-50",
            accent: "bg-red-500",
            text: "text-red-800",
            border: "border-red-300",
        },
        satluj: {
            bg: "bg-green-50",
            accent: "bg-green-500",
            text: "text-green-800",
            border: "border-green-300",
        },
        chenab: {
            bg: "bg-yellow-50",
            accent: "bg-yellow-500",
            text: "text-yellow-800",
            border: "border-yellow-300",
        },
        yamuna: {
            bg: "bg-blue-50",
            accent: "bg-blue-500",
            text: "text-blue-800",
            border: "border-blue-300",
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

<div class="min-h-screen {style.bg} flex flex-col">
    <!-- Header -->
    <header
        class="p-4 flex justify-between items-center border-b {style.border}"
    >
        <div class="flex items-center gap-3">
            <div>
                <h1 class="text-xl font-bold {style.text}">{team.name}</h1>
                {#if current_round}
                    <p class="text-sm opacity-70">{current_round.name}</p>
                {/if}
            </div>
        </div>
        <div class="text-right">
            <div class="text-3xl font-bold {style.text}">
                {team.total_score}
            </div>
            <div class="text-xs opacity-60">points</div>
        </div>
    </header>

    <!-- Main content -->
    <main class="flex-1 flex flex-col p-6">
        {#if game_session.status === "waiting"}
            <div class="flex-1 flex flex-col items-center justify-center">
                <h2 class="text-2xl font-bold {style.text} mb-2">Ready!</h2>
                <p class="opacity-70">Waiting for game to start...</p>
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

            <div class="text-xl font-medium text-center mb-6 {style.text}">
                {current_question.content}
            </div>

            <!-- Options -->
            <div class="space-y-3 flex-1">
                {#each current_question.options as option, i}
                    {#if i < revealed_count}
                        <button
                            on:click={() => selectAnswer(i)}
                            disabled={answer_locked || answerSubmitted}
                            class="w-full p-4 rounded-xl text-left transition-all text-lg
                                {selectedAnswer === i
                                ? style.accent + ' text-white'
                                : 'bg-white ' + style.border + ' border-2'}
                                {answer_locked || answerSubmitted
                                ? 'opacity-60'
                                : 'hover:shadow-md'}"
                        >
                            <span class="font-bold mr-3"
                                >{optionLetter(i)}.</span
                            >
                            {option}
                        </button>
                    {:else}
                        <div
                            class="w-full p-4 rounded-xl border-2 border-dashed border-gray-200 text-gray-400"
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
                    class="mt-6 w-full py-4 {style.accent} text-white rounded-xl text-xl font-bold
                        hover:opacity-90 transition-all transform hover:scale-[1.02]"
                >
                    Lock Answer
                </button>
            {/if}

            {#if answer_locked || answerSubmitted}
                <div class="mt-6 text-center text-xl {style.text} opacity-80">
                    ✓ Answer Locked
                </div>
            {/if}
        {:else if game_session.status === "round_end"}
            <div class="flex-1 flex flex-col items-center justify-center">
                <h2 class="text-2xl font-bold {style.text} mb-4">
                    Round Complete!
                </h2>
                <div class="text-5xl font-mono font-bold {style.text}">
                    {team.total_score}
                </div>
                <p class="mt-4 opacity-70">Waiting for next round...</p>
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
    <footer class="p-3 border-t {style.border} bg-white/50">
        <div class="flex justify-around">
            {#each all_teams as t}
                <div class="text-center px-3">
                    <div class="text-xs opacity-60">{t.name}</div>
                    <div
                        class="font-mono font-bold {t.id === team.id
                            ? style.text
                            : 'text-gray-600'}"
                    >
                        {t.total_score}
                    </div>
                </div>
            {/each}
        </div>
    </footer>
</div>
