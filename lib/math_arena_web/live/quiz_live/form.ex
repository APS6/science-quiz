defmodule ScienceQuizWeb.QuizLive.Form do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes
  alias ScienceQuiz.Quizzes.Quiz
  alias ScienceQuiz.Quizzes.Question

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Create your quiz and add questions below.</:subtitle>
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

        <%!-- Questions Section --%>
        <div>
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-xl font-semibold">Questions</h2>
            <.button type="button" phx-click="add_question" variant="primary">
              <.icon name="hero-plus" class="w-4 h-4" /> Add Question
            </.button>
          </div>

          <%= if @questions == [] do %>
            <div class="text-center py-12 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300">
              <.icon name="hero-question-mark-circle" class="mx-auto h-12 w-12 text-gray-400" />
              <p class="mt-2 text-sm text-gray-600">
                No questions yet. Click "Add Question" to get started.
              </p>
            </div>
          <% else %>
            <div class="space-y-4">
              <%= for {question, index} <- Enum.with_index(@questions) do %>
                <div class="border rounded-lg p-6 bg-white shadow-sm">
                  <div class="flex items-start justify-between mb-4">
                    <h3 class="text-lg font-medium">Question {index + 1}</h3>
                    <div class="flex gap-2">
                      <%= if index > 0 do %>
                        <button
                          type="button"
                          phx-click="move_question_up"
                          phx-value-index={index}
                          class="text-gray-400 hover:text-gray-600"
                          title="Move up"
                        >
                          <.icon name="hero-arrow-up" class="w-5 h-5" />
                        </button>
                      <% end %>
                      <%= if index < length(@questions) - 1 do %>
                        <button
                          type="button"
                          phx-click="move_question_down"
                          phx-value-index={index}
                          class="text-gray-400 hover:text-gray-600"
                          title="Move down"
                        >
                          <.icon name="hero-arrow-down" class="w-5 h-5" />
                        </button>
                      <% end %>
                      <button
                        type="button"
                        phx-click="delete_question"
                        phx-value-index={index}
                        class="text-red-400 hover:text-red-600"
                        title="Delete"
                        data-confirm="Are you sure you want to delete this question?"
                      >
                        <.icon name="hero-trash" class="w-5 h-5" />
                      </button>
                    </div>
                  </div>

                  <div class="space-y-4">
                    <.input
                      type="textarea"
                      name={"question_content_#{index}"}
                      id={"question_content_#{index}"}
                      value={question["content"] || ""}
                      label="Question"
                      placeholder="Enter your question"
                      phx-debounce="300"
                      phx-blur="update_question_field"
                      phx-value-index={index}
                      phx-value-field="content"
                    />

                    <div>
                      <label class="block text-sm font-semibold leading-6 text-zinc-900 mb-2">
                        Answer Options
                      </label>
                      <div class="space-y-2">
                        <%= for {option, opt_index} <- Enum.with_index(question["options"] || []) do %>
                          <div class="flex gap-2 items-center">
                            <input
                              type="radio"
                              id={"question_#{index}_correct_#{opt_index}"}
                              name={"question_#{index}_correct"}
                              checked={question["correct_answer"] == opt_index}
                              phx-click="set_correct_answer"
                              phx-value-index={index}
                              phx-value-option={opt_index}
                              class="h-4 w-4 text-blue-600 focus:ring-blue-500"
                            />
                            <input
                              type="text"
                              id={"question_#{index}_option_#{opt_index}"}
                              name={"question_#{index}_option_#{opt_index}"}
                              value={option}
                              phx-blur="update_option"
                              phx-value-index={index}
                              phx-value-option={opt_index}
                              placeholder={"Option #{opt_index + 1}"}
                              class="block w-full rounded-lg border-zinc-300 py-[7px] px-[11px] text-zinc-900 focus:border-zinc-400 focus:outline-none focus:ring-4 focus:ring-zinc-800/5 sm:text-sm sm:leading-6"
                            />
                            <%= if length(question["options"] || []) > 2 do %>
                              <button
                                type="button"
                                phx-click="remove_option"
                                phx-value-index={index}
                                phx-value-option={opt_index}
                                class="text-red-400 hover:text-red-600"
                              >
                                <.icon name="hero-x-mark" class="w-5 h-5" />
                              </button>
                            <% end %>
                          </div>
                        <% end %>
                      </div>
                      <button
                        type="button"
                        phx-click="add_option"
                        phx-value-index={index}
                        class="mt-2 text-sm text-blue-600 hover:text-blue-800"
                      >
                        + Add Option
                      </button>
                    </div>

                    <div class="grid grid-cols-3 gap-4">
                      <.input
                        type="number"
                        id={"question_points_#{index}"}
                        name={"question_points_#{index}"}
                        value={question["points"] || 10}
                        label="Points"
                        placeholder="10"
                        min="1"
                        phx-debounce="300"
                        phx-blur="update_question_field"
                        phx-value-index={index}
                        phx-value-field="points"
                      />
                      <.input
                        type="number"
                        id={"question_time_#{index}"}
                        name={"question_time_#{index}"}
                        value={question["time"] || 60}
                        label="Time (seconds)"
                        placeholder="30"
                        min="1"
                        phx-debounce="300"
                        phx-blur="update_question_field"
                        phx-value-index={index}
                        phx-value-field="time"
                      />
                      <.input
                        type="text"
                        id={"question_image_url_#{index}"}
                        name={"question_image_url_#{index}"}
                        value={question["image_url"] || ""}
                        label="Image URL (optional)"
                        placeholder="https://..."
                        phx-debounce="300"
                        phx-blur="update_question_field"
                        phx-value-index={index}
                        phx-value-field="image_url"
                      />
                    </div>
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
    quiz = Quizzes.get_quiz_with_questions!(socket.assigns.current_scope, id)
    questions = Enum.map(quiz.questions, &question_to_map/1)

    socket
    |> assign(:page_title, "Edit Quiz")
    |> assign(:quiz, quiz)
    |> assign(:quiz_title, quiz.title)
    |> assign(:questions, questions)
    |> assign(:original_question_ids, Enum.map(quiz.questions, & &1.id))
  end

  defp apply_action(socket, :new, _params) do
    quiz = %Quiz{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Quiz")
    |> assign(:quiz, quiz)
    |> assign(:quiz_title, "")
    |> assign(:questions, [])
    |> assign(:original_question_ids, [])
  end

  defp question_to_map(%Question{} = question) do
    %{
      "id" => question.id,
      "content" => question.content || "",
      "options" => question.options || ["", ""],
      "correct_answer" => question.correct_answer || 0,
      "points" => question.points || 10,
      "time" => question.time || 60,
      "image_url" => question.image_url || "",
      "position" => question.position
    }
  end

  @impl true
  def handle_event("update_title", %{"value" => title}, socket) do
    {:noreply, assign(socket, quiz_title: title)}
  end

  def handle_event("add_question", _params, socket) do
    new_question = %{
      "content" => "",
      "options" => ["", ""],
      "correct_answer" => 0,
      "points" => 10,
      "time" => 60,
      "image_url" => "",
      "position" => length(socket.assigns.questions) + 1
    }

    {:noreply, assign(socket, questions: socket.assigns.questions ++ [new_question])}
  end

  def handle_event("delete_question", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)
    questions = List.delete_at(socket.assigns.questions, index)

    {:noreply, assign(socket, questions: questions)}
  end

  def handle_event("move_question_up", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)

    if index > 0 do
      questions =
        socket.assigns.questions
        |> List.pop_at(index)
        |> then(fn {question, rest} -> List.insert_at(rest, index - 1, question) end)

      {:noreply, assign(socket, questions: questions)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("move_question_down", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)

    if index < length(socket.assigns.questions) - 1 do
      questions =
        socket.assigns.questions
        |> List.pop_at(index)
        |> then(fn {question, rest} -> List.insert_at(rest, index + 1, question) end)

      {:noreply, assign(socket, questions: questions)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("add_option", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)

    updated_question = Map.update(question, "options", [""], fn opts -> opts ++ [""] end)
    updated_questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, questions: updated_questions)}
  end

  def handle_event("remove_option", %{"index" => q_index_str, "option" => o_index_str}, socket) do
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)
    questions = socket.assigns.questions
    question = Enum.at(questions, q_index)

    # Don't allow removing if we only have 2 options
    if length(question["options"]) <= 2 do
      {:noreply, socket}
    else
      updated_options = List.delete_at(question["options"], o_index)

      # Adjust correct_answer if needed
      correct_answer =
        cond do
          question["correct_answer"] == o_index -> 0
          question["correct_answer"] > o_index -> question["correct_answer"] - 1
          true -> question["correct_answer"]
        end

      updated_question =
        question
        |> Map.put("options", updated_options)
        |> Map.put("correct_answer", correct_answer)

      updated_questions = List.replace_at(questions, q_index, updated_question)

      {:noreply, assign(socket, questions: updated_questions)}
    end
  end

  def handle_event(
        "update_option",
        %{"index" => q_index_str, "option" => o_index_str, "value" => value},
        socket
      ) do
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)
    questions = socket.assigns.questions
    question = Enum.at(questions, q_index)

    updated_options = List.replace_at(question["options"], o_index, value)
    updated_question = Map.put(question, "options", updated_options)
    updated_questions = List.replace_at(questions, q_index, updated_question)

    {:noreply, assign(socket, questions: updated_questions)}
  end

  def handle_event(
        "set_correct_answer",
        %{"index" => q_index_str, "option" => o_index_str},
        socket
      ) do
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)
    questions = socket.assigns.questions

    updated_question =
      questions
      |> Enum.at(q_index)
      |> Map.put("correct_answer", o_index)

    updated_questions = List.replace_at(questions, q_index, updated_question)

    {:noreply, assign(socket, questions: updated_questions)}
  end

  def handle_event(
        "update_question_field",
        %{"index" => index_str, "field" => field, "value" => value},
        socket
      ) do
    index = String.to_integer(index_str)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)

    value =
      case field do
        "points" -> parse_integer(value)
        "time" -> parse_integer(value)
        _ -> value
      end

    updated_question = Map.put(question, field, value)
    updated_questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, questions: updated_questions)}
  end

  def handle_event("save_all", _params, socket) do
    quiz_title = String.trim(socket.assigns.quiz_title)

    # Validate quiz has a title
    if quiz_title == "" do
      {:noreply, put_flash(socket, :error, "Quiz title is required")}
    else
      save_quiz_and_questions(socket, socket.assigns.live_action, %{"title" => quiz_title})
    end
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

  defp save_quiz_and_questions(socket, :new, quiz_params) do
    case Quizzes.create_quiz(socket.assigns.current_scope, quiz_params) do
      {:ok, quiz} ->
        # Now create all questions for this quiz
        case save_questions(socket.assigns.questions, quiz.id) do
          :ok ->
            {:noreply,
             socket
             |> put_flash(
               :info,
               "Quiz created successfully with #{length(socket.assigns.questions)} question(s)"
             )
             |> push_navigate(
               to: return_path(socket.assigns.current_scope, socket.assigns.return_to, quiz)
             )}

          {:error, reason} ->
            # Rollback: delete the quiz
            Quizzes.delete_quiz(socket.assigns.current_scope, quiz)
            {:noreply, put_flash(socket, :error, "Failed to create questions: #{reason}")}
        end

      {:error, %Ecto.Changeset{} = changeset} ->
        errors = format_changeset_errors(changeset)
        {:noreply, put_flash(socket, :error, "Failed to create quiz: #{errors}")}
    end
  end

  defp save_quiz_and_questions(socket, :edit, quiz_params) do
    case Quizzes.update_quiz(socket.assigns.current_scope, socket.assigns.quiz, quiz_params) do
      {:ok, quiz} ->
        # Delete removed questions, update existing, create new
        case update_questions(
               socket.assigns.questions,
               socket.assigns.original_question_ids,
               quiz.id
             ) do
          :ok ->
            {:noreply,
             socket
             |> put_flash(:info, "Quiz updated successfully")
             |> push_navigate(
               to: return_path(socket.assigns.current_scope, socket.assigns.return_to, quiz)
             )}

          {:error, reason} ->
            {:noreply, put_flash(socket, :error, "Failed to update questions: #{reason}")}
        end

      {:error, %Ecto.Changeset{} = changeset} ->
        errors = format_changeset_errors(changeset)
        {:noreply, put_flash(socket, :error, "Failed to update quiz: #{errors}")}
    end
  end

  defp save_questions(questions, quiz_id) do
    questions
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {question, position}, _acc ->
      attrs = prepare_question_attrs(question, quiz_id, position)

      case Quizzes.create_question(attrs) do
        {:ok, _question} -> {:cont, :ok}
        {:error, changeset} -> {:halt, {:error, format_changeset_errors(changeset)}}
      end
    end)
  end

  defp update_questions(questions, original_ids, quiz_id) do
    # Get IDs of questions we're keeping
    keeping_ids = questions |> Enum.map(& &1["id"]) |> Enum.filter(& &1)

    # Delete questions that were removed
    deleted_ids = original_ids -- keeping_ids

    Enum.each(deleted_ids, fn id ->
      case Quizzes.get_question(id) do
        nil -> :ok
        question -> Quizzes.delete_question(question)
      end
    end)

    # Update or create questions
    questions
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {question, position}, _acc ->
      attrs = prepare_question_attrs(question, quiz_id, position)

      result =
        if question["id"] do
          # Update existing
          case Quizzes.get_question(question["id"]) do
            nil -> {:error, "Question not found"}
            existing -> Quizzes.update_question(existing, attrs)
          end
        else
          # Create new
          Quizzes.create_question(attrs)
        end

      case result do
        {:ok, _question} -> {:cont, :ok}
        {:error, changeset} -> {:halt, {:error, format_changeset_errors(changeset)}}
      end
    end)
  end

  defp prepare_question_attrs(question, quiz_id, position) do
    %{
      "content" => String.trim(question["content"] || ""),
      "options" => Enum.map(question["options"] || [], &String.trim/1),
      "correct_answer" => question["correct_answer"] || 0,
      "position" => position,
      "points" => question["points"] || 10,
      "time" => question["time"] || 60,
      "image_url" =>
        if(String.trim(question["image_url"] || "") == "", do: nil, else: question["image_url"]),
      "quiz_id" => quiz_id
    }
  end

  defp format_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
    |> Enum.map(fn {field, errors} -> "#{field}: #{Enum.join(errors, ", ")}" end)
    |> Enum.join("; ")
  end

  defp return_path(_scope, "index", _quiz), do: ~p"/quizzes"
  defp return_path(_scope, "show", quiz), do: ~p"/quizzes/#{quiz}"
end
