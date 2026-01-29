defmodule ScienceQuiz.Quizzes.Quiz do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :title
           ]}

  schema "quizzes" do
    field :title, :string

    belongs_to :user, ScienceQuiz.Accounts.User
    has_many :rounds, ScienceQuiz.Quizzes.Round, preload_order: [asc: :position]
    has_many :solo_questions, ScienceQuiz.Quizzes.SoloQuestion, preload_order: [asc: :position]
    has_many :game_sessions, ScienceQuiz.Games.GameSession
    has_many :quiz_sessions, ScienceQuiz.Quizzes.QuizSession

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(quiz, attrs, user_scope) do
    quiz
    |> cast(attrs, [:title])
    |> validate_required([:title])
    |> validate_length(:title, min: 3, max: 255)
    |> put_change(:user_id, user_scope.user.id)
    |> foreign_key_constraint(:user_id)
  end
end
