defmodule ScienceQuizWeb.QuizLive.Show do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes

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
              <dt class="text-sm font-medium text-gray-500">Total Questions</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {length(@quiz.questions)}
              </dd>
            </div>
            <div class="border-l-4 border-green-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Total Points</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {total_points(@quiz.questions)}
              </dd>
            </div>
            <div class="border-l-4 border-purple-500 pl-4">
              <dt class="text-sm font-medium text-gray-500">Estimated Time</dt>
              <dd class="mt-1 text-2xl font-semibold text-gray-900">
                {format_time(total_time(@quiz.questions))}
              </dd>
            </div>
          </dl>
        </div>

        <%!-- Questions List --%>
        <div class="bg-white shadow rounded-lg p-6">
          <h3 class="text-lg font-semibold mb-4">Questions</h3>

          <%= if @quiz.questions == [] do %>
            <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
              <.icon name="hero-question-mark-circle" class="mx-auto h-12 w-12 text-gray-400" />
              <p class="mt-2 text-sm text-gray-600">
                No questions yet. Click "Edit quiz" to add questions.
              </p>
            </div>
          <% else %>
            <div class="space-y-6">
              <%= for question <- @quiz.questions do %>
                <div class="border rounded-lg p-6 bg-gray-50">
                  <div class="flex items-start justify-between mb-4">
                    <div class="flex-1">
                      <div class="flex items-center gap-3 mb-2">
                        <span class="inline-flex items-center justify-center w-8 h-8 bg-blue-600 text-white rounded-full font-semibold text-sm">
                          {question.position}
                        </span>
                        <h4 class="text-lg font-medium text-gray-900">
                          {question.content}
                        </h4>
                      </div>
                    </div>
                    <div class="flex gap-4 text-sm text-gray-600 ml-4">
                      <span class="flex items-center gap-1">
                        <.icon name="hero-star" class="w-4 h-4" />
                        {question.points} pts
                      </span>
                      <span class="flex items-center gap-1">
                        <.icon name="hero-clock" class="w-4 h-4" />
                        {question.time}s
                      </span>
                    </div>
                  </div>

                  <%= if question.image_url do %>
                    <div class="mb-4">
                      <img
                        src={question.image_url}
                        alt="Question image"
                        class="max-w-md rounded-lg border border-gray-300"
                      />
                    </div>
                  <% end %>

                  <div class="space-y-2">
                    <%= for {option, index} <- Enum.with_index(question.options) do %>
                      <div class={[
                        "flex items-center gap-3 p-3 rounded-lg border-2",
                        if(index == question.correct_answer,
                          do: "bg-green-50 border-green-500",
                          else: "bg-white border-gray-200"
                        )
                      ]}>
                        <span class={[
                          "flex items-center justify-center w-6 h-6 rounded-full text-sm font-semibold",
                          if(index == question.correct_answer,
                            do: "bg-green-500 text-white",
                            else: "bg-gray-200 text-gray-700"
                          )
                        ]}>
                          {String.upcase(<<index + 65>>)}
                        </span>
                        <span class={[
                          "flex-1",
                          if(index == question.correct_answer,
                            do: "font-semibold text-green-900",
                            else: "text-gray-700"
                          )
                        ]}>
                          {option}
                        </span>
                        <%= if index == question.correct_answer do %>
                          <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" />
                        <% end %>
                      </div>
                    <% end %>
                  </div>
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
          <.button navigate={~p"/quizzes"}>
            Back to Quizzes
          </.button>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    quiz = Quizzes.get_quiz_with_questions!(socket.assigns.current_scope, id)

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
    # Reload with questions when quiz is updated
    updated_quiz = Quizzes.get_quiz_with_questions!(socket.assigns.current_scope, id)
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
  def handle_event("start_session", _params, socket) do
    quiz = socket.assigns.quiz

    case Quizzes.create_quiz_session(%{
           "quiz_id" => quiz.id,
           "status" => "waiting",
           "current_position" => 1,
           "score" => 0
         }) do
      {:ok, session} ->
        {:noreply, push_navigate(socket, to: ~p"/quiz/host/#{session.id}")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to create quiz session")}
    end
  end

  defp total_points(questions) do
    Enum.reduce(questions, 0, fn q, acc -> acc + (q.points || 0) end)
  end

  defp total_time(questions) do
    Enum.reduce(questions, 0, fn q, acc -> acc + (q.time || 0) end)
  end

  defp format_time(seconds) when seconds < 60, do: "#{seconds}s"

  defp format_time(seconds) do
    minutes = div(seconds, 60)
    remaining_seconds = rem(seconds, 60)

    if remaining_seconds == 0 do
      "#{minutes}m"
    else
      "#{minutes}m #{remaining_seconds}s"
    end
  end
end
