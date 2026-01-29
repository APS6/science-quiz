defmodule ScienceQuizWeb.KbcQuizLive.Show do
  @moduledoc """
  LiveView for viewing a KBC quiz and starting sessions.
  """
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@quiz.title}
        <:subtitle>KBC Solo Quiz</:subtitle>
        <:actions>
          <.button navigate={~p"/kbc"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/kbc/#{@quiz}/edit"}>
            <.icon name="hero-pencil-square" /> Edit
          </.button>
        </:actions>
      </.header>

      <div class="mt-8 space-y-6">
        <%!-- Quiz Summary --%>
        <div class="bg-white shadow rounded-lg p-6">
          <dl class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div class="border-l-4 border-blue-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Questions</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {length(@quiz.solo_questions)}
              </dd>
            </div>
            <div class="border-l-4 border-green-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Total Points</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {total_points(@quiz.solo_questions)}
              </dd>
            </div>
          </dl>
        </div>

        <%!-- Questions List --%>
        <div class="bg-white shadow rounded-lg p-6">
          <h3 class="text-lg font-semibold mb-4">Questions</h3>

          <%= if @quiz.solo_questions == [] do %>
            <div class="text-center py-8 bg-gray-50 rounded border-2 border-dashed border-gray-300">
              <p class="text-sm text-gray-600">No questions yet. Click Edit to add questions.</p>
            </div>
          <% else %>
            <div class="space-y-2">
              <%= for question <- @quiz.solo_questions do %>
                <div class="flex items-center gap-3 p-3 bg-gray-50 rounded border">
                  <span class="text-sm font-medium text-gray-500 w-8">{question.position}.</span>
                  <span class="flex-1 text-sm text-gray-900 truncate">{question.content}</span>
                  <span class="text-xs text-gray-500">{question.time}s</span>
                  <span class="text-xs text-gray-500">{question.points} pts</span>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <%!-- Actions --%>
        <div class="flex gap-4">
          <.button phx-click="start_session" variant="primary" phx-disable-with="Starting...">
            <.icon name="hero-play" /> Start Quiz Session
          </.button>
          <.button navigate={~p"/kbc"}>Back to Quizzes</.button>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    quiz =
      Quizzes.get_quiz!(socket.assigns.current_scope, id)
      |> ScienceQuiz.Repo.preload(:solo_questions)

    {:ok,
     socket
     |> assign(:page_title, quiz.title)
     |> assign(:quiz, quiz)}
  end

  @impl true
  def handle_event("start_session", _params, socket) do
    quiz = socket.assigns.quiz

    if length(quiz.solo_questions) == 0 do
      {:noreply, put_flash(socket, :error, "Add at least one question before starting")}
    else
      case Quizzes.create_quiz_session(quiz.id) do
        {:ok, session} ->
          {:noreply, push_navigate(socket, to: ~p"/kbc/host/#{session.id}")}

        {:error, _changeset} ->
          {:noreply, put_flash(socket, :error, "Failed to create session")}
      end
    end
  end

  defp total_points(questions) do
    Enum.reduce(questions, 0, fn q, acc -> acc + (q.points || 0) end)
  end
end
