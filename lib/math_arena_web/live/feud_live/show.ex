defmodule ScienceQuizWeb.FeudLive.Show do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Feuds

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@feud.title}
        <:subtitle>Family Feud Math Game</:subtitle>
        <:actions>
          <.button navigate={~p"/feuds/#{@feud}/edit"} variant="primary">
            <.icon name="hero-pencil-square" /> Edit Feud
          </.button>
        </:actions>
      </.header>

      <div class="mt-8 space-y-8">
        <%!-- Questions Section --%>
        <div>
          <h2 class="text-xl font-semibold mb-4">Questions</h2>
          <%= if @feud.questions == [] do %>
            <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
              <.icon name="hero-question-mark-circle" class="mx-auto h-12 w-12 text-gray-400" />
              <p class="mt-2 text-sm text-gray-600">
                No questions yet. Add some questions to get started.
              </p>
            </div>
          <% else %>
            <div class="space-y-4">
              <%= for {question, index} <- Enum.with_index(@feud.questions) do %>
                <div class="border rounded-lg p-6 bg-white shadow-sm">
                  <h3 class="text-lg font-medium mb-4">Question {index + 1}</h3>
                  <p class="text-gray-700 mb-4">{question.text}</p>

                  <div class="mt-4">
                    <h4 class="text-sm font-semibold text-gray-900 mb-2">Answers:</h4>
                    <div class="space-y-2">
                      <%= for {answer, ans_index} <- Enum.with_index(question.answers) do %>
                        <div class="flex items-center justify-between bg-gray-50 rounded p-3">
                          <div class="flex items-center gap-3">
                            <span class="text-sm font-medium text-gray-500 w-6">
                              {ans_index + 1}.
                            </span>
                            <span class="text-sm text-gray-900">{answer.text}</span>
                          </div>
                          <span class="text-sm font-semibold text-blue-600">{answer.points} pts</span>
                        </div>
                      <% end %>
                    </div>
                  </div>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <%!-- Sessions Section --%>
        <div>
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-xl font-semibold">Game Sessions</h2>
            <.button phx-click="start_session" variant="primary">
              <.icon name="hero-play" /> Start New Session
            </.button>
          </div>

          <%= if @feud_sessions == [] do %>
            <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
              <.icon name="hero-clock" class="mx-auto h-12 w-12 text-gray-400" />
              <p class="mt-2 text-sm text-gray-600">
                No sessions yet. Start a new session to play!
              </p>
            </div>
          <% else %>
            <div class="bg-white shadow rounded-lg overflow-hidden">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Status
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Team 1
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Team 2
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Started
                    </th>
                    <th class="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Actions
                    </th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <%= for session <- @feud_sessions do %>
                    <tr>
                      <td class="px-6 py-4 whitespace-nowrap">
                        <span class={[
                          "px-2 inline-flex text-xs leading-5 font-semibold rounded-full",
                          session.status == "waiting" && "bg-yellow-100 text-yellow-800",
                          session.status == "in_progress" && "bg-green-100 text-green-800",
                          session.status == "finished" && "bg-gray-100 text-gray-800"
                        ]}>
                          {session.status}
                        </span>
                      </td>
                      <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                        {session.team1_score}
                      </td>
                      <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                        {session.team2_score}
                      </td>
                      <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                        <%= if session.started_at do %>
                          {Calendar.strftime(session.started_at, "%Y-%m-%d %H:%M")}
                        <% else %>
                          Not started
                        <% end %>
                      </td>
                      <td class="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                        <%= if session.status != "finished" do %>
                          <div class="flex gap-3 justify-end">
                            <.link
                              navigate={~p"/feud/host/#{session.id}"}
                              class="text-blue-600 hover:text-blue-900"
                            >
                              Host View
                            </.link>
                            <.link
                              navigate={~p"/feud/participant/#{session.id}"}
                              class="text-green-600 hover:text-green-900"
                            >
                              Participant View
                            </.link>
                          </div>
                        <% end %>
                      </td>
                    </tr>
                  <% end %>
                </tbody>
              </table>
            </div>
          <% end %>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    feud = Feuds.get_feud_with_questions!(socket.assigns.current_scope, id)
    feud_sessions = Feuds.list_feud_sessions_for_feud(id)

    {:ok,
     socket
     |> assign(:page_title, feud.title)
     |> assign(:feud, feud)
     |> assign(:feud_sessions, feud_sessions)}
  end

  @impl true
  def handle_event("start_session", _params, socket) do
    case Feuds.create_feud_session(%{feud_id: socket.assigns.feud.id}) do
      {:ok, session} ->
        {:noreply,
         socket
         |> put_flash(:info, "Session created successfully")
         |> push_navigate(to: ~p"/feud/host/#{session.id}")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to create session")}
    end
  end
end
