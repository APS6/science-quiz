defmodule ScienceQuiz.Repo.Migrations.CreateFeudSessions do
  use Ecto.Migration

  def change do
    create table(:feud_sessions) do
      add :status, :string, null: false, default: "waiting"
      add :current_position, :integer, default: 1
      add :team1_score, :integer, default: 0
      add :team2_score, :integer, default: 0
      add :board_score, :integer, default: 0
      add :revealed_answers, {:array, :integer}, default: []
      add :started_at, :utc_datetime
      add :finished_at, :utc_datetime
      add :feud_id, references(:feuds, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:feud_sessions, [:feud_id])
  end
end
