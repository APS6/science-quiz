defmodule ScienceQuiz.Repo.Migrations.CreateQuizSessions do
  use Ecto.Migration

  def change do
    create table(:quiz_sessions) do
      add :current_position, :integer
      add :status, :string, default: "waiting", null: false
      add :score, :integer
      add :started_at, :utc_datetime
      add :ended_at, :utc_datetime
      add :quiz_id, references(:quizzes, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:quiz_sessions, [:quiz_id])

    create constraint(:quiz_sessions, :status_must_be_valid,
             check: "status IN ('waiting', 'in_progress', 'finished')"
           )
  end
end
