defmodule ScienceQuiz.Repo.Migrations.AddLifelinesToQuizSessions do
  use Ecto.Migration

  def change do
    alter table(:quiz_sessions) do
      add :lifeline_1_used, :boolean, default: false
      add :lifeline_2_used, :boolean, default: false
    end
  end
end
