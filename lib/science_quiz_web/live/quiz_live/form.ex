defmodule ScienceQuizWeb.QuizLive.Form do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes
  alias ScienceQuiz.Quizzes.{Quiz, Round, Question}

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Create your quiz with rounds and questions.</:subtitle>
      </.header>

      <div class="space-y-8">
        <%!-- Quiz Title Section --%>
        <div class="bg-white shadow rounded-lg p-6">
          <label class="block text-sm font-semibold leading-6 text-zinc-900">
            Quiz Title
          </label>
          <input
            type="text"
            id="quiz_title"
            name="quiz_title"
            value={@quiz_title}
            placeholder="Enter quiz title"
            phx-debounce="300"
            phx-blur="update_title"
            class="mt-2 block w-full rounded-lg border-zinc-300 py-[7px] px-[11px] text-zinc-900 focus:border-zinc-400 focus:outline-none focus:ring-4 focus:ring-zinc-800/5 sm:text-sm sm:leading-6"
          />
          <%= if @quiz_title == "" do %>
            <p class="mt-2 text-sm text-red-600">Title is required</p>
          <% end %>
        </div>

        <%!-- Rounds Section --%>
        <div>
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-xl font-semibold">Rounds</h2>
            <.button type="button" phx-click="add_round" variant="primary">
              <.icon name="hero-plus" class="w-4 h-4" /> Add Round
            </.button>
          </div>

          <%= if @rounds == [] do %>
            <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
              <.icon name="hero-folder-open" class="mx-auto h-12 w-12 text-gray-400" />
              <p class="mt-2 text-sm text-gray-600">
                No rounds yet. Click "Add Round" to get started.
              </p>
            </div>
          <% else %>
            <div class="space-y-6">
              <%= for {round, r_index} <- Enum.with_index(@rounds) do %>
                <div class="border rounded-lg bg-white shadow-sm">
                  <%!-- Round Header --%>
                  <div class="p-4 border-b bg-gray-50 rounded-t-lg flex items-center justify-between">
                    <div class="flex items-center gap-4 flex-1">
                      <span class="inline-flex items-center justify-center w-8 h-8 bg-indigo-600 text-white rounded-full font-semibold text-sm">
                        {r_index + 1}
                      </span>
                      <input
                        type="text"
                        value={round["name"]}
                        placeholder="Round name"
                        phx-blur="update_round_field"
                        phx-value-index={r_index}
                        phx-value-field="name"
                        class="flex-1 rounded-lg border-gray-300 text-sm font-medium"
                      />
                      <form phx-change="update_round_type" class="inline-block">
                        <input type="hidden" name="index" value={r_index} />
                        <select
                          name="type"
                          class="rounded-lg border-gray-300 text-sm"
                        >
                          {Phoenix.HTML.Form.options_for_select(
                            [{"Standard", "standard"}, {"Picture", "picture"}, {"Wager", "wager"}],
                            round["type"]
                          )}
                        </select>
                      </form>
                      <div class="flex items-center gap-2">
                        <label class="text-sm text-gray-600">Time:</label>
                        <input
                          type="number"
                          value={round["time_per_question"]}
                          min="5"
                          max="120"
                          phx-blur="update_round_field"
                          phx-value-index={r_index}
                          phx-value-field="time_per_question"
                          class="w-16 rounded-lg border-gray-300 text-sm [appearance:textfield] [&::-webkit-outer-spin-button]:appearance-none [&::-webkit-inner-spin-button]:appearance-none"
                        />
                        <span class="text-sm text-gray-600">sec</span>
                      </div>
                    </div>
                    <button
                      type="button"
                      phx-click="delete_round"
                      phx-value-index={r_index}
                      class="ml-4 text-red-400 hover:text-red-600"
                      data-confirm="Delete this round and all its questions?"
                    >
                      <.icon name="hero-trash" class="w-5 h-5" />
                    </button>
                  </div>

                  <%!-- Questions in this round --%>
                  <div class="p-4 space-y-3">
                    <%= for {question, q_index} <- Enum.with_index(round["questions"] || []) do %>
                      <div class="border rounded-lg p-4 bg-gray-50">
                        <div class="flex items-start gap-4">
                          <span class="text-sm font-medium text-gray-500 mt-2">{q_index + 1}.</span>
                          <div class="flex-1 space-y-3">
                            <input
                              type="text"
                              value={question["content"]}
                              placeholder="Question text"
                              phx-blur="update_question_content"
                              phx-value-round={r_index}
                              phx-value-question={q_index}
                              class="w-full rounded-lg border-gray-300 text-sm"
                            />

                            <%!-- Options --%>
                            <div class="grid grid-cols-2 gap-2">
                              <%= for {option, o_index} <- Enum.with_index(question["options"] || []) do %>
                                <div class="flex items-center gap-2">
                                  <input
                                    type="radio"
                                    name={"q_#{r_index}_#{q_index}_correct"}
                                    checked={question["correct_answer"] == o_index}
                                    phx-click="set_correct"
                                    phx-value-round={r_index}
                                    phx-value-question={q_index}
                                    phx-value-option={o_index}
                                    class="text-green-600"
                                  />
                                  <input
                                    type="text"
                                    value={option}
                                    placeholder={"Option #{o_index + 1}"}
                                    phx-blur="update_option"
                                    phx-value-round={r_index}
                                    phx-value-question={q_index}
                                    phx-value-option={o_index}
                                    class="flex-1 rounded-lg border-gray-300 text-sm"
                                  />
                                </div>
                              <% end %>
                            </div>

                            <div class="flex items-center gap-4">
                              <div class="flex items-center gap-2">
                                <label class="text-sm text-gray-600">Points:</label>
                                <input
                                  type="number"
                                  value={question["points"]}
                                  min="1"
                                  phx-blur="update_question_field"
                                  phx-value-round={r_index}
                                  phx-value-question={q_index}
                                  phx-value-field="points"
                                  class="w-16 rounded-lg border-gray-300 text-sm"
                                />
                              </div>
                              <%= if round["type"] == "picture" do %>
                                <div class="flex items-center gap-2 flex-1">
                                  <label class="text-sm text-gray-600">Image URL:</label>
                                  <input
                                    type="text"
                                    value={question["image_url"]}
                                    placeholder="https://..."
                                    phx-blur="update_question_field"
                                    phx-value-round={r_index}
                                    phx-value-question={q_index}
                                    phx-value-field="image_url"
                                    class="flex-1 rounded-lg border-gray-300 text-sm"
                                  />
                                </div>
                              <% end %>
                              <button
                                type="button"
                                phx-click="delete_question"
                                phx-value-round={r_index}
                                phx-value-question={q_index}
                                class="text-red-400 hover:text-red-600"
                              >
                                <.icon name="hero-x-mark" class="w-4 h-4" />
                              </button>
                            </div>
                          </div>
                        </div>
                      </div>
                    <% end %>

                    <button
                      type="button"
                      phx-click="add_question"
                      phx-value-round={r_index}
                      class="w-full py-2 text-sm text-blue-600 hover:text-blue-800 border-2 border-dashed border-gray-300 rounded-lg hover:border-blue-300"
                    >
                      + Add Question to this round
                    </button>
                  </div>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <%!-- Action Buttons --%>
        <footer class="flex items-center gap-4 pt-6 border-t">
          <.button phx-click="save_all" variant="primary" phx-disable-with="Saving...">
            Save Quiz
          </.button>
          <.button navigate={return_path(@current_scope, @return_to, @quiz)}>
            Cancel
          </.button>
        </footer>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    quiz = Quizzes.get_quiz!(socket.assigns.current_scope, id)
    rounds = Enum.map(quiz.rounds, &round_to_map/1)

    socket
    |> assign(:page_title, "Edit Quiz")
    |> assign(:quiz, quiz)
    |> assign(:quiz_title, quiz.title)
    |> assign(:rounds, rounds)
  end

  defp apply_action(socket, :new, _params) do
    quiz = %Quiz{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Quiz")
    |> assign(:quiz, quiz)
    |> assign(:quiz_title, "")
    |> assign(:rounds, [])
  end

  defp round_to_map(%Round{} = round) do
    %{
      "id" => round.id,
      "name" => round.name || "",
      "type" => round.type || "standard",
      "time_per_question" => round.time_per_question || 30,
      "position" => round.position,
      "questions" => Enum.map(round.questions, &question_to_map/1)
    }
  end

  defp question_to_map(%Question{} = question) do
    %{
      "id" => question.id,
      "content" => question.content || "",
      "options" => question.options || ["", "", "", ""],
      "correct_answer" => question.correct_answer || 0,
      "points" => question.points || 10,
      "image_url" => question.image_url || "",
      "position" => question.position
    }
  end

  # ============================================
  # Event Handlers
  # ============================================

  @impl true
  def handle_event("update_title", %{"value" => title}, socket) do
    {:noreply, assign(socket, quiz_title: title)}
  end

  def handle_event("add_round", _params, socket) do
    new_round = %{
      "name" => "Round #{length(socket.assigns.rounds) + 1}",
      "type" => "standard",
      "time_per_question" => 30,
      "position" => length(socket.assigns.rounds) + 1,
      "questions" => []
    }

    {:noreply, assign(socket, rounds: socket.assigns.rounds ++ [new_round])}
  end

  def handle_event("delete_round", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)
    rounds = List.delete_at(socket.assigns.rounds, index)
    {:noreply, assign(socket, rounds: rounds)}
  end

  def handle_event(
        "update_round_field",
        %{"index" => index_str, "field" => field, "value" => value},
        socket
      ) do
    index = String.to_integer(index_str)
    rounds = socket.assigns.rounds
    round = Enum.at(rounds, index)

    value = if field == "time_per_question", do: parse_integer(value), else: value
    updated_round = Map.put(round, field, value)
    updated_rounds = List.replace_at(rounds, index, updated_round)

    {:noreply, assign(socket, rounds: updated_rounds)}
  end

  def handle_event("update_round_type", %{"index" => index_str, "type" => type_value}, socket) do
    index = String.to_integer(index_str)
    rounds = socket.assigns.rounds
    round = Enum.at(rounds, index)

    updated_round = Map.put(round, "type", type_value)
    updated_rounds = List.replace_at(rounds, index, updated_round)

    {:noreply, assign(socket, rounds: updated_rounds)}
  end

  def handle_event("add_question", %{"round" => r_index_str}, socket) do
    r_index = String.to_integer(r_index_str)
    rounds = socket.assigns.rounds
    round = Enum.at(rounds, r_index)

    new_question = %{
      "content" => "",
      "options" => ["", "", "", ""],
      "correct_answer" => 0,
      "points" => 10,
      "image_url" => "",
      "position" => length(round["questions"] || []) + 1
    }

    updated_round = Map.update(round, "questions", [new_question], &(&1 ++ [new_question]))
    updated_rounds = List.replace_at(rounds, r_index, updated_round)

    {:noreply, assign(socket, rounds: updated_rounds)}
  end

  def handle_event(
        "delete_question",
        %{"round" => r_index_str, "question" => q_index_str},
        socket
      ) do
    r_index = String.to_integer(r_index_str)
    q_index = String.to_integer(q_index_str)
    rounds = socket.assigns.rounds
    round = Enum.at(rounds, r_index)

    updated_questions = List.delete_at(round["questions"] || [], q_index)
    updated_round = Map.put(round, "questions", updated_questions)
    updated_rounds = List.replace_at(rounds, r_index, updated_round)

    {:noreply, assign(socket, rounds: updated_rounds)}
  end

  def handle_event(
        "update_question_content",
        %{"round" => r_index_str, "question" => q_index_str, "value" => value},
        socket
      ) do
    {:noreply, update_question(socket, r_index_str, q_index_str, "content", value)}
  end

  def handle_event(
        "update_question_field",
        %{"round" => r_index_str, "question" => q_index_str, "field" => field, "value" => value},
        socket
      ) do
    value = if field == "points", do: parse_integer(value), else: value
    {:noreply, update_question(socket, r_index_str, q_index_str, field, value)}
  end

  def handle_event(
        "update_option",
        %{
          "round" => r_index_str,
          "question" => q_index_str,
          "option" => o_index_str,
          "value" => value
        },
        socket
      ) do
    r_index = String.to_integer(r_index_str)
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)

    rounds = socket.assigns.rounds
    round = Enum.at(rounds, r_index)
    question = Enum.at(round["questions"], q_index)

    updated_options = List.replace_at(question["options"], o_index, value)
    updated_question = Map.put(question, "options", updated_options)
    updated_questions = List.replace_at(round["questions"], q_index, updated_question)
    updated_round = Map.put(round, "questions", updated_questions)
    updated_rounds = List.replace_at(rounds, r_index, updated_round)

    {:noreply, assign(socket, rounds: updated_rounds)}
  end

  def handle_event(
        "set_correct",
        %{"round" => r_index_str, "question" => q_index_str, "option" => o_index_str},
        socket
      ) do
    o_index = String.to_integer(o_index_str)
    {:noreply, update_question(socket, r_index_str, q_index_str, "correct_answer", o_index)}
  end

  def handle_event("save_all", _params, socket) do
    quiz_title = String.trim(socket.assigns.quiz_title)

    if quiz_title == "" do
      {:noreply, put_flash(socket, :error, "Quiz title is required")}
    else
      save_quiz(socket, socket.assigns.live_action, %{"title" => quiz_title})
    end
  end

  # ============================================
  # Helpers
  # ============================================

  defp update_question(socket, r_index_str, q_index_str, field, value) do
    r_index = String.to_integer(r_index_str)
    q_index = String.to_integer(q_index_str)

    rounds = socket.assigns.rounds
    round = Enum.at(rounds, r_index)
    question = Enum.at(round["questions"], q_index)

    updated_question = Map.put(question, field, value)
    updated_questions = List.replace_at(round["questions"], q_index, updated_question)
    updated_round = Map.put(round, "questions", updated_questions)
    updated_rounds = List.replace_at(rounds, r_index, updated_round)

    assign(socket, rounds: updated_rounds)
  end

  defp parse_integer(nil), do: nil
  defp parse_integer(""), do: nil

  defp parse_integer(value) when is_binary(value) do
    case Integer.parse(value) do
      {int, _} -> int
      :error -> nil
    end
  end

  defp parse_integer(value) when is_integer(value), do: value

  defp save_quiz(socket, :new, quiz_params) do
    case Quizzes.create_quiz(socket.assigns.current_scope, quiz_params) do
      {:ok, quiz} ->
        case save_rounds(socket.assigns.rounds, quiz.id) do
          :ok ->
            {:noreply,
             socket
             |> put_flash(:info, "Quiz created successfully!")
             |> push_navigate(
               to: return_path(socket.assigns.current_scope, socket.assigns.return_to, quiz)
             )}

          {:error, reason} ->
            Quizzes.delete_quiz(socket.assigns.current_scope, quiz)
            {:noreply, put_flash(socket, :error, "Failed to save rounds: #{reason}")}
        end

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to create quiz")}
    end
  end

  defp save_quiz(socket, :edit, quiz_params) do
    case Quizzes.update_quiz(socket.assigns.current_scope, socket.assigns.quiz, quiz_params) do
      {:ok, quiz} ->
        # Delete existing rounds and recreate (simplest approach for now)
        Enum.each(socket.assigns.quiz.rounds, &Quizzes.delete_round/1)

        case save_rounds(socket.assigns.rounds, quiz.id) do
          :ok ->
            {:noreply,
             socket
             |> put_flash(:info, "Quiz updated successfully!")
             |> push_navigate(
               to: return_path(socket.assigns.current_scope, socket.assigns.return_to, quiz)
             )}

          {:error, reason} ->
            {:noreply, put_flash(socket, :error, "Failed to save rounds: #{reason}")}
        end

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to update quiz")}
    end
  end

  defp save_rounds(rounds, quiz_id) do
    rounds
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {round, position}, _acc ->
      round_attrs = %{
        "name" => round["name"],
        "type" => round["type"],
        "time_per_question" => round["time_per_question"],
        "position" => position,
        "quiz_id" => quiz_id
      }

      case Quizzes.create_round(round_attrs) do
        {:ok, saved_round} ->
          case save_questions(round["questions"] || [], saved_round.id) do
            :ok -> {:cont, :ok}
            {:error, reason} -> {:halt, {:error, reason}}
          end

        {:error, _changeset} ->
          {:halt, {:error, "Failed to create round"}}
      end
    end)
  end

  defp save_questions(questions, round_id) do
    questions
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {question, position}, _acc ->
      attrs = %{
        "content" => String.trim(question["content"] || ""),
        "options" => Enum.map(question["options"] || [], &String.trim/1),
        "correct_answer" => question["correct_answer"] || 0,
        "position" => position,
        "points" => question["points"] || 10,
        "image_url" =>
          if(String.trim(question["image_url"] || "") == "", do: nil, else: question["image_url"]),
        "round_id" => round_id
      }

      case Quizzes.create_question(attrs) do
        {:ok, _question} -> {:cont, :ok}
        {:error, _changeset} -> {:halt, {:error, "Failed to create question"}}
      end
    end)
  end

  defp return_path(_scope, "index", _quiz), do: ~p"/quizzes"
  defp return_path(_scope, "show", quiz), do: ~p"/quizzes/#{quiz}"
end
