defmodule ScienceQuiz.Repo.Migrations.CreateQuestions do
  use Ecto.Migration

  def change do
    create table(:questions) do
      add :content, :text
      add :options, {:array, :string}
      add :correct_answer, :integer
      add :position, :integer
      add :points, :integer
      add :time, :integer
      add :image_url, :string
      add :quiz_id, references(:quizzes, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:questions, [:quiz_id])
    create index(:questions, [:quiz_id, :position])
  end
end
