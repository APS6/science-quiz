defmodule ScienceQuiz.Quizzes do
  @moduledoc """
  The Quizzes context - manages quizzes, rounds, and questions.
  """

  import Ecto.Query, warn: false
  alias ScienceQuiz.Repo
  alias ScienceQuiz.Quizzes.{Quiz, Round, Question}
  alias ScienceQuiz.Accounts.Scope

  # ============================================
  # Quiz Functions
  # ============================================

  @doc """
  Returns the list of quizzes for a user.
  """
  def list_quizzes(%Scope{} = scope) do
    Quiz
    |> where([q], q.user_id == ^scope.user.id)
    |> preload(rounds: :questions)
    |> Repo.all()
  end

  @doc """
  Gets a single quiz with rounds and questions preloaded.
  """
  def get_quiz!(%Scope{} = scope, id) do
    Quiz
    |> where([q], q.id == ^id and q.user_id == ^scope.user.id)
    |> preload(rounds: :questions)
    |> Repo.one!()
  end

  @doc """
  Gets a quiz by ID without scope (for game sessions).
  """
  def get_quiz_by_id!(id) do
    Quiz
    |> preload(rounds: :questions)
    |> Repo.get!(id)
  end

  @doc """
  Creates a quiz.
  """
  def create_quiz(%Scope{} = scope, attrs) do
    %Quiz{}
    |> Quiz.changeset(attrs, scope)
    |> Repo.insert()
  end

  @doc """
  Updates a quiz.
  """
  def update_quiz(%Scope{} = scope, %Quiz{} = quiz, attrs) do
    true = quiz.user_id == scope.user.id

    quiz
    |> Quiz.changeset(attrs, scope)
    |> Repo.update()
  end

  @doc """
  Deletes a quiz.
  """
  def delete_quiz(%Scope{} = scope, %Quiz{} = quiz) do
    true = quiz.user_id == scope.user.id
    Repo.delete(quiz)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking quiz changes.
  """
  def change_quiz(%Scope{} = scope, %Quiz{} = quiz, attrs \\ %{}) do
    true = quiz.user_id == scope.user.id
    Quiz.changeset(quiz, attrs, scope)
  end

  # ============================================
  # Round Functions
  # ============================================

  @doc """
  Lists all rounds for a quiz.
  """
  def list_rounds_for_quiz(quiz_id) do
    Round
    |> where([r], r.quiz_id == ^quiz_id)
    |> order_by([r], asc: r.position)
    |> preload(:questions)
    |> Repo.all()
  end

  @doc """
  Gets a single round.
  """
  def get_round!(id) do
    Round
    |> preload(:questions)
    |> Repo.get!(id)
  end

  @doc """
  Creates a round.
  """
  def create_round(attrs) do
    %Round{}
    |> Round.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a round.
  """
  def update_round(%Round{} = round, attrs) do
    round
    |> Round.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a round.
  """
  def delete_round(%Round{} = round) do
    Repo.delete(round)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking round changes.
  """
  def change_round(%Round{} = round, attrs \\ %{}) do
    Round.changeset(round, attrs)
  end

  # ============================================
  # Question Functions
  # ============================================

  @doc """
  Lists all questions for a round.
  """
  def list_questions_for_round(round_id) do
    Question
    |> where([q], q.round_id == ^round_id)
    |> order_by([q], asc: q.position)
    |> Repo.all()
  end

  @doc """
  Gets a single question.
  """
  def get_question!(id) do
    Repo.get!(Question, id)
  end

  @doc """
  Gets a question by round and position.
  """
  def get_question_by_position(round_id, position) do
    Question
    |> where([q], q.round_id == ^round_id and q.position == ^position)
    |> Repo.one()
  end

  @doc """
  Creates a question.
  """
  def create_question(attrs) do
    %Question{}
    |> Question.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a question.
  """
  def update_question(%Question{} = question, attrs) do
    question
    |> Question.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a question.
  """
  def delete_question(%Question{} = question) do
    Repo.delete(question)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking question changes.
  """
  def change_question(%Question{} = question, attrs \\ %{}) do
    Question.changeset(question, attrs)
  end

  # ============================================
  # Quiz Statistics
  # ============================================

  @doc """
  Gets the total number of questions across all rounds in a quiz.
  """
  def get_total_questions(%Quiz{} = quiz) do
    quiz = Repo.preload(quiz, rounds: :questions)

    quiz.rounds
    |> Enum.map(fn round -> length(round.questions) end)
    |> Enum.sum()
  end

  # ============================================
  # KBC Solo Quiz Functions
  # ============================================

  alias ScienceQuiz.Quizzes.{QuizSession, SoloQuestion}

  @doc """
  Gets a quiz session by ID with quiz and solo_questions preloaded.
  """
  def get_quiz_session!(id) do
    QuizSession
    |> Repo.get!(id)
    |> Repo.preload(quiz: :solo_questions)
  end

  @doc """
  Gets a quiz with solo_questions preloaded (for KBC mode).
  """
  def get_quiz_with_questions!(%Scope{} = scope, quiz_id) do
    Quiz
    |> where([q], q.id == ^quiz_id and q.user_id == ^scope.user.id)
    |> preload(:solo_questions)
    |> Repo.one!()
  end

  @doc """
  Creates a quiz session for KBC mode.
  """
  def create_quiz_session(quiz_id) do
    %QuizSession{}
    |> QuizSession.changeset(%{quiz_id: quiz_id, status: "waiting"})
    |> Repo.insert()
  end

  @doc """
  Starts a quiz session.
  """
  def start_quiz_session(%QuizSession{} = session) do
    session
    |> QuizSession.start_changeset()
    |> Repo.update()
  end

  @doc """
  Advances to next question with new score.
  """
  def advance_to_next_question(%QuizSession{} = session, new_score) do
    session
    |> QuizSession.changeset(%{
      score: new_score,
      current_position: session.current_position + 1
    })
    |> Repo.update()
  end

  @doc """
  Finishes a quiz session with final score.
  """
  def finish_quiz_session(%QuizSession{} = session, final_score) do
    session
    |> QuizSession.finish_changeset(final_score)
    |> Repo.update()
  end

  @doc """
  Updates a quiz session (for lifelines, etc).
  """
  def update_quiz_session(%QuizSession{} = session, attrs) do
    session
    |> QuizSession.changeset(attrs)
    |> Repo.update()
  end

  # ============================================
  # SoloQuestion Functions
  # ============================================

  @doc """
  Lists all solo questions for a quiz.
  """
  def list_solo_questions_for_quiz(quiz_id) do
    SoloQuestion
    |> where([q], q.quiz_id == ^quiz_id)
    |> order_by([q], asc: q.position)
    |> Repo.all()
  end

  @doc """
  Gets a solo question by ID.
  """
  def get_solo_question!(id) do
    Repo.get!(SoloQuestion, id)
  end

  @doc """
  Creates a solo question.
  """
  def create_solo_question(attrs) do
    %SoloQuestion{}
    |> SoloQuestion.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a solo question.
  """
  def update_solo_question(%SoloQuestion{} = question, attrs) do
    question
    |> SoloQuestion.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a solo question.
  """
  def delete_solo_question(%SoloQuestion{} = question) do
    Repo.delete(question)
  end
end
