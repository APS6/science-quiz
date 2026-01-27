defmodule ScienceQuizWeb.QuizSessionLiveTest do
  use ScienceQuizWeb.ConnCase

  import Phoenix.LiveViewTest
  import ScienceQuiz.QuizzesFixtures

  @create_attrs %{
    status: "some status",
    started_at: "2025-11-13T08:34:00Z",
    current_position: 42,
    score: 42,
    ended_at: "2025-11-13T08:34:00Z"
  }
  @update_attrs %{
    status: "some updated status",
    started_at: "2025-11-14T08:34:00Z",
    current_position: 43,
    score: 43,
    ended_at: "2025-11-14T08:34:00Z"
  }
  @invalid_attrs %{status: nil, started_at: nil, current_position: nil, score: nil, ended_at: nil}

  setup :register_and_log_in_user

  defp create_quiz_session(%{scope: scope}) do
    quiz_session = quiz_session_fixture(scope)

    %{quiz_session: quiz_session}
  end

  describe "Index" do
    setup [:create_quiz_session]

    test "lists all quiz_sessions", %{conn: conn, quiz_session: quiz_session} do
      {:ok, _index_live, html} = live(conn, ~p"/quiz_sessions")

      assert html =~ "Listing Quiz sessions"
      assert html =~ quiz_session.status
    end

    test "saves new quiz_session", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/quiz_sessions")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Quiz session")
               |> render_click()
               |> follow_redirect(conn, ~p"/quiz_sessions/new")

      assert render(form_live) =~ "New Quiz session"

      assert form_live
             |> form("#quiz_session-form", quiz_session: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#quiz_session-form", quiz_session: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/quiz_sessions")

      html = render(index_live)
      assert html =~ "Quiz session created successfully"
      assert html =~ "some status"
    end

    test "updates quiz_session in listing", %{conn: conn, quiz_session: quiz_session} do
      {:ok, index_live, _html} = live(conn, ~p"/quiz_sessions")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#quiz_sessions-#{quiz_session.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/quiz_sessions/#{quiz_session}/edit")

      assert render(form_live) =~ "Edit Quiz session"

      assert form_live
             |> form("#quiz_session-form", quiz_session: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#quiz_session-form", quiz_session: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/quiz_sessions")

      html = render(index_live)
      assert html =~ "Quiz session updated successfully"
      assert html =~ "some updated status"
    end

    test "deletes quiz_session in listing", %{conn: conn, quiz_session: quiz_session} do
      {:ok, index_live, _html} = live(conn, ~p"/quiz_sessions")

      assert index_live
             |> element("#quiz_sessions-#{quiz_session.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#quiz_sessions-#{quiz_session.id}")
    end
  end

  describe "Show" do
    setup [:create_quiz_session]

    test "displays quiz_session", %{conn: conn, quiz_session: quiz_session} do
      {:ok, _show_live, html} = live(conn, ~p"/quiz_sessions/#{quiz_session}")

      assert html =~ "Show Quiz session"
      assert html =~ quiz_session.status
    end

    test "updates quiz_session and returns to show", %{conn: conn, quiz_session: quiz_session} do
      {:ok, show_live, _html} = live(conn, ~p"/quiz_sessions/#{quiz_session}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/quiz_sessions/#{quiz_session}/edit?return_to=show")

      assert render(form_live) =~ "Edit Quiz session"

      assert form_live
             |> form("#quiz_session-form", quiz_session: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#quiz_session-form", quiz_session: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/quiz_sessions/#{quiz_session}")

      html = render(show_live)
      assert html =~ "Quiz session updated successfully"
      assert html =~ "some updated status"
    end
  end
end
