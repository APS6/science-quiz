defmodule ScienceQuiz.Repo.Migrations.CreateScienceQuizSchema do
  use Ecto.Migration

  def change do
    # Drop old tables if they exist (fresh start)
    drop_if_exists table(:quiz_sessions)
    drop_if_exists table(:questions)
    drop_if_exists table(:quizzes)
    drop_if_exists table(:feud_sessions)
    drop_if_exists table(:feud_answers)
    drop_if_exists table(:feud_questions)
    drop_if_exists table(:feuds)

    # Create quizzes table (simplified)
    create table(:quizzes) do
      add :title, :string, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:quizzes, [:user_id])

    # Create rounds table
    create table(:rounds) do
      add :name, :string, null: false
      add :position, :integer, null: false
      # standard, picture, wager
      add :type, :string, null: false, default: "standard"
      # seconds
      add :time_per_question, :integer, null: false, default: 30
      add :quiz_id, references(:quizzes, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:rounds, [:quiz_id])
    create unique_index(:rounds, [:quiz_id, :position])

    # Create questions table
    create table(:questions) do
      add :content, :string, null: false
      add :options, {:array, :string}, null: false
      add :correct_answer, :integer, null: false
      add :position, :integer, null: false
      add :points, :integer, null: false, default: 10
      add :image_url, :string
      add :round_id, references(:rounds, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:questions, [:round_id])
    create unique_index(:questions, [:round_id, :position])

    # Create game_sessions table
    create table(:game_sessions) do
      # waiting, in_round, round_end, finished
      add :status, :string, null: false, default: "waiting"
      add :current_question_position, :integer
      # for progressive reveal
      add :revealed_options_count, :integer, default: 0
      # when current question timer expires
      add :timer_ends_at, :utc_datetime
      add :started_at, :utc_datetime
      add :ended_at, :utc_datetime
      add :quiz_id, references(:quizzes, on_delete: :delete_all), null: false
      add :current_round_id, references(:rounds, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create index(:game_sessions, [:quiz_id])
    create index(:game_sessions, [:current_round_id])

    # Create teams table
    create table(:teams) do
      add :name, :string, null: false
      add :join_code, :string, null: false
      # 0-3 for styling
      add :color_index, :integer, null: false
      add :total_score, :integer, null: false, default: 0
      add :game_session_id, references(:game_sessions, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:teams, [:game_session_id])
    create unique_index(:teams, [:join_code])

    # Create team_answers table
    create table(:team_answers) do
      add :selected_answer, :integer
      # response time in milliseconds
      add :time_ms, :integer
      add :points_earned, :integer, default: 0
      # for wager round
      add :wager_amount, :integer
      add :is_correct, :boolean
      add :team_id, references(:teams, on_delete: :delete_all), null: false
      add :question_id, references(:questions, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:team_answers, [:team_id])
    create index(:team_answers, [:question_id])
    create unique_index(:team_answers, [:team_id, :question_id])
  end
end
