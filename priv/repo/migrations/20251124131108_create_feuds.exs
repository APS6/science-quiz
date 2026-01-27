defmodule ScienceQuiz.Repo.Migrations.CreateFeuds do
  use Ecto.Migration

  def change do
    create table(:feuds) do
      add :title, :string, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:feuds, [:user_id])
  end
end
