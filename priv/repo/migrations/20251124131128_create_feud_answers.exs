defmodule ScienceQuiz.Repo.Migrations.CreateFeudAnswers do
  use Ecto.Migration

  def change do
    create table(:feud_answers) do
      add :text, :string, null: false
      add :points, :integer, null: false
      add :position, :integer, null: false
      add :feud_question_id, references(:feud_questions, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:feud_answers, [:feud_question_id])
    create unique_index(:feud_answers, [:feud_question_id, :position])
  end
end
