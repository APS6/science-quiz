defmodule ScienceQuizWeb.QuizLiveTest do
  use ScienceQuizWeb.ConnCase

  import Phoenix.LiveViewTest
  import ScienceQuiz.QuizzesFixtures

  @create_attrs %{title: "some title"}
  @update_attrs %{title: "some updated title"}
  @invalid_attrs %{title: nil}

  setup :register_and_log_in_user

  defp create_quiz(%{scope: scope}) do
    quiz = quiz_fixture(scope)

    %{quiz: quiz}
  end

  describe "Index" do
    setup [:create_quiz]

    test "lists all quizzes", %{conn: conn, quiz: quiz} do
      {:ok, _index_live, html} = live(conn, ~p"/quizzes")

      assert html =~ "Listing Quizzes"
      assert html =~ quiz.title
    end

    test "saves new quiz", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/quizzes")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Quiz")
               |> render_click()
               |> follow_redirect(conn, ~p"/quizzes/new")

      assert render(form_live) =~ "New Quiz"

      assert form_live
             |> form("#quiz-form", quiz: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#quiz-form", quiz: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/quizzes")

      html = render(index_live)
      assert html =~ "Quiz created successfully"
      assert html =~ "some title"
    end

    test "updates quiz in listing", %{conn: conn, quiz: quiz} do
      {:ok, index_live, _html} = live(conn, ~p"/quizzes")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#quizzes-#{quiz.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/quizzes/#{quiz}/edit")

      assert render(form_live) =~ "Edit Quiz"

      assert form_live
             |> form("#quiz-form", quiz: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#quiz-form", quiz: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/quizzes")

      html = render(index_live)
      assert html =~ "Quiz updated successfully"
      assert html =~ "some updated title"
    end

    test "deletes quiz in listing", %{conn: conn, quiz: quiz} do
      {:ok, index_live, _html} = live(conn, ~p"/quizzes")

      assert index_live |> element("#quizzes-#{quiz.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#quizzes-#{quiz.id}")
    end
  end

  describe "Show" do
    setup [:create_quiz]

    test "displays quiz", %{conn: conn, quiz: quiz} do
      {:ok, _show_live, html} = live(conn, ~p"/quizzes/#{quiz}")

      assert html =~ "Show Quiz"
      assert html =~ quiz.title
    end

    test "updates quiz and returns to show", %{conn: conn, quiz: quiz} do
      {:ok, show_live, _html} = live(conn, ~p"/quizzes/#{quiz}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/quizzes/#{quiz}/edit?return_to=show")

      assert render(form_live) =~ "Edit Quiz"

      assert form_live
             |> form("#quiz-form", quiz: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#quiz-form", quiz: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/quizzes/#{quiz}")

      html = render(show_live)
      assert html =~ "Quiz updated successfully"
      assert html =~ "some updated title"
    end
  end
end
