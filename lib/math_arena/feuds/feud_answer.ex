defmodule ScienceQuiz.Feuds.FeudAnswer do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :text,
             :points,
             :position
           ]}

  schema "feud_answers" do
    field :text, :string
    field :points, :integer
    field :position, :integer

    belongs_to :feud_question, ScienceQuiz.Feuds.FeudQuestion

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(feud_answer, attrs) do
    feud_answer
    |> cast(attrs, [:text, :points, :position, :feud_question_id])
    |> validate_required([:text, :points, :position, :feud_question_id])
    |> validate_length(:text, min: 1, max: 255)
    |> validate_number(:points, greater_than_or_equal_to: 0)
    |> validate_number(:position, greater_than: 0)
    |> foreign_key_constraint(:feud_question_id)
    |> unique_constraint([:feud_question_id, :position])
  end
end
