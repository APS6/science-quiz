defmodule ScienceQuiz.Quizzes do
  @moduledoc """
  The Quizzes context.
  """

  import Ecto.Query, warn: false
  alias ScienceQuiz.Repo

  alias ScienceQuiz.Quizzes.Quiz
  alias ScienceQuiz.Accounts.Scope

  @doc """
  Returns the list of quizzes.

  ## Examples

      iex> list_quizzes(scope)
      [%Quiz{}, ...]

  """
  def list_quizzes(%Scope{} = scope) do
    Repo.all_by(Quiz, user_id: scope.user.id)
  end

  @doc """
  Gets a single quiz.

  Raises `Ecto.NoResultsError` if the Quiz does not exist.

  ## Examples

      iex> get_quiz!(scope, 123)
      %Quiz{}

      iex> get_quiz!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_quiz!(%Scope{} = scope, id) do
    Repo.get_by!(Quiz, id: id, user_id: scope.user.id)
  end

  @doc """
  Creates a quiz.

  ## Examples

      iex> create_quiz(scope, %{field: value})
      {:ok, %Quiz{}}

      iex> create_quiz(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_quiz(%Scope{} = scope, attrs) do
    with {:ok, quiz = %Quiz{}} <-
           %Quiz{}
           |> Quiz.changeset(attrs, scope)
           |> Repo.insert() do
      {:ok, quiz}
    end
  end

  @doc """
  Updates a quiz.

  ## Examples

      iex> update_quiz(scope, quiz, %{field: new_value})
      {:ok, %Quiz{}}

      iex> update_quiz(scope, quiz, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_quiz(%Scope{} = scope, %Quiz{} = quiz, attrs) do
    true = quiz.user_id == scope.user.id

    with {:ok, quiz = %Quiz{}} <-
           quiz
           |> Quiz.changeset(attrs, scope)
           |> Repo.update() do
      {:ok, quiz}
    end
  end

  @doc """
  Deletes a quiz.

  ## Examples

      iex> delete_quiz(scope, quiz)
      {:ok, %Quiz{}}

      iex> delete_quiz(scope, quiz)
      {:error, %Ecto.Changeset{}}

  """
  def delete_quiz(%Scope{} = scope, %Quiz{} = quiz) do
    true = quiz.user_id == scope.user.id

    with {:ok, quiz = %Quiz{}} <-
           Repo.delete(quiz) do
      {:ok, quiz}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking quiz changes.

  ## Examples

      iex> change_quiz(scope, quiz)
      %Ecto.Changeset{data: %Quiz{}}

  """
  def change_quiz(%Scope{} = scope, %Quiz{} = quiz, attrs \\ %{}) do
    true = quiz.user_id == scope.user.id

    Quiz.changeset(quiz, attrs, scope)
  end

  alias ScienceQuiz.Quizzes.Question
  alias ScienceQuiz.Accounts.Scope

  @doc """
  Returns the list of questions for a quiz.

  ## Examples

      iex> list_questions_for_quiz(quiz_id)
      [%Question{}, ...]

  """
  def list_questions_for_quiz(quiz_id) do
    Question
    |> where([q], q.quiz_id == ^quiz_id)
    |> order_by([q], asc: q.position)
    |> Repo.all()
  end

  @doc """
  Gets a single question.

  Raises `Ecto.NoResultsError` if the Question does not exist.

  ## Examples

  iex> get_question!(123)
  %Question{}

  iex> get_question!(456)
  ** (Ecto.NoResultsError)

  """
  def get_question!(id) do
    Repo.get!(Question, id)
  end

  @doc """
  Gets a single question by ID.

  Returns nil if the Question does not exist.

  ## Examples

      iex> get_question(123)
      %Question{}

      iex> get_question(456)
      nil

  """
  def get_question(id) do
    Repo.get(Question, id)
  end

  @doc """
  Creates a question.

  ## Examples

      iex> create_question(%{field: value})
      {:ok, %Question{}}

      iex> create_question(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_question(attrs) do
    %Question{}
    |> Question.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a question.

  ## Examples

      iex> update_question(question, %{field: new_value})
      {:ok, %Question{}}

      iex> update_question(question, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_question(%Question{} = question, attrs) do
    question
    |> Question.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a question.

  ## Examples

      iex> delete_question(question)
      {:ok, %Question{}}

      iex> delete_question(question)
      {:error, %Ecto.Changeset{}}

  """
  def delete_question(%Question{} = question) do
    Repo.delete(question)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking question changes.

  ## Examples

      iex> change_question(question)
      %Ecto.Changeset{data: %Question{}}

  """
  def change_question(%Question{} = question, attrs \\ %{}) do
    Question.changeset(question, attrs)
  end

  alias ScienceQuiz.Quizzes.QuizSession
  alias ScienceQuiz.Accounts.Scope

  @doc """
  Returns the list of quiz_sessions for a quiz.

  ## Examples

      iex> list_quiz_sessions_for_quiz(quiz_id)
      [%QuizSession{}, ...]

  """
  def list_quiz_sessions_for_quiz(quiz_id) do
    QuizSession
    |> where([qs], qs.quiz_id == ^quiz_id)
    |> order_by([qs], desc: qs.started_at)
    |> Repo.all()
  end

  @doc """
  Gets a single quiz_session.

  Raises `Ecto.NoResultsError` if the Quiz session does not exist.

  ## Examples

      iex> get_quiz_session!(123)
      %QuizSession{}

      iex> get_quiz_session!(456)
      ** (Ecto.NoResultsError)

  """
  def get_quiz_session!(id) do
    Repo.get!(QuizSession, id)
  end

  @doc """
  Gets a quiz_session with preloaded associations.
  """
  def get_quiz_session_with_quiz!(id) do
    QuizSession
    |> preload(quiz: [:questions])
    |> Repo.get!(id)
  end

  @doc """
  Creates a quiz_session.

  ## Examples

      iex> create_quiz_session(%{field: value})
      {:ok, %QuizSession{}}

      iex> create_quiz_session(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_quiz_session(attrs) do
    %QuizSession{}
    |> QuizSession.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Starts a quiz session for a quiz.
  """
  def start_quiz_session(%QuizSession{} = quiz_session) do
    quiz_session
    |> QuizSession.start_changeset(%{})
    |> Repo.update()
  end

  @doc """
  Updates a quiz_session.

  ## Examples

      iex> update_quiz_session(quiz_session, %{field: new_value})
      {:ok, %QuizSession{}}

      iex> update_quiz_session(quiz_session, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_quiz_session(%QuizSession{} = quiz_session, attrs) do
    quiz_session
    |> QuizSession.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Advances quiz session to next question.
  """
  def advance_to_next_question(%QuizSession{} = quiz_session, score) do
    quiz_session
    |> QuizSession.changeset(%{
      current_position: (quiz_session.current_position || 0) + 1,
      score: score
    })
    |> Repo.update()
  end

  @doc """
  Finishes a quiz session.
  """
  def finish_quiz_session(%QuizSession{} = quiz_session, score) do
    quiz_session
    |> QuizSession.finish_changeset(%{score: score})
    |> Repo.update()
  end

  @doc """
  Deletes a quiz_session.

  ## Examples

      iex> delete_quiz_session(quiz_session)
      {:ok, %QuizSession{}}

      iex> delete_quiz_session(quiz_session)
      {:error, %Ecto.Changeset{}}

  """
  def delete_quiz_session(%QuizSession{} = quiz_session) do
    Repo.delete(quiz_session)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking quiz_session changes.

  ## Examples

      iex> change_quiz_session(quiz_session)
      %Ecto.Changeset{data: %QuizSession{}}

  """
  def change_quiz_session(%QuizSession{} = quiz_session, attrs \\ %{}) do
    QuizSession.changeset(quiz_session, attrs)
  end

  @doc """
  Gets a quiz with all its questions preloaded and ordered by position.
  """
  def get_quiz_with_questions!(%Scope{} = scope, id) do
    questions_query = from(q in Question, order_by: [asc: q.position])

    Quiz
    |> where([q], q.id == ^id and q.user_id == ^scope.user.id)
    |> preload(questions: ^questions_query)
    |> Repo.one!()
  end

  @doc """
  Gets the current question for a quiz session based on position.
  """
  def get_current_question(%QuizSession{} = session) do
    if session.current_position do
      Question
      |> where([q], q.quiz_id == ^session.quiz_id and q.position == ^session.current_position)
      |> Repo.one()
    else
      nil
    end
  end
end
