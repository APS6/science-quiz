defmodule ScienceQuiz.Quizzes.Round do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :name,
             :position,
             :type,
             :time_per_question
           ]}

  schema "rounds" do
    field :name, :string
    field :position, :integer
    field :type, :string, default: "standard"
    field :time_per_question, :integer, default: 30

    belongs_to :quiz, ScienceQuiz.Quizzes.Quiz
    has_many :questions, ScienceQuiz.Quizzes.Question, preload_order: [asc: :position]

    timestamps(type: :utc_datetime)
  end

  @valid_types ~w(standard picture wager)

  @doc false
  def changeset(round, attrs) do
    round
    |> cast(attrs, [:name, :position, :type, :time_per_question, :quiz_id])
    |> validate_required([:name, :position, :quiz_id])
    |> validate_inclusion(:type, @valid_types)
    |> validate_number(:position, greater_than: 0)
    |> validate_number(:time_per_question, greater_than: 0)
    |> foreign_key_constraint(:quiz_id)
    |> unique_constraint([:quiz_id, :position])
  end
end
