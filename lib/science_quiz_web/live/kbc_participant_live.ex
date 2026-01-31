defmodule ScienceQuizWeb.KbcParticipantLive do
  @moduledoc """
  LiveView for KBC-style quiz participant view. Read-only display that
  syncs with the host's actions via PubSub.
  """
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes

  @impl true
  def render(assigns) do
    ~H"""
    <%= case @session.status do %>
      <% "waiting" -> %>
        <div class="h-screen w-full relative overflow-hidden bg-gradient-to-br from-slate-950 via-slate-900 to-slate-950">
          <div
            class="fixed inset-0 opacity-10 pointer-events-none"
            style="background-image: linear-gradient(90deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%), linear-gradient(0deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%); background-size: 60px 60px;"
          >
          </div>
          <div class="h-full flex flex-col items-center justify-center gap-6 relative z-10">
            <img src="/images/dpslogo.png" alt="DPS logo" width="130" class="drop-shadow-lg" />
            <h1 class="text-9xl font-bold text-white tracking-wider drop-shadow-[0_0_30px_rgba(34,211,238,0.5)]">
              SCIENCE QUIZ
            </h1>
            <h2 class="text-8xl text-cyan-300 font-light tracking-widest">2025-26</h2>
            <p class="mt-4 text-xl text-cyan-400 tracking-wider animate-pulse">
              Waiting for host to start...
            </p>
          </div>
        </div>
      <% "finished" -> %>
        <div class="h-screen w-full relative overflow-hidden bg-gradient-to-br from-slate-950 via-slate-900 to-slate-950">
          <div
            class="fixed inset-0 opacity-10 pointer-events-none"
            style="background-image: linear-gradient(90deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%), linear-gradient(0deg, transparent 98%, rgba(34, 211, 238, 0.3) 98%); background-size: 60px 60px;"
          >
          </div>
          <div class="h-full flex flex-col items-center justify-center gap-6 relative z-10">
            <div class="text-cyan-400 uppercase tracking-[0.3em] text-lg">Analysis Complete</div>
            <h1 class="text-6xl font-bold text-white tracking-wider drop-shadow-[0_0_30px_rgba(34,211,238,0.5)]">
              YOUR SCORE
            </h1>
            <div class="mt-8 bg-black/40 border-2 border-cyan-400 rounded-2xl px-16 py-8 backdrop-blur-sm">
              <span class="text-9xl font-mono font-bold text-white drop-shadow-[0_0_20px_rgba(34,211,238,0.5)]">
                {@session.score}
              </span>
            </div>
          </div>
        </div>
      <% "in_progress" -> %>
        <.svelte
          name="Participant"
          props={
            %{
              session: @session,
              current_question: @current_question,
              disabled_options: @disabled_options,
              selected_answer: @selected_answer,
              timer_ends_at: @timer_ends_at,
              timer_stopped: @timer_stopped,
              exact_time_remaining: @exact_time_remaining,
              answer_revealed: @answer_revealed,
              revealed_count: @revealed_count
            }
          }
          socket={@socket}
        />
    <% end %>
    """
  end

  @impl true
  def mount(%{"id" => session_id}, _session, socket) do
    quiz_session = Quizzes.get_quiz_session!(session_id)

    current_question =
      Enum.at(quiz_session.quiz.solo_questions, quiz_session.current_position - 1)

    Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "quiz_session:#{session_id}")

    # Request current state from host
    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "host:#{session_id}",
      {:request_state, self()}
    )

    {:ok,
     socket
     |> assign(:page_title, "Science Quiz")
     |> assign(:session, quiz_session)
     |> assign(:current_question, current_question)
     |> assign(:disabled_options, [])
     |> assign(:selected_answer, nil)
     |> assign(:timer_ends_at, nil)
     |> assign(:timer_stopped, true)
     |> assign(:exact_time_remaining, nil)
     |> assign(:answer_revealed, false)
     |> assign(:revealed_count, 0), layout: false}
  end

  @impl true
  def handle_info(
        {:new_question, %{current_question: current_question, timer_stopped: timer_stopped}},
        socket
      ) do
    {:noreply,
     socket
     |> assign(:current_question, current_question)
     |> assign(:timer_ends_at, nil)
     |> assign(:disabled_options, [])
     |> assign(:selected_answer, nil)
     |> assign(:timer_stopped, timer_stopped)
     |> assign(:exact_time_remaining, current_question.time * 1000)
     |> assign(:answer_revealed, false)
     |> assign(:revealed_count, 0)}
  end

  def handle_info({:update_session, params}, socket) do
    timer_ends_at = Map.get(params, :timer_ends_at, nil)
    timer_stopped = Map.get(params, :timer_stopped, socket.assigns.timer_stopped)

    {:noreply,
     socket
     |> assign(:session, params.updated_session)
     |> assign(:timer_ends_at, timer_ends_at)
     |> assign(:timer_stopped, timer_stopped)}
  end

  def handle_info(
        {:used_lifeline, %{session: updated_session, disabled: disabled_options}},
        socket
      ) do
    {:noreply,
     socket
     |> assign(:session, updated_session)
     |> assign(:disabled_options, disabled_options)}
  end

  def handle_info(
        {:answer_selected,
         %{score: score, selected_answer: selected_answer, time_remaining: time_remaining}},
        socket
      ) do
    exact_time_remaining = (time_remaining || 0) * 1000

    {:noreply,
     socket
     |> assign(:session, Map.put(socket.assigns.session, :score, score))
     |> assign(:selected_answer, selected_answer)
     |> assign(:timer_stopped, true)
     |> assign(:exact_time_remaining, exact_time_remaining)
     |> assign(:answer_revealed, true)}
  end

  def handle_info({:state_snapshot, state}, socket) do
    {:noreply,
     socket
     |> assign(:timer_ends_at, state.timer_ends_at)
     |> assign(:disabled_options, state.disabled_options)
     |> assign(:timer_stopped, state.timer_stopped)
     |> assign(:exact_time_remaining, state.time_remaining)}
  end

  def handle_info({:stop_timer, %{time_remaining: time_remaining}}, socket) do
    {:noreply,
     socket
     |> assign(:timer_stopped, true)
     |> assign(:exact_time_remaining, time_remaining)}
  end

  def handle_info({:resume_timer, %{timer_ends_at: timer_ends_at}}, socket) do
    {:noreply,
     socket
     |> assign(:timer_ends_at, timer_ends_at)
     |> assign(:timer_stopped, false)}
  end

  def handle_info({:reveal_option, %{revealed_count: revealed_count}}, socket) do
    {:noreply, assign(socket, :revealed_count, revealed_count)}
  end

  def handle_info(_msg, socket) do
    {:noreply, socket}
  end
end
