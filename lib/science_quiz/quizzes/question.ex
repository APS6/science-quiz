defmodule ScienceQuiz.Quizzes.Question do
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
             :image_url
           ]}

  schema "questions" do
    field :content, :string
    field :options, {:array, :string}
    field :correct_answer, :integer
    field :position, :integer
    field :points, :integer, default: 10
    field :image_url, :string

    belongs_to :round, ScienceQuiz.Quizzes.Round
    has_many :team_answers, ScienceQuiz.Games.TeamAnswer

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
      :image_url,
      :round_id
    ])
    |> validate_required([:content, :options, :correct_answer, :position, :round_id])
    |> validate_length(:options, min: 2, max: 6, message: "must have between 2 and 6 options")
    |> validate_number(:correct_answer, greater_than_or_equal_to: 0)
    |> validate_number(:position, greater_than: 0)
    |> validate_number(:points, greater_than: 0)
    |> validate_correct_answer_in_range()
    |> unique_constraint([:round_id, :position])
    |> foreign_key_constraint(:round_id)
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
