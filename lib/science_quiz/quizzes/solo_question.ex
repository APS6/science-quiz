defmodule ScienceQuiz.Quizzes.SoloQuestion do
  @moduledoc """
  SoloQuestion schema for KBC-style solo quizzes.
  Questions belong directly to a Quiz (not to Rounds).
  Each question has its own time limit.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :content,
             :options,
             :correct_answer,
             :position,
             :points,
             :time,
             :image_url
           ]}

  schema "solo_questions" do
    field :content, :string
    field :options, {:array, :string}
    field :correct_answer, :integer
    field :position, :integer
    field :points, :integer, default: 10
    field :time, :integer, default: 30
    field :image_url, :string

    belongs_to :quiz, ScienceQuiz.Quizzes.Quiz

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(question, attrs) do
    question
    |> cast(attrs, [
      :content,
      :options,
      :correct_answer,
      :position,
      :points,
      :time,
      :image_url,
      :quiz_id
    ])
    |> validate_required([:content, :options, :correct_answer, :position, :quiz_id])
    |> validate_length(:options, min: 2, max: 10, message: "must have between 2 and 10 options")
    |> validate_number(:correct_answer, greater_than_or_equal_to: 0)
    |> validate_number(:position, greater_than: 0)
    |> validate_number(:points, greater_than: 0)
    |> validate_number(:time, greater_than: 0)
    |> validate_correct_answer_in_range()
    |> foreign_key_constraint(:quiz_id)
  end

  defp validate_correct_answer_in_range(changeset) do
    options = get_field(changeset, :options) || []
    correct_answer = get_field(changeset, :correct_answer)

    if correct_answer && correct_answer >= length(options) do
      add_error(
        changeset,
        :correct_answer,
        "must be a valid option index (0 to #{length(options) - 1})"
      )
    else
      changeset
    end
  end
end
