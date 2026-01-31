defmodule ScienceQuizWeb.ScreenLive do
  @moduledoc """
  LiveView for the screen/projector display (no host controls).
  Uses the same HostView Svelte component but with show_controls=false.
  """
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Games

  @impl true
  def render(assigns) do
    ~H"""
    <.svelte
      name="HostView"
      props={
        %{
          game_session: @game_session,
          current_round: @current_round,
          current_question: @current_question,
          revealed_count: @revealed_count,
          timer_ends_at: @timer_ends_at && DateTime.to_iso8601(@timer_ends_at),
          teams: @teams,
          answers: @answers,
          show_controls: false,
          enable_sounds: true
        }
      }
      socket={@socket}
    />
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    game_session = Games.get_game_session!(id)

    # Subscribe to game updates
    Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "game:#{game_session.id}")

    socket =
      socket
      |> assign(:game_session, game_session)
      |> assign(:teams, Enum.sort_by(game_session.teams, & &1.house))
      |> assign(:current_round, game_session.current_round)
      |> assign(:current_question, nil)
      |> assign(:revealed_count, game_session.revealed_options_count)
      |> assign(:timer_ends_at, game_session.timer_ends_at)
      |> assign(:answers, [])
      |> load_current_question()

    {:ok, socket, layout: false}
  end

  defp load_current_question(socket) do
    game_session = socket.assigns.game_session

    if game_session.status == "in_round" and game_session.current_round_id do
      question = Games.get_current_question(game_session)

      # Load existing answers for this question
      answers =
        if question do
          Games.get_question_answers(question, game_session)
          |> Enum.map(&answer_to_map/1)
        else
          []
        end

      socket
      |> assign(:current_question, question)
      |> assign(:answers, answers)
    else
      socket
    end
  end

  defp answer_to_map(answer) do
    %{
      team_id: answer.team_id,
      team_name: answer.team.name,
      house: answer.team.house,
      is_correct: answer.is_correct,
      time_ms: answer.time_ms,
      points_earned: answer.points_earned,
      timed_out: is_nil(answer.time_ms)
    }
  end

  # ============================================
  # PubSub Handlers (receive-only, no control events)
  # ============================================

  @impl true
  def handle_info({:game_started, game_session}, socket) do
    game_session = Games.get_game_session!(game_session.id)

    {:noreply,
     socket
     |> assign(:game_session, game_session)
     |> assign(:current_round, game_session.current_round)
     |> assign(:revealed_count, 0)
     |> assign(:timer_ends_at, nil)
     |> assign(:answers, [])
     |> load_current_question()}
  end

  def handle_info({:option_revealed, revealed_count, timer_ends_at}, socket) do
    {:noreply,
     socket
     |> assign(:revealed_count, revealed_count)
     |> assign(:timer_ends_at, timer_ends_at)}
  end

  def handle_info({:answer_submitted, result}, socket) do
    answers = socket.assigns.answers ++ [result]
    game_session = Games.get_game_session!(socket.assigns.game_session.id)

    {:noreply,
     socket
     |> assign(:answers, answers)
     |> assign(:teams, Enum.sort_by(game_session.teams, & &1.house))}
  end

  def handle_info({:next_question, updated}, socket) do
    updated = Games.get_game_session!(updated.id)

    {:noreply,
     socket
     |> assign(:game_session, updated)
     |> assign(:teams, Enum.sort_by(updated.teams, & &1.house))
     |> assign(:revealed_count, 0)
     |> assign(:timer_ends_at, nil)
     |> assign(:answers, [])
     |> load_current_question()}
  end

  def handle_info({:round_ended, _round_id}, socket) do
    game_session = Games.get_game_session!(socket.assigns.game_session.id)

    {:noreply,
     socket
     |> assign(:game_session, game_session)
     |> assign(:teams, Enum.sort_by(game_session.teams, & &1.house))
     |> assign(:answers, [])}
  end

  def handle_info({:next_round, updated}, socket) do
    updated = Games.get_game_session!(updated.id)

    {:noreply,
     socket
     |> assign(:game_session, updated)
     |> assign(:current_round, updated.current_round)
     |> assign(:teams, Enum.sort_by(updated.teams, & &1.house))
     |> assign(:revealed_count, 0)
     |> assign(:timer_ends_at, nil)
     |> assign(:answers, [])
     |> load_current_question()}
  end

  def handle_info(_msg, socket) do
    {:noreply, socket}
  end
end
