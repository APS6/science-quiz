defmodule ScienceQuiz.Repo.Migrations.AddKbcSoloQuizSupport do
  use Ecto.Migration

  def change do
    # Add lifelines to quiz_sessions
    alter table(:quiz_sessions) do
      add :lifeline_1_used, :boolean, default: false, null: false
      add :lifeline_2_used, :boolean, default: false, null: false
    end

    # Create solo_questions table (questions directly on quiz, not rounds)
    create table(:solo_questions) do
      add :content, :string, null: false
      add :options, {:array, :string}, null: false
      add :correct_answer, :integer, null: false
      add :position, :integer, null: false
      add :points, :integer, null: false, default: 10
      add :time, :integer, null: false, default: 30
      add :image_url, :string
      add :quiz_id, references(:quizzes, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:solo_questions, [:quiz_id])
    create unique_index(:solo_questions, [:quiz_id, :position])
  end
end
