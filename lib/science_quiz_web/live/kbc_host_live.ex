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
        <div class="h-screen w-full grid place-items-center bg-blue-950">
          <button
            class="p-6 text-2xl font-bold rounded-xl bg-blue-800 text-white "
            phx-click="start_quiz"
          >
            Start the Quiz
          </button>
        </div>
      <% "finished" -> %>
        <div class="h-screen w-full flex flex-col items-center justify-center gap-4 bg-blue-950">
          <h1 class="text-6xl font-bold text-white">Final Score</h1>
          <span class="text-9xl font-bold text-white">{@session.score}</span>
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
