defmodule ScienceQuizWeb.QuizParticipantLive do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes

  def render(assigns) do
    ~H"""
    <%= case @session.status do %>
      <% "waiting" -> %>
        <div class="h-screen w-full grid place-items-center bg-[#14533C]">
          <img src="/images/banner.png" alt="DPS Mathematics day quiz" />
        </div>
      <% "finished" -> %>
        <div class="h-screen w-full flex flex-col items-center justify-center gap-4 bg-[#14533C]">
          <h1 class="text-6xl font-bold text-white">Your score</h1>
          <span class="text-9xl font-bold text-white">{@session.score}</span>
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
              answer_revealed: @answer_revealed
            }
          }
          socket={@socket}
        />
    <% end %>
    """
  end

  def mount(%{"id" => session_id}, _session, socket) do
    case Quizzes.get_quiz_session!(session_id) do
      quiz_session ->
        current_question =
          Quizzes.get_current_question(quiz_session)

        Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "quiz_session:" <> session_id)

        Phoenix.PubSub.broadcast(
          ScienceQuiz.PubSub,
          "host:" <> session_id,
          {:request_state, self()}
        )

        {:ok,
         socket
         |> assign(:page_title, "Mathematics Day Quiz | DPS Haldwani")
         |> assign(:session, quiz_session)
         |> assign(:current_question, current_question)
         |> assign(:disabled_options, [])
         |> assign(:selected_answer, nil)
         |> assign(:timer_ends_at, nil)
         |> assign(:timer_stopped, true)
         |> assign(:exact_time_remaining, nil)
         |> assign(:answer_revealed, false)}
    end
  end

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
     |> assign(:answer_revealed, false)}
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
     socket |> assign(session: updated_session) |> assign(disabled_options: disabled_options)}
  end

  def handle_info(
        {:answer_selected,
         %{score: score, selected_answer: selected_answer, time_remaining: time_remaining}},
        socket
      ) do
    exact_time_remaining = (time_remaining || 0) * 1000

    {:noreply,
     socket
     |> assign(session: Map.put(socket.assigns.session, :score, score))
     |> assign(selected_answer: selected_answer)
     |> assign(timer_stopped: true)
     |> assign(exact_time_remaining: exact_time_remaining)
     |> assign(answer_revealed: true)}
  end

  def handle_info({:state_snapshot, state}, socket) do
    {:noreply,
     socket
     |> assign(timer_ends_at: state.timer_ends_at)
     |> assign(disabled_options: state.disabled_options)
     |> assign(timer_stopped: state.timer_stopped)
     |> assign(exact_time_remaining: state.time_remaining)}
  end

  def handle_info({:stop_timer, %{time_remaining: time_remaining}}, socket) do
    {:noreply,
     socket
     |> assign(timer_stopped: true)
     |> assign(exact_time_remaining: time_remaining)}
  end

  def handle_info({:resume_timer, %{timer_ends_at: timer_ends_at}}, socket) do
    {:noreply,
     socket
     |> assign(timer_ends_at: timer_ends_at)
     |> assign(timer_stopped: false)}
  end
end
