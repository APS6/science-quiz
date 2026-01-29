defmodule ScienceQuiz.Games.GameSession do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :status,
             :current_question_position,
             :revealed_options_count,
             :timer_ends_at,
             :started_at,
             :ended_at
           ]}

  schema "game_sessions" do
    field :status, :string, default: "waiting"
    field :current_question_position, :integer
    field :revealed_options_count, :integer, default: 0
    field :timer_ends_at, :utc_datetime
    field :started_at, :utc_datetime
    field :ended_at, :utc_datetime

    belongs_to :quiz, ScienceQuiz.Quizzes.Quiz
    belongs_to :current_round, ScienceQuiz.Quizzes.Round
    has_many :teams, ScienceQuiz.Games.Team, preload_order: [asc: :house]

    timestamps(type: :utc_datetime)
  end

  @valid_statuses ~w(waiting in_round round_end finished)

  @doc false
  def changeset(game_session, attrs) do
    game_session
    |> cast(attrs, [
      :status,
      :current_question_position,
      :revealed_options_count,
      :timer_ends_at,
      :started_at,
      :ended_at,
      :quiz_id,
      :current_round_id
    ])
    |> validate_required([:status, :quiz_id])
    |> validate_inclusion(:status, @valid_statuses)
    |> validate_number(:current_question_position, greater_than: 0)
    |> validate_number(:revealed_options_count, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:quiz_id)
    |> foreign_key_constraint(:current_round_id)
  end

  @doc """
  Changeset for starting a game session.
  """
  def start_changeset(game_session, round_id) do
    game_session
    |> changeset(%{
      status: "in_round",
      current_round_id: round_id,
      current_question_position: 1,
      revealed_options_count: 0,
      started_at: DateTime.utc_now(:second)
    })
  end
end
