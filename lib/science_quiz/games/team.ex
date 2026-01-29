defmodule ScienceQuiz.Games.Team do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :name,
             :house,
             :total_score
           ]}

  # House definitions with colors
  @houses %{
    "ganges" => %{name: "Ganges", color: "red", color_class: "bg-red-500", tint: "bg-red-50"},
    "satluj" => %{
      name: "Satluj",
      color: "green",
      color_class: "bg-green-500",
      tint: "bg-green-50"
    },
    "chenab" => %{
      name: "Chenab",
      color: "yellow",
      color_class: "bg-yellow-500",
      tint: "bg-yellow-50"
    },
    "yamuna" => %{name: "Yamuna", color: "blue", color_class: "bg-blue-500", tint: "bg-blue-50"}
  }

  @house_keys ~w(ganges satluj chenab yamuna)

  schema "teams" do
    field :name, :string
    field :house, :string
    field :total_score, :integer, default: 0

    belongs_to :game_session, ScienceQuiz.Games.GameSession
    has_many :team_answers, ScienceQuiz.Games.TeamAnswer

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(team, attrs) do
    team
    |> cast(attrs, [:name, :house, :total_score, :game_session_id])
    |> validate_required([:name, :house, :game_session_id])
    |> validate_inclusion(:house, @house_keys)
    |> validate_number(:total_score, greater_than_or_equal_to: 0)
    |> unique_constraint([:game_session_id, :house])
    |> foreign_key_constraint(:game_session_id)
  end

  @doc "Returns list of all house keys"
  def house_keys, do: @house_keys

  @doc "Returns house info map for a house key"
  def house_info(house_key) when is_binary(house_key) do
    Map.get(@houses, house_key)
  end

  @doc "Returns the display name for a team's house"
  def house_name(%__MODULE__{house: house}) do
    case house_info(house) do
      nil -> house
      info -> info.name
    end
  end

  @doc "Returns the color for a team's house"
  def house_color(%__MODULE__{house: house}) do
    case house_info(house) do
      nil -> "gray"
      info -> info.color
    end
  end

  @doc "Returns the Tailwind color class for a team's house"
  def house_color_class(%__MODULE__{house: house}) do
    case house_info(house) do
      nil -> "bg-gray-500"
      info -> info.color_class
    end
  end

  @doc "Returns the light tint class for a team's house"
  def house_tint_class(%__MODULE__{house: house}) do
    case house_info(house) do
      nil -> "bg-gray-50"
      info -> info.tint
    end
  end
end
