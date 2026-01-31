defmodule ScienceQuizWeb.KbcHostLive do
  @moduledoc """
  LiveView for KBC-style quiz host. Controls the quiz flow, timer, and lifelines.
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
          <div class="h-full flex flex-col items-center justify-center gap-8 relative z-10">
            <img src="/images/dpslogo.png" alt="DPS logo" width="120" class="drop-shadow-lg" />
            <h1 class="text-8xl font-bold text-white tracking-wider drop-shadow-[0_0_30px_rgba(34,211,238,0.5)]">
              SCIENCE QUIZ
            </h1>
            <h2 class="text-5xl text-cyan-300 font-light tracking-widest">2025-26</h2>
            <button
              class="mt-8 px-12 py-5 text-xl font-bold tracking-wider bg-gradient-to-r from-cyan-700 to-cyan-600 border-2 border-cyan-400 rounded-lg shadow-lg shadow-cyan-500/30 hover:shadow-cyan-500/50 hover:-translate-y-1 transition-all text-white"
              phx-click="start_quiz"
            >
              INITIALIZE QUIZ
            </button>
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
              FINAL SCORE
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
          name="QuizHost"
          props={
            %{
              session: @session,
              current_question: @current_question,
              disabled_options: @disabled_options,
              timer_ends_at: @timer_ends_at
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
    quiz = Quizzes.get_quiz_with_questions!(socket.assigns.current_scope, quiz_session.quiz_id)
    current_question = Enum.at(quiz.solo_questions, quiz_session.current_position - 1)

    time_remaining =
      case quiz_session.status do
        "in_progress" -> current_question.time * 1000
        _ -> nil
      end

    Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "host:#{session_id}")

    {:ok,
     socket
     |> assign(:page_title, "Host: #{quiz.title}")
     |> assign(:session, quiz_session)
     |> assign(:quiz, quiz)
     |> assign(:current_question, current_question)
     |> assign(:disabled_options, [])
     |> assign(:timer_ends_at, nil)
     |> assign(:time_remaining, time_remaining)
     |> assign(:timer_stopped, true)}
  end

  @impl true
  def handle_event("start_quiz", _params, socket) do
    case Quizzes.start_quiz_session(socket.assigns.session) do
      {:ok, updated_session} ->
        time_remaining = socket.assigns.current_question.time * 1000

        Phoenix.PubSub.broadcast(
          ScienceQuiz.PubSub,
          "quiz_session:#{socket.assigns.session.id}",
          {:update_session, %{updated_session: updated_session, timer_stopped: true}}
        )

        {:noreply,
         socket
         |> assign(:session, updated_session)
         |> assign(:time_remaining, time_remaining)
         |> assign(:timer_stopped, true)}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to start quiz")}
    end
  end

  def handle_event(
        "answer_selected",
        %{"answer" => selected_answer, "time_remaining" => time_remaining},
        socket
      ) do
    question = socket.assigns.current_question

    score =
      if question.correct_answer == selected_answer do
        socket.assigns.session.score + question.points
      else
        socket.assigns.session.score
      end

    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "quiz_session:#{socket.assigns.session.id}",
      {:answer_selected,
       %{score: score, selected_answer: selected_answer, time_remaining: time_remaining}}
    )

    {:noreply, socket}
  end

  def handle_event("next_question", %{"answer" => selected_answer}, socket) do
    question = socket.assigns.current_question

    score =
      if question.correct_answer == selected_answer do
        socket.assigns.session.score + question.points
      else
        socket.assigns.session.score
      end

    if socket.assigns.session.current_position < length(socket.assigns.quiz.solo_questions) do
      case Quizzes.advance_to_next_question(socket.assigns.session, score) do
        {:ok, updated_session} ->
          quiz = socket.assigns.quiz
          current_question = Enum.at(quiz.solo_questions, updated_session.current_position - 1)
          time_remaining = current_question.time * 1000

          Phoenix.PubSub.broadcast(
            ScienceQuiz.PubSub,
            "quiz_session:#{socket.assigns.session.id}",
            {:new_question, %{current_question: current_question, timer_stopped: true}}
          )

          {:noreply,
           socket
           |> assign(:session, updated_session)
           |> assign(:current_question, current_question)
           |> assign(:disabled_options, [])
           |> assign(:timer_ends_at, nil)
           |> assign(:time_remaining, time_remaining)
           |> assign(:timer_stopped, true)}

        {:error, _changeset} ->
          {:noreply, put_flash(socket, :error, "Failed to advance question")}
      end
    else
      case Quizzes.finish_quiz_session(socket.assigns.session, score) do
        {:ok, updated_session} ->
          Phoenix.PubSub.broadcast(
            ScienceQuiz.PubSub,
            "quiz_session:#{socket.assigns.session.id}",
            {:update_session, %{updated_session: updated_session}}
          )

          {:noreply,
           socket
           |> assign(:session, updated_session)
           |> assign(:current_question, nil)}

        {:error, _changeset} ->
          {:noreply, put_flash(socket, :error, "Failed to finish quiz")}
      end
    end
  end

  def handle_event("use_lifeline", %{"lifeline" => lifeline}, socket) do
    case lifeline do
      "5050" ->
        correct_index = socket.assigns.current_question.correct_answer

        disabled_indexes =
          socket.assigns.current_question.options
          |> Enum.with_index()
          |> Enum.reject(fn {_option, index} -> index == correct_index end)
          |> Enum.map(fn {_option, index} -> index end)
          |> Enum.take_random(2)

        case Quizzes.update_quiz_session(socket.assigns.session, %{lifeline_1_used: true}) do
          {:ok, updated_session} ->
            Phoenix.PubSub.broadcast(
              ScienceQuiz.PubSub,
              "quiz_session:#{socket.assigns.session.id}",
              {:used_lifeline, %{session: updated_session, disabled: disabled_indexes}}
            )

            {:noreply,
             socket
             |> assign(:session, updated_session)
             |> assign(:disabled_options, disabled_indexes)}

          {:error, _changeset} ->
            {:noreply, put_flash(socket, :error, "Failed to use lifeline")}
        end

      "audience_poll" ->
        case Quizzes.update_quiz_session(socket.assigns.session, %{lifeline_2_used: true}) do
          {:ok, updated_session} ->
            Phoenix.PubSub.broadcast(
              ScienceQuiz.PubSub,
              "quiz_session:#{socket.assigns.session.id}",
              {:used_lifeline,
               %{session: updated_session, disabled: socket.assigns.disabled_options}}
            )

            {:noreply, assign(socket, :session, updated_session)}

          {:error, _changeset} ->
            {:noreply, put_flash(socket, :error, "Failed to use lifeline")}
        end

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("reveal_option", %{"revealed_count" => revealed_count}, socket) do
    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "quiz_session:#{socket.assigns.session.id}",
      {:reveal_option, %{revealed_count: revealed_count}}
    )

    {:noreply, socket}
  end

  def handle_event("stop_timer", %{"time_remaining" => time_remaining}, socket) do
    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "quiz_session:#{socket.assigns.session.id}",
      {:stop_timer, %{time_remaining: time_remaining}}
    )

    {:noreply,
     socket
     |> assign(:time_remaining, time_remaining)
     |> assign(:timer_stopped, true)}
  end

  def handle_event("resume_timer", %{"time_remaining" => time_remaining}, socket) do
    timer_ends_at = System.system_time(:millisecond) + time_remaining

    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "quiz_session:#{socket.assigns.session.id}",
      {:resume_timer, %{timer_ends_at: timer_ends_at}}
    )

    {:noreply,
     socket
     |> assign(:timer_ends_at, timer_ends_at)
     |> assign(:timer_stopped, false)}
  end

  @impl true
  def handle_info({:request_state, sender_pid}, socket) do
    state = %{
      timer_ends_at: socket.assigns.timer_ends_at,
      disabled_options: socket.assigns.disabled_options,
      timer_stopped: socket.assigns.timer_stopped,
      time_remaining: socket.assigns.time_remaining
    }

    send(sender_pid, {:state_snapshot, state})
    {:noreply, socket}
  end
end
