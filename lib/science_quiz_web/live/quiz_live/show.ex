defmodule ScienceQuizWeb.QuizLive.Show do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes
  alias ScienceQuiz.Games

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@quiz.title}
        <:subtitle>Quiz Details</:subtitle>
        <:actions>
          <.button navigate={~p"/quizzes"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/quizzes/#{@quiz}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit quiz
          </.button>
        </:actions>
      </.header>

      <div class="mt-8 space-y-6">
        <%!-- Quiz Summary --%>
        <div class="bg-white shadow rounded-lg p-6">
          <h3 class="text-lg font-semibold mb-4">Quiz Summary</h3>
          <dl class="grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div class="border-l-4 border-blue-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Rounds</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {length(@quiz.rounds)}
              </dd>
            </div>
            <div class="border-l-4 border-green-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Total Questions</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {total_questions(@quiz.rounds)}
              </dd>
            </div>
            <div class="border-l-4 border-purple-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Total Points</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {total_points(@quiz.rounds)}
              </dd>
            </div>
          </dl>
        </div>

        <%!-- Rounds List --%>
        <div class="bg-white shadow rounded-lg p-6">
          <h3 class="text-lg font-semibold mb-4">Rounds</h3>

          <%= if @quiz.rounds == [] do %>
            <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
              <.icon name="hero-folder-open" class="mx-auto h-12 w-12 text-gray-400" />
              <p class="mt-2 text-sm text-gray-600">
                No rounds yet. Click "Edit quiz" to add rounds and questions.
              </p>
            </div>
          <% else %>
            <div class="space-y-6">
              <%= for round <- @quiz.rounds do %>
                <div class="border rounded-lg p-4 bg-gray-50">
                  <div class="flex items-center justify-between mb-3">
                    <div class="flex items-center gap-3">
                      <span class="inline-flex items-center justify-center w-8 h-8 bg-indigo-600 text-white rounded-full font-semibold text-sm">
                        {round.position}
                      </span>
                      <h4 class="text-lg font-medium text-gray-900">{round.name}</h4>
                      <span class={"px-2 py-1 text-xs font-medium rounded-full #{round_type_style(round.type)}"}>
                        {String.capitalize(round.type)}
                      </span>
                    </div>
                    <div class="text-sm text-gray-600">
                      {length(round.questions)} questions • {round.time_per_question}s per question
                    </div>
                  </div>

                  <%= if round.questions != [] do %>
                    <div class="ml-11 space-y-2">
                      <%= for question <- round.questions do %>
                        <div class="flex items-center gap-3 p-2 bg-white rounded border">
                          <span class="text-sm font-medium text-gray-500 w-6">
                            {question.position}.
                          </span>
                          <span class="flex-1 text-sm text-gray-900 truncate">
                            {question.content}
                          </span>
                          <span class="text-xs text-gray-500">{question.points} pts</span>
                        </div>
                      <% end %>
                    </div>
                  <% else %>
                    <div class="ml-11 text-sm text-gray-500 italic">No questions in this round</div>
                  <% end %>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <%!-- Actions --%>
        <div class="flex gap-4">
          <.button phx-click="start_game" variant="primary" phx-disable-with="Starting...">
            <.icon name="hero-play" /> Start Team Game
          </.button>
          <.button navigate={~p"/quizzes"}>
            Back to Quizzes
          </.button>
        </div>
      </div>
    </Layouts.app>
    """
  end

  defp round_type_style("standard"), do: "bg-green-100 text-green-800"
  defp round_type_style("picture"), do: "bg-blue-100 text-blue-800"
  defp round_type_style("wager"), do: "bg-amber-100 text-amber-800"
  defp round_type_style(_), do: "bg-gray-100 text-gray-800"

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    quiz = Quizzes.get_quiz!(socket.assigns.current_scope, id)

    {:ok,
     socket
     |> assign(:page_title, quiz.title)
     |> assign(:quiz, quiz)}
  end

  @impl true
  def handle_info(
        {:updated, %ScienceQuiz.Quizzes.Quiz{id: id} = _quiz},
        %{assigns: %{quiz: %{id: id}}} = socket
      ) do
    updated_quiz = Quizzes.get_quiz!(socket.assigns.current_scope, id)
    {:noreply, assign(socket, :quiz, updated_quiz)}
  end

  def handle_info(
        {:deleted, %ScienceQuiz.Quizzes.Quiz{id: id}},
        %{assigns: %{quiz: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current quiz was deleted.")
     |> push_navigate(to: ~p"/quizzes")}
  end

  def handle_info({type, %ScienceQuiz.Quizzes.Quiz{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end

  @impl true
  def handle_event("start_game", _params, socket) do
    quiz = socket.assigns.quiz

    if length(quiz.rounds) == 0 do
      {:noreply, put_flash(socket, :error, "Add at least one round before starting a game")}
    else
      case Games.create_game_session(quiz) do
        {:ok, game_session} ->
          {:noreply, push_navigate(socket, to: ~p"/host/#{game_session.id}")}

        {:error, _changeset} ->
          {:noreply, put_flash(socket, :error, "Failed to create game session")}
      end
    end
  end

  defp total_questions(rounds) do
    Enum.reduce(rounds, 0, fn r, acc -> acc + length(r.questions) end)
  end

  defp total_points(rounds) do
    rounds
    |> Enum.flat_map(& &1.questions)
    |> Enum.reduce(0, fn q, acc -> acc + (q.points || 0) end)
  end
end
