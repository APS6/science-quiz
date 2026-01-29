defmodule ScienceQuizWeb.QuizLive.Index do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Quizzes
        <:actions>
          <.button variant="primary" navigate={~p"/quizzes/new"}>
            <.icon name="hero-plus" /> New Quiz
          </.button>
        </:actions>
      </.header>

      <.table
        id="quizzes"
        rows={@streams.quizzes}
        row_click={fn {_id, quiz} -> JS.navigate(~p"/quizzes/#{quiz}") end}
      >
        <:col :let={{_id, quiz}} label="Title">{quiz.title}</:col>
        <:action :let={{_id, quiz}}>
          <div class="sr-only">
            <.link navigate={~p"/quizzes/#{quiz}"}>Show</.link>
          </div>
          <.link navigate={~p"/quizzes/#{quiz}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, quiz}}>
          <.link
            phx-click={JS.push("delete", value: %{id: quiz.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Listing Quizzes")
     |> stream(:quizzes, list_quizzes(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    quiz = Quizzes.get_quiz!(socket.assigns.current_scope, id)
    {:ok, _} = Quizzes.delete_quiz(socket.assigns.current_scope, quiz)

    {:noreply, stream_delete(socket, :quizzes, quiz)}
  end

  @impl true
  def handle_info({type, %ScienceQuiz.Quizzes.Quiz{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, stream(socket, :quizzes, list_quizzes(socket.assigns.current_scope), reset: true)}
  end

  defp list_quizzes(current_scope) do
    Quizzes.list_quizzes(current_scope)
    |> Enum.filter(fn quiz -> length(quiz.rounds) > 0 end)
  end
end
