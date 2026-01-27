defmodule ScienceQuiz.Feuds.FeudQuestion do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :text,
             :position,
             :answers
           ]}

  schema "feud_questions" do
    field :text, :string
    field :position, :integer

    belongs_to :feud, ScienceQuiz.Feuds.Feud
    has_many :answers, ScienceQuiz.Feuds.FeudAnswer, preload_order: [desc: :points]

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(feud_question, attrs) do
    feud_question
    |> cast(attrs, [:text, :position, :feud_id])
    |> validate_required([:text, :position, :feud_id])
    |> validate_length(:text, min: 1, max: 500)
    |> validate_number(:position, greater_than: 0)
    |> foreign_key_constraint(:feud_id)
    |> unique_constraint([:feud_id, :position])
  end
end
