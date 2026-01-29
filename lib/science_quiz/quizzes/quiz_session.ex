defmodule ScienceQuiz.Quizzes.QuizSession do
  @moduledoc """
  QuizSession schema for KBC-style solo quiz mode.
  Controls a single participant's progress through a quiz with lifelines.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :current_position,
             :status,
             :score,
             :started_at,
             :ended_at,
             :lifeline_1_used,
             :lifeline_2_used
           ]}

  schema "quiz_sessions" do
    field :current_position, :integer, default: 1
    field :status, :string, default: "waiting"
    field :score, :integer, default: 0
    field :started_at, :utc_datetime
    field :ended_at, :utc_datetime
    field :lifeline_1_used, :boolean, default: false
    field :lifeline_2_used, :boolean, default: false

    belongs_to :quiz, ScienceQuiz.Quizzes.Quiz

    timestamps(type: :utc_datetime)
  end

  @valid_statuses ["waiting", "in_progress", "finished"]

  @doc false
  def changeset(quiz_session, attrs) do
    quiz_session
    |> cast(attrs, [
      :current_position,
      :status,
      :score,
      :started_at,
      :ended_at,
      :quiz_id,
      :lifeline_1_used,
      :lifeline_2_used
    ])
    |> validate_required([:status, :quiz_id])
    |> validate_inclusion(:status, @valid_statuses)
    |> validate_number(:current_position, greater_than: 0)
    |> validate_number(:score, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:quiz_id)
  end

  @doc """
  Creates a changeset for starting a quiz session.
  """
  def start_changeset(quiz_session) do
    quiz_session
    |> changeset(%{})
    |> put_change(:status, "in_progress")
    |> put_change(:started_at, DateTime.utc_now(:second))
    |> put_change(:current_position, 1)
    |> put_change(:score, 0)
  end

  @doc """
  Creates a changeset for finishing a quiz session.
  """
  def finish_changeset(quiz_session, score) do
    quiz_session
    |> changeset(%{score: score})
    |> put_change(:status, "finished")
    |> put_change(:ended_at, DateTime.utc_now(:second))
  end
end
