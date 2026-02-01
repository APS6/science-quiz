defmodule ScienceQuizWeb.TeamLive do
  @moduledoc """
  LiveView for team tablets using Svelte component.
  """
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Games

  @impl true
  def render(assigns) do
    ~H"""
    <.svelte
      name="TeamView"
      props={
        %{
          team: @team,
          game_session: @game_session,
          current_round: @current_round,
          current_question: @current_question,
          revealed_count: @revealed_count,
          timer_ends_at: @timer_ends_at && DateTime.to_iso8601(@timer_ends_at),
          answer_locked: @answer_locked,
          all_teams: @all_teams,
          answer_result: @answer_result
        }
      }
      socket={@socket}
    />
    """
  end

  @impl true
  def mount(%{"id" => session_id, "house" => house}, _session, socket) do
    case Games.get_team_by_house(session_id, house) do
      nil ->
        {:ok,
         socket
         |> put_flash(:error, "Invalid house or game")
         |> redirect(to: "/")}

      team ->
        game_session = team.game_session

        # Subscribe to game updates
        Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "game:#{game_session.id}")

        socket =
          socket
          |> assign(:team, team)
          |> assign(:game_session, game_session)
          |> assign(:all_teams, Enum.sort_by(game_session.teams, & &1.house))
          |> assign(:current_round, game_session.current_round)
          |> assign(:current_question, nil)
          |> assign(:revealed_count, game_session.revealed_options_count)
          |> assign(:timer_ends_at, game_session.timer_ends_at)
          |> assign(:answer_locked, false)
          |> assign(:answer_result, nil)
          |> load_current_question()

        {:ok, socket, layout: false}
    end
  end

  defp load_current_question(socket) do
    game_session = socket.assigns.game_session

    if game_session.status == "in_round" and game_session.current_round_id do
      question = Games.get_current_question(game_session)

      # Check if this team has already answered
      answer_locked =
        if question do
          answers = Games.get_question_answers(question, game_session)
          Enum.any?(answers, &(&1.team_id == socket.assigns.team.id))
        else
          false
        end

      socket
      |> assign(:current_question, question)
      |> assign(:answer_locked, answer_locked)
    else
      socket
    end
  end

  # ============================================
  # Event Handlers
  # ============================================

  @impl true
  def handle_event("lock_answer", %{"answer" => selected_answer, "time_ms" => time_ms}, socket) do
    if socket.assigns.answer_locked do
      {:noreply, socket}
    else
      team = socket.assigns.team
      question = socket.assigns.current_question

      {:ok, _answer, result} = Games.submit_answer(team, question, selected_answer, time_ms)

      # Broadcast to host for real-time display
      Phoenix.PubSub.broadcast(
        ScienceQuiz.PubSub,
        "game:#{socket.assigns.game_session.id}",
        {:answer_submitted, result}
      )

      {:noreply,
       socket
       |> assign(:answer_locked, true)
       |> assign(:answer_result, result)}
    end
  end

  def handle_event("time_up", _params, socket) do
    if socket.assigns.answer_locked || is_nil(socket.assigns.current_question) do
      {:noreply, socket}
    else
      team = socket.assigns.team
      question = socket.assigns.current_question

      case Games.submit_timeout(team, question) do
        {:ok, :already_answered} ->
          {:noreply, socket}

        {:ok, _answer, result} ->
          Phoenix.PubSub.broadcast(
            ScienceQuiz.PubSub,
            "game:#{socket.assigns.game_session.id}",
            {:answer_submitted, result}
          )

          {:noreply,
           socket
           |> assign(:answer_locked, true)
           |> assign(:answer_result, result)}
      end
    end
  end

  # ============================================
  # PubSub Handlers
  # ============================================

  @impl true
  def handle_info({:game_started, game_session}, socket) do
    game_session = Games.get_game_session!(game_session.id)
    team = Games.get_team!(socket.assigns.team.id)

    {:noreply,
     socket
     |> assign(:game_session, game_session)
     |> assign(:team, team)
     |> assign(:all_teams, Enum.sort_by(game_session.teams, & &1.house))
     |> assign(:current_round, game_session.current_round)
     |> assign(:revealed_count, game_session.revealed_options_count)
     |> assign(:answer_locked, false)
     |> assign(:answer_result, nil)
     |> load_current_question()}
  end

  def handle_info({:option_revealed, revealed_count, timer_ends_at}, socket) do
    {:noreply,
     socket
     |> assign(:revealed_count, revealed_count)
     |> assign(:timer_ends_at, timer_ends_at)}
  end

  def handle_info({:next_question, game_session}, socket) do
    game_session = Games.get_game_session!(game_session.id)
    team = Games.get_team!(socket.assigns.team.id)

    {:noreply,
     socket
     |> assign(:game_session, game_session)
     |> assign(:team, team)
     |> assign(:all_teams, Enum.sort_by(game_session.teams, & &1.house))
     |> assign(:revealed_count, game_session.revealed_options_count)
     |> assign(:timer_ends_at, game_session.timer_ends_at)
     |> assign(:answer_locked, false)
     |> assign(:answer_result, nil)
     |> load_current_question()}
  end

  def handle_info({:round_ended, _round_id}, socket) do
    game_session = Games.get_game_session!(socket.assigns.game_session.id)
    team = Games.get_team!(socket.assigns.team.id)

    {:noreply,
     socket
     |> assign(:game_session, game_session)
     |> assign(:team, team)
     |> assign(:all_teams, Enum.sort_by(game_session.teams, & &1.house))}
  end

  def handle_info({:next_round, game_session}, socket) do
    game_session = Games.get_game_session!(game_session.id)
    team = Games.get_team!(socket.assigns.team.id)

    {:noreply,
     socket
     |> assign(:game_session, game_session)
     |> assign(:team, team)
     |> assign(:all_teams, Enum.sort_by(game_session.teams, & &1.house))
     |> assign(:current_round, game_session.current_round)
     |> assign(:revealed_count, game_session.revealed_options_count)
     |> assign(:timer_ends_at, nil)
     |> assign(:answer_locked, false)
     |> assign(:answer_result, nil)
     |> load_current_question()}
  end

  def handle_info({:answer_submitted, _result}, socket) do
    # Update team scores from broadcast
    team = Games.get_team!(socket.assigns.team.id)
    game_session = Games.get_game_session!(socket.assigns.game_session.id)

    {:noreply,
     socket
     |> assign(:team, team)
     |> assign(:all_teams, Enum.sort_by(game_session.teams, & &1.house))}
  end

  def handle_info(_msg, socket) do
    {:noreply, socket}
  end
end
