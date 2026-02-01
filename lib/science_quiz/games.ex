defmodule ScienceQuiz.Games do
  @moduledoc """
  The Games context - manages game sessions, teams, and scoring.
  """

  import Ecto.Query, warn: false
  alias ScienceQuiz.Repo
  alias ScienceQuiz.Games.{GameSession, Team, TeamAnswer}
  alias ScienceQuiz.Quizzes.{Quiz, Round, Question}

  # Scoring constants
  # Time penalty: no penalty under 10 seconds, then -1 for every 5 seconds after
  @grace_period_sec 10
  @penalty_interval_sec 5

  # ============================================
  # Game Session Functions
  # ============================================

  @doc """
  Creates a new game session for a quiz with 4 house teams.

  Accepts an optional `starting_points` map where keys are house names (e.g. "ganges")
  and values are the starting point values. This is useful for carrying over points
  from a previous quiz round (like KBC).

  ## Examples

      # Without starting points (all teams start at 0)
      create_game_session(quiz)

      # With starting points from previous round
      create_game_session(quiz, %{"ganges" => 100, "satluj" => 50, "chenab" => 75, "yamuna" => 25})
  """
  def create_game_session(%Quiz{} = quiz, starting_points \\ %{}) do
    Repo.transaction(fn ->
      # Create the game session
      {:ok, game_session} =
        %GameSession{}
        |> GameSession.changeset(%{quiz_id: quiz.id, status: "waiting"})
        |> Repo.insert()

      # Create 4 house teams with optional starting points
      teams =
        Enum.map(Team.house_keys(), fn house ->
          info = Team.house_info(house)
          initial_score = Map.get(starting_points, house, 0)

          {:ok, team} =
            %Team{}
            |> Team.changeset(%{
              name: info.name,
              house: house,
              game_session_id: game_session.id,
              total_score: initial_score
            })
            |> Repo.insert()

          team
        end)

      %{game_session | teams: teams}
    end)
  end

  @doc """
  Gets a game session by ID with teams preloaded.
  """
  def get_game_session!(id) do
    GameSession
    |> preload([:teams, :current_round, quiz: [rounds: :questions]])
    |> Repo.get!(id)
  end

  @doc """
  Gets a game session by ID (no preloads).
  """
  def get_game_session(id) do
    Repo.get(GameSession, id)
  end

  @doc """
  Starts a game session by moving to the first round.
  """
  def start_game(%GameSession{} = game_session) do
    quiz = Repo.preload(game_session, quiz: [rounds: :questions]).quiz
    first_round = Enum.min_by(quiz.rounds, & &1.position)

    game_session
    |> GameSession.start_changeset(first_round.id)
    |> Repo.update()
  end

  @doc """
  Reveals the next option for the current question.
  Returns {:ok, updated_session} or {:error, :all_revealed} if all options are shown.
  """
  def reveal_next_option(%GameSession{} = game_session) do
    question = get_current_question(game_session)
    option_count = length(question.options)
    current_revealed = game_session.revealed_options_count

    if current_revealed >= option_count do
      {:error, :all_revealed}
    else
      new_count = current_revealed + 1
      is_last_option = new_count == option_count

      # If last option revealed, start the timer
      timer_ends_at =
        if is_last_option do
          round = Repo.get!(Round, game_session.current_round_id)
          DateTime.add(DateTime.utc_now(), round.time_per_question, :second)
        else
          nil
        end

      game_session
      |> GameSession.changeset(%{
        revealed_options_count: new_count,
        timer_ends_at: timer_ends_at
      })
      |> Repo.update()
    end
  end

  @doc """
  Advances to the next question in the current round.
  Returns {:ok, session, :next_question} or {:ok, session, :round_end} if round is over.
  """
  def advance_to_next_question(%GameSession{} = game_session) do
    round = Repo.preload(game_session, current_round: :questions).current_round
    question_count = length(round.questions)
    next_position = game_session.current_question_position + 1

    if next_position > question_count do
      # Round is over
      {:ok, updated} =
        game_session
        |> GameSession.changeset(%{
          status: "round_end",
          timer_ends_at: nil
        })
        |> Repo.update()

      {:ok, updated, :round_end}
    else
      {:ok, updated} =
        game_session
        |> GameSession.changeset(%{
          current_question_position: next_position,
          revealed_options_count: 0,
          timer_ends_at: nil
        })
        |> Repo.update()

      {:ok, updated, :next_question}
    end
  end

  @doc """
  Starts the next round. Returns {:ok, session} or {:error, :no_more_rounds}.
  """
  def start_next_round(%GameSession{} = game_session) do
    quiz = Repo.preload(game_session, quiz: :rounds).quiz
    current_round = Repo.get!(Round, game_session.current_round_id)

    next_round =
      quiz.rounds
      |> Enum.find(fn r -> r.position > current_round.position end)

    if next_round do
      {:ok, updated} =
        game_session
        |> GameSession.changeset(%{
          status: "in_round",
          current_round_id: next_round.id,
          current_question_position: 1,
          revealed_options_count: 0,
          timer_ends_at: nil
        })
        |> Repo.update()

      {:ok, updated}
    else
      # No more rounds, finish the game
      {:ok, updated} =
        game_session
        |> GameSession.changeset(%{
          status: "finished",
          ended_at: DateTime.utc_now(:second)
        })
        |> Repo.update()

      {:ok, updated}
    end
  end

  @doc """
  Gets the current question for a game session.
  """
  def get_current_question(%GameSession{} = game_session) do
    Question
    |> where([q], q.round_id == ^game_session.current_round_id)
    |> where([q], q.position == ^game_session.current_question_position)
    |> Repo.one()
  end

  # ============================================
  # Team Functions
  # ============================================

  @doc """
  Gets a team by game session ID and house name.
  """
  def get_team_by_house(game_session_id, house) do
    Team
    |> where([t], t.game_session_id == ^game_session_id and t.house == ^house)
    |> preload(game_session: [:teams, :current_round, quiz: [rounds: :questions]])
    |> Repo.one()
  end

  @doc """
  Gets a team by ID with game session preloaded.
  """
  def get_team!(id) do
    Team
    |> preload(game_session: [:teams, :current_round, quiz: [rounds: :questions]])
    |> Repo.get!(id)
  end

  @doc """
  Gets all teams for a game session, ordered by score (descending).
  """
  def get_leaderboard(%GameSession{} = game_session) do
    Team
    |> where([t], t.game_session_id == ^game_session.id)
    |> order_by([t], desc: t.total_score)
    |> Repo.all()
  end

  # ============================================
  # Scoring Functions
  # ============================================

  @doc """
  Submits an answer for a team. Calculates and awards points immediately.
  Broadcasts the result to the host.
  """
  def submit_answer(%Team{} = team, %Question{} = question, selected_answer, time_ms) do
    is_correct = question.correct_answer == selected_answer

    # Calculate points: question points minus time penalty
    # No penalty under 10 seconds, then -1 for 10-15s, -2 for 15-20s, etc.
    points_earned =
      if is_correct and time_ms do
        time_sec = time_ms / 1000
        penalty_time = max(time_sec - @grace_period_sec, 0)

        penalty =
          trunc(penalty_time / @penalty_interval_sec) + if penalty_time > 0, do: 1, else: 0

        max(question.points - penalty, 0)
      else
        0
      end

    {:ok, team_answer} =
      %TeamAnswer{}
      |> TeamAnswer.changeset(%{
        team_id: team.id,
        question_id: question.id,
        selected_answer: selected_answer,
        time_ms: time_ms,
        is_correct: is_correct,
        points_earned: points_earned
      })
      |> Repo.insert()

    # Update team's total score
    if points_earned > 0 do
      update_team_score(team, points_earned)
    end

    # Return the result with all info needed for real-time display
    result = %{
      team_id: team.id,
      team_name: team.name,
      house: team.house,
      is_correct: is_correct,
      time_ms: time_ms,
      points_earned: points_earned,
      new_total: team.total_score + points_earned
    }

    {:ok, team_answer, result}
  end

  @doc """
  Submits a timeout (0 points) for a team that didn't answer.
  """
  def submit_timeout(%Team{} = team, %Question{} = question) do
    # Check if team already answered
    existing =
      TeamAnswer
      |> where([ta], ta.team_id == ^team.id and ta.question_id == ^question.id)
      |> Repo.one()

    if existing do
      {:ok, :already_answered}
    else
      {:ok, team_answer} =
        %TeamAnswer{}
        |> TeamAnswer.changeset(%{
          team_id: team.id,
          question_id: question.id,
          selected_answer: nil,
          time_ms: nil,
          is_correct: false,
          points_earned: 0
        })
        |> Repo.insert()

      result = %{
        team_id: team.id,
        team_name: team.name,
        house: team.house,
        is_correct: false,
        time_ms: nil,
        points_earned: 0,
        rank: nil,
        new_total: team.total_score,
        timed_out: true
      }

      {:ok, team_answer, result}
    end
  end

  @doc """
  Submits a wager for the wager round.
  """
  def submit_wager(%Team{} = team, %Question{} = question, wager_amount, selected_answer) do
    is_correct = question.correct_answer == selected_answer
    points_earned = if is_correct, do: wager_amount, else: -wager_amount

    {:ok, team_answer} =
      %TeamAnswer{}
      |> TeamAnswer.changeset(%{
        team_id: team.id,
        question_id: question.id,
        selected_answer: selected_answer,
        wager_amount: wager_amount,
        is_correct: is_correct,
        points_earned: points_earned
      })
      |> Repo.insert()

    # Update team's total score
    update_team_score(team, points_earned)

    {:ok, team_answer}
  end

  @doc """
  Gets round summary with points earned per team in that round.
  """
  def get_round_summary(%Round{} = round, %GameSession{} = game_session) do
    question_ids =
      Question
      |> where([q], q.round_id == ^round.id)
      |> select([q], q.id)
      |> Repo.all()

    Team
    |> where([t], t.game_session_id == ^game_session.id)
    |> Repo.all()
    |> Enum.map(fn team ->
      round_points =
        TeamAnswer
        |> where([ta], ta.team_id == ^team.id and ta.question_id in ^question_ids)
        |> Repo.aggregate(:sum, :points_earned) || 0

      %{
        team: team,
        round_points: round_points,
        total_score: team.total_score
      }
    end)
    |> Enum.sort_by(& &1.total_score, :desc)
  end

  @doc """
  Checks if all teams have answered the current question.
  """
  def all_teams_answered?(%GameSession{} = game_session, %Question{} = question) do
    team_count =
      Team
      |> where([t], t.game_session_id == ^game_session.id)
      |> Repo.aggregate(:count)

    answer_count =
      TeamAnswer
      |> join(:inner, [ta], t in Team, on: ta.team_id == t.id)
      |> where([ta, t], t.game_session_id == ^game_session.id)
      |> where([ta], ta.question_id == ^question.id)
      |> Repo.aggregate(:count)

    answer_count >= team_count
  end

  @doc """
  Gets answers for the current question, grouped by team.
  """
  def get_question_answers(%Question{} = question, %GameSession{} = game_session) do
    TeamAnswer
    |> join(:inner, [ta], t in Team, on: ta.team_id == t.id)
    |> where([ta, t], t.game_session_id == ^game_session.id)
    |> where([ta], ta.question_id == ^question.id)
    |> preload(:team)
    |> order_by([ta], asc: ta.time_ms)
    |> Repo.all()
  end

  @doc """
  Gets answer count for a question.
  """
  def get_answer_count(%Question{} = question, %GameSession{} = game_session) do
    TeamAnswer
    |> join(:inner, [ta], t in Team, on: ta.team_id == t.id)
    |> where([ta, t], t.game_session_id == ^game_session.id)
    |> where([ta], ta.question_id == ^question.id)
    |> Repo.aggregate(:count)
  end

  # ============================================
  # Private Functions
  # ============================================

  defp update_team_score(%Team{} = team, points_to_add) do
    team
    |> Team.changeset(%{total_score: team.total_score + points_to_add})
    |> Repo.update!()
  end
end
