defmodule ScienceQuiz.Games.TeamAnswer do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :selected_answer,
             :time_ms,
             :points_earned,
             :wager_amount,
             :is_correct,
             :team_id
           ]}

  schema "team_answers" do
    field :selected_answer, :integer
    field :time_ms, :integer
    field :points_earned, :integer, default: 0
    field :wager_amount, :integer
    field :is_correct, :boolean

    belongs_to :team, ScienceQuiz.Games.Team
    belongs_to :question, ScienceQuiz.Quizzes.Question

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(team_answer, attrs) do
    team_answer
    |> cast(attrs, [
      :selected_answer,
      :time_ms,
      :points_earned,
      :wager_amount,
      :is_correct,
      :team_id,
      :question_id
    ])
    |> validate_required([:team_id, :question_id])
    |> validate_number(:selected_answer, greater_than_or_equal_to: 0)
    |> validate_number(:time_ms, greater_than: 0)
    |> validate_number(:wager_amount, greater_than_or_equal_to: 0, less_than_or_equal_to: 100)
    |> unique_constraint([:team_id, :question_id])
    |> foreign_key_constraint(:team_id)
    |> foreign_key_constraint(:question_id)
  end
end
