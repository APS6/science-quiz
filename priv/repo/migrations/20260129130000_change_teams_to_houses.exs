defmodule ScienceQuiz.Repo.Migrations.ChangeTeamsToHouses do
  use Ecto.Migration

  def up do
    # First add house column as nullable
    alter table(:teams) do
      add :house, :string
    end

    # Update existing teams with house values based on color_index
    execute """
    UPDATE teams SET house = CASE color_index
      WHEN 0 THEN 'ganges'
      WHEN 1 THEN 'satluj'
      WHEN 2 THEN 'chenab'
      WHEN 3 THEN 'yamuna'
      ELSE 'ganges'
    END
    """

    # Now make it not null
    alter table(:teams) do
      modify :house, :string, null: false
    end

    # Remove old columns
    alter table(:teams) do
      remove :join_code
      remove :color_index
    end

    # Create unique index
    create unique_index(:teams, [:game_session_id, :house])
  end

  def down do
    drop unique_index(:teams, [:game_session_id, :house])

    alter table(:teams) do
      remove :house
      add :join_code, :string, null: false
      add :color_index, :integer, null: false
    end

    create unique_index(:teams, [:join_code])
  end
end
