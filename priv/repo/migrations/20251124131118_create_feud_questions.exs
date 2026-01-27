defmodule ScienceQuiz.Repo.Migrations.CreateFeudQuestions do
  use Ecto.Migration

  def change do
    create table(:feud_questions) do
      add :text, :text, null: false
      add :position, :integer, null: false
      add :feud_id, references(:feuds, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:feud_questions, [:feud_id])
    create unique_index(:feud_questions, [:feud_id, :position])
  end
end
