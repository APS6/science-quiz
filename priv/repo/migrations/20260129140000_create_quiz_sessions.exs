defmodule ScienceQuiz.Repo.Migrations.CreateQuizSessions do
  use Ecto.Migration

  def change do
    create table(:quiz_sessions) do
      add :status, :string, null: false, default: "waiting"
      add :score, :integer, null: false, default: 0
      add :current_position, :integer, null: false, default: 1
      add :started_at, :utc_datetime
      add :ended_at, :utc_datetime
      add :quiz_id, references(:quizzes, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:quiz_sessions, [:quiz_id])
    create index(:quiz_sessions, [:status])
  end
end
