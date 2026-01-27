defmodule ScienceQuiz.QuizzesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `ScienceQuiz.Quizzes` context.
  """

  @doc """
  Generate a quiz.
  """
  def quiz_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        title: "some title"
      })

    {:ok, quiz} = ScienceQuiz.Quizzes.create_quiz(scope, attrs)
    quiz
  end

  @doc """
  Generate a question for a quiz.
  """
  def question_fixture(attrs \\ %{}) do
    # Create a quiz first if quiz_id not provided
    quiz_id =
      if Map.has_key?(attrs, :quiz_id) do
        attrs.quiz_id
      else
        scope = ScienceQuiz.AccountsFixtures.user_scope_fixture()
        quiz = quiz_fixture(scope)
        quiz.id
      end

    {:ok, question} =
      attrs
      |> Enum.into(%{
        content: "some content",
        correct_answer: 0,
        image_url: "some image_url",
        options: ["option1", "option2", "option3"],
        points: 10,
        position: 1,
        time: 60,
        quiz_id: quiz_id
      })
      |> ScienceQuiz.Quizzes.create_question()

    question
  end

  @doc """
  Generate a quiz_session.
  """
  def quiz_session_fixture(attrs \\ %{}) do
    # Create a quiz first if quiz_id not provided
    quiz_id =
      if Map.has_key?(attrs, :quiz_id) do
        attrs.quiz_id
      else
        scope = ScienceQuiz.AccountsFixtures.user_scope_fixture()
        quiz = quiz_fixture(scope)
        quiz.id
      end

    attrs =
      Enum.into(attrs, %{
        current_position: 1,
        ended_at: nil,
        score: 0,
        started_at: DateTime.utc_now(),
        status: "waiting",
        quiz_id: quiz_id
      })

    {:ok, quiz_session} = ScienceQuiz.Quizzes.create_quiz_session(attrs)
    quiz_session
  end
end
