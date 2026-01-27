defmodule ScienceQuiz.Feuds.FeudSession do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :status,
             :current_position,
             :team1_score,
             :team2_score,
             :board_score,
             :revealed_answers,
             :started_at,
             :finished_at,
             :feud_id
           ]}

  schema "feud_sessions" do
    field :status, :string, default: "waiting"
    field :current_position, :integer, default: 1
    field :team1_score, :integer, default: 0
    field :team2_score, :integer, default: 0
    field :board_score, :integer, default: 0
    field :revealed_answers, {:array, :integer}, default: []
    field :started_at, :utc_datetime
    field :finished_at, :utc_datetime

    belongs_to :feud, ScienceQuiz.Feuds.Feud

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(feud_session, attrs) do
    feud_session
    |> cast(attrs, [
      :status,
      :current_position,
      :team1_score,
      :team2_score,
      :board_score,
      :revealed_answers,
      :started_at,
      :finished_at,
      :feud_id
    ])
    |> validate_required([:feud_id])
    |> validate_inclusion(:status, ["waiting", "in_progress", "finished"])
    |> validate_number(:current_position, greater_than: 0)
    |> validate_number(:team1_score, greater_than_or_equal_to: 0)
    |> validate_number(:team2_score, greater_than_or_equal_to: 0)
    |> validate_number(:board_score, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:feud_id)
  end

  @doc false
  def start_changeset(feud_session, attrs) do
    feud_session
    |> cast(attrs, [:status, :started_at])
    |> put_change(:status, "in_progress")
    |> put_change(:started_at, DateTime.utc_now() |> DateTime.truncate(:second))
  end

  @doc false
  def finish_changeset(feud_session, attrs) do
    feud_session
    |> cast(attrs, [:status, :finished_at])
    |> put_change(:status, "finished")
    |> put_change(:finished_at, DateTime.utc_now() |> DateTime.truncate(:second))
  end
end
