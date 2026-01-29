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
  Generate a round for a quiz.
  """
  def round_fixture(attrs \\ %{}) do
    # Create a quiz first if quiz_id not provided
    quiz_id =
      if Map.has_key?(attrs, :quiz_id) do
        attrs.quiz_id
      else
        scope = ScienceQuiz.AccountsFixtures.user_scope_fixture()
        quiz = quiz_fixture(scope)
        quiz.id
      end

    {:ok, round} =
      attrs
      |> Enum.into(%{
        name: "Round 1",
        type: "standard",
        time_per_question: 30,
        position: 1,
        quiz_id: quiz_id
      })
      |> ScienceQuiz.Quizzes.create_round()

    round
  end

  @doc """
  Generate a question for a round.
  """
  def question_fixture(attrs \\ %{}) do
    # Create a round first if round_id not provided
    round_id =
      if Map.has_key?(attrs, :round_id) do
        attrs.round_id
      else
        round = round_fixture()
        round.id
      end

    {:ok, question} =
      attrs
      |> Enum.into(%{
        content: "some content",
        correct_answer: 0,
        image_url: nil,
        options: ["option1", "option2", "option3", "option4"],
        points: 10,
        position: 1,
        round_id: round_id
      })
      |> ScienceQuiz.Quizzes.create_question()

    question
  end
end
