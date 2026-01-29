defmodule ScienceQuizWeb.KbcQuizLive.Index do
  @moduledoc """
  LiveView for listing KBC solo quizzes.
  """
  use ScienceQuizWeb, :live_view

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Solo Quizzes (KBC Style)
        <:subtitle>Create and manage KBC-style solo quizzes with lifelines</:subtitle>
        <:actions>
          <.button variant="primary" navigate={~p"/kbc/new"}>
            <.icon name="hero-plus" /> New Quiz
          </.button>
        </:actions>
      </.header>

      <div class="mt-8">
        <%= if @quizzes == [] do %>
          <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
            <.icon name="hero-document-text" class="mx-auto h-12 w-12 text-gray-400" />
            <h3 class="mt-2 text-sm font-semibold text-gray-900">No quizzes</h3>
            <p class="mt-1 text-sm text-gray-500">Get started by creating a new KBC quiz.</p>
            <div class="mt-6">
              <.button variant="primary" navigate={~p"/kbc/new"}>
                <.icon name="hero-plus" /> New Quiz
              </.button>
            </div>
          </div>
        <% else %>
          <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            <%= for quiz <- @quizzes do %>
              <.link
                navigate={~p"/kbc/#{quiz}"}
                class="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow border border-gray-200"
              >
                <h3 class="text-lg font-semibold text-gray-900">{quiz.title}</h3>
                <p class="text-sm text-gray-500 mt-2">
                  {length(quiz.solo_questions)} questions
                </p>
              </.link>
            <% end %>
          </div>
        <% end %>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    quizzes = list_kbc_quizzes(socket.assigns.current_scope)

    {:ok,
     socket
     |> assign(:page_title, "Solo Quizzes")
     |> assign(:quizzes, quizzes)}
  end

  defp list_kbc_quizzes(scope) do
    # Get quizzes that have solo_questions
    ScienceQuiz.Quizzes.list_quizzes(scope)
    |> Enum.map(fn quiz -> ScienceQuiz.Repo.preload(quiz, :solo_questions) end)
    |> Enum.filter(fn quiz -> length(quiz.solo_questions) > 0 end)
  end
end
