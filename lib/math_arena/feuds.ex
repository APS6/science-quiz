defmodule ScienceQuiz.Feuds do
  @moduledoc """
  The Feuds context.
  """

  import Ecto.Query, warn: false
  alias ScienceQuiz.Repo

  alias ScienceQuiz.Feuds.Feud
  alias ScienceQuiz.Accounts.Scope

  @doc """
  Returns the list of feuds.

  ## Examples

      iex> list_feuds(scope)
      [%Feud{}, ...]

  """
  def list_feuds(%Scope{} = scope) do
    Repo.all_by(Feud, user_id: scope.user.id)
  end

  @doc """
  Gets a single feud.

  Raises `Ecto.NoResultsError` if the Feud does not exist.

  ## Examples

      iex> get_feud!(scope, 123)
      %Feud{}

      iex> get_feud!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_feud!(%Scope{} = scope, id) do
    Repo.get_by!(Feud, id: id, user_id: scope.user.id)
  end

  @doc """
  Creates a feud.

  ## Examples

      iex> create_feud(scope, %{field: value})
      {:ok, %Feud{}}

      iex> create_feud(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_feud(%Scope{} = scope, attrs) do
    with {:ok, feud = %Feud{}} <-
           %Feud{}
           |> Feud.changeset(attrs, scope)
           |> Repo.insert() do
      {:ok, feud}
    end
  end

  @doc """
  Updates a feud.

  ## Examples

      iex> update_feud(scope, feud, %{field: new_value})
      {:ok, %Feud{}}

      iex> update_feud(scope, feud, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_feud(%Scope{} = scope, %Feud{} = feud, attrs) do
    true = feud.user_id == scope.user.id

    with {:ok, feud = %Feud{}} <-
           feud
           |> Feud.changeset(attrs, scope)
           |> Repo.update() do
      {:ok, feud}
    end
  end

  @doc """
  Deletes a feud.

  ## Examples

      iex> delete_feud(scope, feud)
      {:ok, %Feud{}}

      iex> delete_feud(scope, feud)
      {:error, %Ecto.Changeset{}}

  """
  def delete_feud(%Scope{} = scope, %Feud{} = feud) do
    true = feud.user_id == scope.user.id

    with {:ok, feud = %Feud{}} <-
           Repo.delete(feud) do
      {:ok, feud}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking feud changes.

  ## Examples

      iex> change_feud(scope, feud)
      %Ecto.Changeset{data: %Feud{}}

  """
  def change_feud(%Scope{} = scope, %Feud{} = feud, attrs \\ %{}) do
    true = feud.user_id == scope.user.id

    Feud.changeset(feud, attrs, scope)
  end

  alias ScienceQuiz.Feuds.FeudQuestion

  @doc """
  Returns the list of questions for a feud.

  ## Examples

      iex> list_questions_for_feud(feud_id)
      [%FeudQuestion{}, ...]

  """
  def list_questions_for_feud(feud_id) do
    FeudQuestion
    |> where([q], q.feud_id == ^feud_id)
    |> order_by([q], asc: q.position)
    |> Repo.all()
  end

  @doc """
  Gets a single feud question.

  Raises `Ecto.NoResultsError` if the FeudQuestion does not exist.

  ## Examples

      iex> get_feud_question!(123)
      %FeudQuestion{}

      iex> get_feud_question!(456)
      ** (Ecto.NoResultsError)

  """
  def get_feud_question!(id) do
    Repo.get!(FeudQuestion, id)
  end

  @doc """
  Creates a feud question.

  ## Examples

      iex> create_feud_question(%{field: value})
      {:ok, %FeudQuestion{}}

      iex> create_feud_question(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_feud_question(attrs) do
    %FeudQuestion{}
    |> FeudQuestion.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a feud question.

  ## Examples

      iex> update_feud_question(feud_question, %{field: new_value})
      {:ok, %FeudQuestion{}}

      iex> update_feud_question(feud_question, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_feud_question(%FeudQuestion{} = feud_question, attrs) do
    feud_question
    |> FeudQuestion.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a feud question.

  ## Examples

      iex> delete_feud_question(feud_question)
      {:ok, %FeudQuestion{}}

      iex> delete_feud_question(feud_question)
      {:error, %Ecto.Changeset{}}

  """
  def delete_feud_question(%FeudQuestion{} = feud_question) do
    Repo.delete(feud_question)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking feud question changes.

  ## Examples

      iex> change_feud_question(feud_question)
      %Ecto.Changeset{data: %FeudQuestion{}}

  """
  def change_feud_question(%FeudQuestion{} = feud_question, attrs \\ %{}) do
    FeudQuestion.changeset(feud_question, attrs)
  end

  alias ScienceQuiz.Feuds.FeudAnswer

  @doc """
  Returns the list of answers for a feud question.

  ## Examples

      iex> list_answers_for_question(question_id)
      [%FeudAnswer{}, ...]

  """
  def list_answers_for_question(question_id) do
    FeudAnswer
    |> where([a], a.feud_question_id == ^question_id)
    |> order_by([a], asc: a.position)
    |> Repo.all()
  end

  @doc """
  Creates a feud answer.

  ## Examples

      iex> create_feud_answer(%{field: value})
      {:ok, %FeudAnswer{}}

      iex> create_feud_answer(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_feud_answer(attrs) do
    %FeudAnswer{}
    |> FeudAnswer.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a feud answer.

  ## Examples

      iex> update_feud_answer(feud_answer, %{field: new_value})
      {:ok, %FeudAnswer{}}

      iex> update_feud_answer(feud_answer, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_feud_answer(%FeudAnswer{} = feud_answer, attrs) do
    feud_answer
    |> FeudAnswer.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a feud answer.

  ## Examples

      iex> delete_feud_answer(feud_answer)
      {:ok, %FeudAnswer{}}

      iex> delete_feud_answer(feud_answer)
      {:error, %Ecto.Changeset{}}

  """
  def delete_feud_answer(%FeudAnswer{} = feud_answer) do
    Repo.delete(feud_answer)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking feud answer changes.

  ## Examples

      iex> change_feud_answer(feud_answer)
      %Ecto.Changeset{data: %FeudAnswer{}}

  """
  def change_feud_answer(%FeudAnswer{} = feud_answer, attrs \\ %{}) do
    FeudAnswer.changeset(feud_answer, attrs)
  end

  alias ScienceQuiz.Feuds.FeudSession

  @doc """
  Returns the list of feud_sessions for a feud.

  ## Examples

      iex> list_feud_sessions_for_feud(feud_id)
      [%FeudSession{}, ...]

  """
  def list_feud_sessions_for_feud(feud_id) do
    FeudSession
    |> where([fs], fs.feud_id == ^feud_id)
    |> order_by([fs], desc: fs.started_at)
    |> Repo.all()
  end

  @doc """
  Gets a single feud_session.

  Raises `Ecto.NoResultsError` if the Feud session does not exist.

  ## Examples

      iex> get_feud_session!(123)
      %FeudSession{}

      iex> get_feud_session!(456)
      ** (Ecto.NoResultsError)

  """
  def get_feud_session!(id) do
    Repo.get!(FeudSession, id)
  end

  @doc """
  Creates a feud_session.

  ## Examples

      iex> create_feud_session(%{field: value})
      {:ok, %FeudSession{}}

      iex> create_feud_session(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_feud_session(attrs) do
    %FeudSession{}
    |> FeudSession.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Starts a feud session.
  """
  def start_feud_session(%FeudSession{} = feud_session) do
    feud_session
    |> FeudSession.start_changeset(%{})
    |> Repo.update()
  end

  @doc """
  Updates a feud_session.

  ## Examples

      iex> update_feud_session(feud_session, %{field: new_value})
      {:ok, %FeudSession{}}

      iex> update_feud_session(feud_session, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_feud_session(%FeudSession{} = feud_session, attrs) do
    feud_session
    |> FeudSession.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Advances feud session to next question and resets board state.
  """
  def advance_to_next_question(%FeudSession{} = feud_session) do
    feud_session
    |> FeudSession.changeset(%{
      current_position: (feud_session.current_position || 0) + 1,
      board_score: 0,
      revealed_answers: []
    })
    |> Repo.update()
  end

  @doc """
  Reveals an answer in the current question.
  """
  def reveal_answer(%FeudSession{} = feud_session, answer_id, points) do
    revealed_answers = [answer_id | feud_session.revealed_answers] |> Enum.uniq()
    new_board_score = feud_session.board_score + points

    feud_session
    |> FeudSession.changeset(%{
      revealed_answers: revealed_answers,
      board_score: new_board_score
    })
    |> Repo.update()
  end

  @doc """
  Awards board points to a team with multiplier applied.
  """
  def award_points(%FeudSession{} = feud_session, team) do
    multiplier = get_multiplier(feud_session.current_position)
    points_to_award = feud_session.board_score * multiplier

    attrs =
      case team do
        1 ->
          %{
            team1_score: feud_session.team1_score + points_to_award,
            board_score: 0
          }

        2 ->
          %{
            team2_score: feud_session.team2_score + points_to_award,
            board_score: 0
          }
      end

    feud_session
    |> FeudSession.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Gets the multiplier for the current question position.
  Questions 1-2: x1, Question 3: x2, Question 4: x3
  """
  def get_multiplier(position) do
    case position do
      1 -> 1
      2 -> 1
      3 -> 2
      4 -> 3
      _ -> 1
    end
  end

  @doc """
  Finishes a feud session.
  """
  def finish_feud_session(%FeudSession{} = feud_session) do
    feud_session
    |> FeudSession.finish_changeset(%{})
    |> Repo.update()
  end

  @doc """
  Deletes a feud_session.

  ## Examples

      iex> delete_feud_session(feud_session)
      {:ok, %FeudSession{}}

      iex> delete_feud_session(feud_session)
      {:error, %Ecto.Changeset{}}

  """
  def delete_feud_session(%FeudSession{} = feud_session) do
    Repo.delete(feud_session)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking feud_session changes.

  ## Examples

      iex> change_feud_session(feud_session)
      %Ecto.Changeset{data: %FeudSession{}}

  """
  def change_feud_session(%FeudSession{} = feud_session, attrs \\ %{}) do
    FeudSession.changeset(feud_session, attrs)
  end

  @doc """
  Gets a feud with all its questions and answers preloaded.
  """
  def get_feud_with_questions!(%Scope{} = scope, id) do
    questions_query =
      from(q in FeudQuestion,
        order_by: [asc: q.position],
        preload: [answers: ^from(a in FeudAnswer, order_by: [asc: a.position])]
      )

    Feud
    |> where([f], f.id == ^id and f.user_id == ^scope.user.id)
    |> preload(questions: ^questions_query)
    |> Repo.one!()
  end

  @doc """
  Gets the current question for a feud session based on position.
  """
  def get_current_question(%FeudSession{} = session) do
    if session.current_position do
      FeudQuestion
      |> where([q], q.feud_id == ^session.feud_id and q.position == ^session.current_position)
      |> preload(answers: ^from(a in FeudAnswer, order_by: [asc: a.position]))
      |> Repo.one()
    else
      nil
    end
  end
end
