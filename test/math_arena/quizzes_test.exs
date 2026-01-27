defmodule ScienceQuiz.QuizzesTest do
  use ScienceQuiz.DataCase

  alias ScienceQuiz.Quizzes

  describe "quizzes" do
    alias ScienceQuiz.Quizzes.Quiz

    import ScienceQuiz.AccountsFixtures, only: [user_scope_fixture: 0]
    import ScienceQuiz.QuizzesFixtures

    @invalid_attrs %{title: nil}

    test "list_quizzes/1 returns all scoped quizzes" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      other_quiz = quiz_fixture(other_scope)
      assert Quizzes.list_quizzes(scope) == [quiz]
      assert Quizzes.list_quizzes(other_scope) == [other_quiz]
    end

    test "get_quiz!/2 returns the quiz with given id" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      other_scope = user_scope_fixture()
      assert Quizzes.get_quiz!(scope, quiz.id) == quiz
      assert_raise Ecto.NoResultsError, fn -> Quizzes.get_quiz!(other_scope, quiz.id) end
    end

    test "create_quiz/2 with valid data creates a quiz" do
      valid_attrs = %{title: "some title"}
      scope = user_scope_fixture()

      assert {:ok, %Quiz{} = quiz} = Quizzes.create_quiz(scope, valid_attrs)
      assert quiz.title == "some title"
      assert quiz.user_id == scope.user.id
    end

    test "create_quiz/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Quizzes.create_quiz(scope, @invalid_attrs)
    end

    test "update_quiz/3 with valid data updates the quiz" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      update_attrs = %{title: "some updated title"}

      assert {:ok, %Quiz{} = quiz} = Quizzes.update_quiz(scope, quiz, update_attrs)
      assert quiz.title == "some updated title"
    end

    test "update_quiz/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      quiz = quiz_fixture(scope)

      assert_raise MatchError, fn ->
        Quizzes.update_quiz(other_scope, quiz, %{})
      end
    end

    test "update_quiz/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Quizzes.update_quiz(scope, quiz, @invalid_attrs)
      assert quiz == Quizzes.get_quiz!(scope, quiz.id)
    end

    test "delete_quiz/2 deletes the quiz" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      assert {:ok, %Quiz{}} = Quizzes.delete_quiz(scope, quiz)
      assert_raise Ecto.NoResultsError, fn -> Quizzes.get_quiz!(scope, quiz.id) end
    end

    test "delete_quiz/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      assert_raise MatchError, fn -> Quizzes.delete_quiz(other_scope, quiz) end
    end

    test "change_quiz/2 returns a quiz changeset" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)
      assert %Ecto.Changeset{} = Quizzes.change_quiz(scope, quiz)
    end
  end

  describe "questions" do
    alias ScienceQuiz.Quizzes.Question

    import ScienceQuiz.AccountsFixtures, only: [user_scope_fixture: 0]
    import ScienceQuiz.QuizzesFixtures

    @invalid_attrs %{
      position: nil,
      time: nil,
      options: nil,
      content: nil,
      correct_answer: nil,
      points: nil,
      image_url: nil
    }

    test "list_questions/1 returns all questions for a quiz" do
      scope = user_scope_fixture()
      quiz1 = quiz_fixture(scope)
      quiz2 = quiz_fixture(scope)
      question1 = question_fixture(%{quiz_id: quiz1.id})
      question2 = question_fixture(%{quiz_id: quiz2.id})
      assert Quizzes.list_questions_for_quiz(quiz1.id) == [question1]
      assert Quizzes.list_questions_for_quiz(quiz2.id) == [question2]
    end

    test "get_question!/1 returns the question with given id" do
      question = question_fixture()
      assert Quizzes.get_question!(question.id) == question
    end

    test "create_question/1 with valid data creates a question" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)

      valid_attrs = %{
        position: 1,
        time: 42,
        options: ["option1", "option2"],
        content: "some content",
        correct_answer: 0,
        points: 42,
        image_url: "some image_url",
        quiz_id: quiz.id
      }

      assert {:ok, %Question{} = question} = Quizzes.create_question(valid_attrs)
      assert question.position == 1
      assert question.time == 42
      assert question.options == ["option1", "option2"]
      assert question.content == "some content"
      assert question.correct_answer == 0
      assert question.points == 42
      assert question.image_url == "some image_url"
      assert question.quiz_id == quiz.id
    end

    test "create_question/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Quizzes.create_question(@invalid_attrs)
    end

    test "update_question/2 with valid data updates the question" do
      question = question_fixture()

      update_attrs = %{
        position: 2,
        time: 43,
        options: ["option1", "option2"],
        content: "some updated content",
        correct_answer: 0,
        points: 43,
        image_url: "some updated image_url"
      }

      assert {:ok, %Question{} = question} =
               Quizzes.update_question(question, update_attrs)

      assert question.position == 2
      assert question.time == 43
      assert question.options == ["option1", "option2"]
      assert question.content == "some updated content"
      assert question.correct_answer == 0
      assert question.points == 43
      assert question.image_url == "some updated image_url"
    end

    test "update_question/2 with invalid data returns error changeset" do
      question = question_fixture()
      assert {:error, %Ecto.Changeset{}} = Quizzes.update_question(question, @invalid_attrs)
      assert question == Quizzes.get_question!(question.id)
    end

    test "delete_question/1 deletes the question" do
      question = question_fixture()
      assert {:ok, %Question{}} = Quizzes.delete_question(question)
      assert_raise Ecto.NoResultsError, fn -> Quizzes.get_question!(question.id) end
    end

    test "change_question/1 returns a question changeset" do
      question = question_fixture()
      assert %Ecto.Changeset{} = Quizzes.change_question(question)
    end
  end

  describe "quiz_sessions" do
    alias ScienceQuiz.Quizzes.QuizSession

    import ScienceQuiz.AccountsFixtures, only: [user_scope_fixture: 0]
    import ScienceQuiz.QuizzesFixtures

    @invalid_attrs %{
      status: nil,
      started_at: nil,
      current_position: nil,
      score: nil,
      ended_at: nil
    }

    test "list_quiz_sessions/1 returns all quiz_sessions for a quiz" do
      scope = user_scope_fixture()
      quiz1 = quiz_fixture(scope)
      quiz2 = quiz_fixture(scope)
      quiz_session1 = quiz_session_fixture(%{quiz_id: quiz1.id})
      quiz_session2 = quiz_session_fixture(%{quiz_id: quiz2.id})
      assert Quizzes.list_quiz_sessions_for_quiz(quiz1.id) == [quiz_session1]
      assert Quizzes.list_quiz_sessions_for_quiz(quiz2.id) == [quiz_session2]
    end

    test "get_quiz_session!/1 returns the quiz_session with given id" do
      quiz_session = quiz_session_fixture()
      assert Quizzes.get_quiz_session!(quiz_session.id) == quiz_session
    end

    test "create_quiz_session/1 with valid data creates a quiz_session" do
      scope = user_scope_fixture()
      quiz = quiz_fixture(scope)

      valid_attrs = %{
        status: "waiting",
        started_at: ~U[2025-11-13 08:34:00Z],
        current_position: 1,
        score: 0,
        ended_at: nil,
        quiz_id: quiz.id
      }

      assert {:ok, %QuizSession{} = quiz_session} =
               Quizzes.create_quiz_session(valid_attrs)

      assert quiz_session.status == "waiting"
      assert quiz_session.started_at == ~U[2025-11-13 08:34:00Z]
      assert quiz_session.current_position == 1
      assert quiz_session.score == 0
      assert quiz_session.ended_at == nil
      assert quiz_session.quiz_id == quiz.id
    end

    test "create_quiz_session/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Quizzes.create_quiz_session(@invalid_attrs)
    end

    test "update_quiz_session/2 with valid data updates the quiz_session" do
      quiz_session = quiz_session_fixture()

      update_attrs = %{
        status: "in_progress",
        started_at: ~U[2025-11-14 08:34:00Z],
        current_position: 2,
        score: 10,
        ended_at: nil
      }

      assert {:ok, %QuizSession{} = quiz_session} =
               Quizzes.update_quiz_session(quiz_session, update_attrs)

      assert quiz_session.status == "in_progress"
      assert quiz_session.started_at == ~U[2025-11-14 08:34:00Z]
      assert quiz_session.current_position == 2
      assert quiz_session.score == 10
      assert quiz_session.ended_at == nil
    end

    test "update_quiz_session/2 with invalid data returns error changeset" do
      quiz_session = quiz_session_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Quizzes.update_quiz_session(quiz_session, @invalid_attrs)

      assert quiz_session == Quizzes.get_quiz_session!(quiz_session.id)
    end

    test "delete_quiz_session/1 deletes the quiz_session" do
      quiz_session = quiz_session_fixture()
      assert {:ok, %QuizSession{}} = Quizzes.delete_quiz_session(quiz_session)

      assert_raise Ecto.NoResultsError, fn ->
        Quizzes.get_quiz_session!(quiz_session.id)
      end
    end

    test "change_quiz_session/1 returns a quiz_session changeset" do
      quiz_session = quiz_session_fixture()
      assert %Ecto.Changeset{} = Quizzes.change_quiz_session(quiz_session)
    end
  end
end
