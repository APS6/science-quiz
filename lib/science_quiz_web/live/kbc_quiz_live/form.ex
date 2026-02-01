defmodule ScienceQuizWeb.KbcQuizLive.Form do
  @moduledoc """
  LiveView for creating and editing KBC solo quizzes with inline question editing.
  """
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Quizzes
  alias ScienceQuiz.Quizzes.SoloQuestion

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>KBC Solo Quiz</:subtitle>
        <:actions>
          <.button navigate={@return_to}>
            <.icon name="hero-x-mark" /> Cancel
          </.button>
        </:actions>
      </.header>

      <div class="mt-8 space-y-6">
        <%!-- Quiz Title --%>
        <div class="bg-white shadow rounded-lg p-6">
          <label class="block text-sm font-medium text-gray-700 mb-2">Quiz Title</label>
          <input
            type="text"
            value={@title}
            phx-blur="update_title"
            phx-keyup="update_title"
            class="w-full rounded-lg border-gray-300 text-lg font-semibold"
            placeholder="Enter quiz title..."
          />
        </div>

        <%!-- Questions --%>
        <div class="bg-white shadow rounded-lg p-6">
          <div class="flex items-center justify-between mb-4">
            <h3 class="text-lg font-semibold">Questions</h3>
            <.button phx-click="add_question">
              <.icon name="hero-plus" /> Add Question
            </.button>
          </div>

          <%= if @questions == [] do %>
            <div class="text-center py-8 bg-gray-50 rounded border-2 border-dashed border-gray-300">
              <p class="text-sm text-gray-600">
                No questions yet. Click "Add Question" to get started.
              </p>
            </div>
          <% else %>
            <div class="space-y-6">
              <%= for {question, q_index} <- Enum.with_index(@questions) do %>
                <div class="border rounded-lg p-4 bg-gray-50">
                  <div class="flex items-center justify-between mb-3">
                    <span class="inline-flex items-center justify-center w-8 h-8 bg-indigo-600 text-white rounded-full font-semibold text-sm">
                      {q_index + 1}
                    </span>
                    <div class="flex items-center gap-4">
                      <div class="flex items-center gap-2">
                        <label class="text-sm text-gray-600">Time:</label>
                        <input
                          type="number"
                          value={question["time"]}
                          phx-blur="update_question_field"
                          phx-value-index={q_index}
                          phx-value-field="time"
                          class="w-16 rounded-lg border-gray-300 text-sm text-center [appearance:textfield] [&::-webkit-outer-spin-button]:appearance-none [&::-webkit-inner-spin-button]:appearance-none"
                          min="5"
                        />
                        <span class="text-sm text-gray-500">sec</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <label class="text-sm text-gray-600">Points:</label>
                        <input
                          type="number"
                          value={question["points"]}
                          phx-blur="update_question_field"
                          phx-value-index={q_index}
                          phx-value-field="points"
                          class="w-16 rounded-lg border-gray-300 text-sm text-center [appearance:textfield] [&::-webkit-outer-spin-button]:appearance-none [&::-webkit-inner-spin-button]:appearance-none"
                          min="1"
                        />
                      </div>
                      <button
                        phx-click="remove_question"
                        phx-value-index={q_index}
                        class="text-red-500 hover:text-red-700"
                        title="Remove question"
                      >
                        <.icon name="hero-trash" class="h-5 w-5" />
                      </button>
                    </div>
                  </div>

                  <%!-- Question Content --%>
                  <textarea
                    phx-blur="update_question_field"
                    phx-value-index={q_index}
                    phx-value-field="content"
                    class="w-full rounded-lg border-gray-300 text-sm mb-3"
                    rows="2"
                    placeholder="Enter question..."
                  >{question["content"]}</textarea>

                  <%!-- Image URL --%>
                  <div class="mb-3">
                    <input
                      type="text"
                      value={question["image_url"] || ""}
                      phx-blur="update_question_field"
                      phx-value-index={q_index}
                      phx-value-field="image_url"
                      class="w-full rounded-lg border-gray-300 text-sm"
                      placeholder="Image URL (optional)"
                    />
                  </div>

                  <%!-- Options --%>
                  <div class="space-y-2">
                    <%= for {option, o_index} <- Enum.with_index(question["options"] || []) do %>
                      <div class="flex items-center gap-2">
                        <button
                          phx-click="set_correct_answer"
                          phx-value-q-index={q_index}
                          phx-value-o-index={o_index}
                          class={"w-8 h-8 rounded-full flex items-center justify-center text-sm font-bold transition-colors #{if question["correct_answer"] == o_index, do: "bg-green-500 text-white", else: "bg-gray-200 text-gray-600 hover:bg-gray-300"}"}
                          title={
                            if question["correct_answer"] == o_index,
                              do: "Correct answer",
                              else: "Mark as correct"
                          }
                        >
                          {String.at("ABCDEFGHIJ", o_index)}
                        </button>
                        <input
                          type="text"
                          value={option}
                          phx-blur="update_option"
                          phx-value-q-index={q_index}
                          phx-value-o-index={o_index}
                          class="flex-1 rounded-lg border-gray-300 text-sm"
                          placeholder={"Option #{String.at("ABCDEFGHIJ", o_index)}"}
                        />
                        <%= if length(question["options"] || []) > 2 do %>
                          <button
                            phx-click="remove_option"
                            phx-value-q-index={q_index}
                            phx-value-o-index={o_index}
                            class="text-gray-400 hover:text-red-500"
                            title="Remove option"
                          >
                            <.icon name="hero-x-mark" class="h-4 w-4" />
                          </button>
                        <% end %>
                      </div>
                    <% end %>
                    <%= if length(question["options"] || []) < 6 do %>
                      <button
                        phx-click="add_option"
                        phx-value-index={q_index}
                        class="text-sm text-indigo-600 hover:text-indigo-800"
                      >
                        + Add option
                      </button>
                    <% end %>
                  </div>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <%!-- Save Button --%>
        <div class="flex gap-4">
          <.button phx-click="save" variant="primary" phx-disable-with="Saving...">
            <.icon name="hero-check" /> Save Quiz
          </.button>
          <.button navigate={@return_to}>Cancel</.button>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    return_to = params["return_to"] || "/kbc"

    case params["id"] do
      nil ->
        # New quiz
        {:ok,
         socket
         |> assign(:page_title, "New KBC Quiz")
         |> assign(:quiz, nil)
         |> assign(:title, "")
         |> assign(:questions, [])
         |> assign(:return_to, return_to)}

      id ->
        # Edit existing quiz
        quiz =
          Quizzes.get_quiz!(socket.assigns.current_scope, id)
          |> ScienceQuiz.Repo.preload(:solo_questions)

        questions =
          quiz.solo_questions
          |> Enum.sort_by(& &1.position)
          |> Enum.map(&question_to_map/1)

        {:ok,
         socket
         |> assign(:page_title, "Edit: #{quiz.title}")
         |> assign(:quiz, quiz)
         |> assign(:title, quiz.title)
         |> assign(:questions, questions)
         |> assign(:return_to, return_to)}
    end
  end

  # ============================================
  # Event Handlers
  # ============================================

  @impl true
  def handle_event("update_title", %{"value" => value}, socket) do
    {:noreply, assign(socket, :title, value)}
  end

  def handle_event("add_question", _params, socket) do
    new_question = %{
      "content" => "",
      "options" => ["", "", "", ""],
      "correct_answer" => 0,
      "points" => 10,
      "time" => 30,
      "image_url" => "",
      "position" => length(socket.assigns.questions) + 1
    }

    {:noreply, assign(socket, :questions, socket.assigns.questions ++ [new_question])}
  end

  def handle_event("remove_question", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)
    questions = List.delete_at(socket.assigns.questions, index)
    # Reorder positions
    questions =
      Enum.with_index(questions, 1) |> Enum.map(fn {q, i} -> Map.put(q, "position", i) end)

    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event(
        "update_question_field",
        %{"index" => index_str, "field" => field, "value" => value},
        socket
      ) do
    index = String.to_integer(index_str)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)

    value = if field in ["time", "points"], do: String.to_integer(value), else: value
    updated_question = Map.put(question, field, value)
    updated_questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, updated_questions)}
  end

  def handle_event(
        "update_option",
        %{"q-index" => q_index_str, "o-index" => o_index_str, "value" => value},
        socket
      ) do
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)

    questions = socket.assigns.questions
    question = Enum.at(questions, q_index)
    options = List.replace_at(question["options"], o_index, value)
    updated_question = Map.put(question, "options", options)
    updated_questions = List.replace_at(questions, q_index, updated_question)

    {:noreply, assign(socket, :questions, updated_questions)}
  end

  def handle_event(
        "set_correct_answer",
        %{"q-index" => q_index_str, "o-index" => o_index_str},
        socket
      ) do
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)

    questions = socket.assigns.questions
    question = Enum.at(questions, q_index)
    updated_question = Map.put(question, "correct_answer", o_index)
    updated_questions = List.replace_at(questions, q_index, updated_question)

    {:noreply, assign(socket, :questions, updated_questions)}
  end

  def handle_event("add_option", %{"index" => index_str}, socket) do
    index = String.to_integer(index_str)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)
    options = (question["options"] || []) ++ [""]
    updated_question = Map.put(question, "options", options)
    updated_questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, updated_questions)}
  end

  def handle_event("remove_option", %{"q-index" => q_index_str, "o-index" => o_index_str}, socket) do
    q_index = String.to_integer(q_index_str)
    o_index = String.to_integer(o_index_str)

    questions = socket.assigns.questions
    question = Enum.at(questions, q_index)
    options = List.delete_at(question["options"], o_index)

    # Adjust correct_answer if needed
    correct_answer = question["correct_answer"]

    correct_answer =
      cond do
        o_index < correct_answer -> correct_answer - 1
        o_index == correct_answer -> 0
        true -> correct_answer
      end

    updated_question =
      question |> Map.put("options", options) |> Map.put("correct_answer", correct_answer)

    updated_questions = List.replace_at(questions, q_index, updated_question)

    {:noreply, assign(socket, :questions, updated_questions)}
  end

  def handle_event("save", _params, socket) do
    title = socket.assigns.title
    _questions = socket.assigns.questions

    if String.trim(title) == "" do
      {:noreply, put_flash(socket, :error, "Quiz title is required")}
    else
      case save_quiz(socket) do
        {:ok, quiz} ->
          {:noreply,
           socket
           |> put_flash(:info, "Quiz saved successfully")
           |> push_navigate(to: ~p"/kbc/#{quiz}")}

        {:error, %Ecto.Changeset{} = changeset} ->
          errors = format_changeset_errors(changeset)
          {:noreply, put_flash(socket, :error, "Failed to save: #{errors}")}

        {:error, reason} when is_binary(reason) ->
          {:noreply, put_flash(socket, :error, "Failed to save: #{reason}")}

        {:error, _reason} ->
          {:noreply, put_flash(socket, :error, "Failed to save quiz")}
      end
    end
  end

  defp format_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
    |> Enum.map(fn {field, errors} -> "#{field} #{Enum.join(errors, ", ")}" end)
    |> Enum.join("; ")
  end

  # ============================================
  # Helpers
  # ============================================

  defp save_quiz(socket) do
    scope = socket.assigns.current_scope
    title = socket.assigns.title
    questions_data = socket.assigns.questions

    case socket.assigns.quiz do
      nil ->
        # Create new quiz
        with {:ok, quiz} <- Quizzes.create_quiz(scope, %{title: title}),
             :ok <- save_questions(quiz.id, questions_data) do
          {:ok, quiz}
        end

      quiz ->
        # Update existing quiz
        with {:ok, updated_quiz} <- Quizzes.update_quiz(scope, quiz, %{title: title}),
             :ok <- delete_existing_questions(quiz.id),
             :ok <- save_questions(quiz.id, questions_data) do
          {:ok, updated_quiz}
        end
    end
  end

  defp save_questions(quiz_id, questions_data) do
    results =
      questions_data
      |> Enum.with_index(1)
      |> Enum.map(fn {q, position} ->
        Quizzes.create_solo_question(%{
          quiz_id: quiz_id,
          content: q["content"],
          options: q["options"],
          correct_answer: q["correct_answer"],
          points: q["points"] || 10,
          time: q["time"] || 30,
          image_url: q["image_url"],
          position: position
        })
      end)

    if Enum.all?(results, fn {status, _} -> status == :ok end) do
      :ok
    else
      {:error, "Failed to save some questions"}
    end
  end

  defp delete_existing_questions(quiz_id) do
    import Ecto.Query
    ScienceQuiz.Repo.delete_all(from q in SoloQuestion, where: q.quiz_id == ^quiz_id)
    :ok
  end

  defp question_to_map(%SoloQuestion{} = q) do
    %{
      "id" => q.id,
      "content" => q.content,
      "options" => q.options,
      "correct_answer" => q.correct_answer,
      "points" => q.points,
      "time" => q.time,
      "image_url" => q.image_url,
      "position" => q.position
    }
  end
end
