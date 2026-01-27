defmodule ScienceQuizWeb.FeudLive.Form do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Feuds

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Create your feud game and add questions with answers below.</:subtitle>
      </.header>

      <div class="space-y-8">
        <%!-- Feud Title Section --%>
        <div class="bg-white shadow rounded-lg p-6">
          <label class="block text-sm font-semibold leading-6 text-zinc-900">
            Feud Title
          </label>
          <input
            type="text"
            id="feud_title"
            name="feud_title"
            value={@feud_title}
            placeholder="Enter feud title"
            phx-debounce="300"
            phx-blur="update_title"
            class="mt-2 block w-full rounded-lg border-zinc-300 py-[7px] px-[11px] text-zinc-900 focus:border-zinc-400 focus:outline-none focus:ring-4 focus:ring-zinc-800/5 sm:text-sm sm:leading-6"
          />
          <%= if @feud_title == "" do %>
            <p class="mt-2 text-sm text-red-600">Title is required</p>
          <% end %>
        </div>

        <%!-- Questions Section --%>
        <div>
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-xl font-semibold">Questions</h2>
            <.button
              type="button"
              phx-click="add_question"
              variant="primary"
              disabled={length(@questions) >= 4}
            >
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
                        Answers (with points)
                      </label>
                      <div class="space-y-2">
                        <%= for {answer, ans_index} <- Enum.with_index(question["answers"] || []) do %>
                          <div class="flex gap-2 items-center">
                            <span class="text-sm text-gray-500 w-6">{ans_index + 1}.</span>
                            <input
                              type="text"
                              id={"question_#{index}_answer_#{ans_index}"}
                              value={answer["text"] || ""}
                              phx-debounce="300"
                              phx-blur="update_answer_text"
                              phx-value-index={index}
                              phx-value-answer={ans_index}
                              placeholder={"Answer #{ans_index + 1}"}
                              class="block flex-1 rounded-lg border-zinc-300 py-[7px] px-[11px] text-zinc-900 focus:border-zinc-400 focus:outline-none focus:ring-4 focus:ring-zinc-800/5 sm:text-sm sm:leading-6"
                            />
                            <input
                              type="number"
                              id={"question_#{index}_points_#{ans_index}"}
                              value={answer["points"] || 0}
                              phx-debounce="300"
                              phx-blur="update_answer_points"
                              phx-value-index={index}
                              phx-value-answer={ans_index}
                              placeholder="Points"
                              min="0"
                              class="block w-24 rounded-lg border-zinc-300 py-[7px] px-[11px] text-zinc-900 focus:border-zinc-400 focus:outline-none focus:ring-4 focus:ring-zinc-800/5 sm:text-sm sm:leading-6 [appearance:textfield] [&::-webkit-outer-spin-button]:appearance-none [&::-webkit-inner-spin-button]:appearance-none"
                            />
                            <%= if length(question["answers"] || []) > 1 do %>
                              <button
                                type="button"
                                phx-click="remove_answer"
                                phx-value-index={index}
                                phx-value-answer={ans_index}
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
                        phx-click="add_answer"
                        phx-value-index={index}
                        class="mt-2 text-sm text-blue-600 hover:text-blue-800"
                      >
                        + Add Answer
                      </button>
                    </div>
                  </div>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <%!-- Save Button --%>
        <div class="flex gap-4">
          <.button
            type="button"
            phx-click="save"
            variant="primary"
            disabled={@feud_title == "" || @questions == []}
          >
            Save Feud
          </.button>
          <.link navigate={~p"/feuds"} class="text-sm font-semibold leading-6 text-zinc-900">
            Cancel
          </.link>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    feud_id = params["id"]

    {feud, feud_title, questions} =
      if feud_id do
        feud = Feuds.get_feud_with_questions!(socket.assigns.current_scope, feud_id)
        questions = serialize_questions(feud.questions)
        {feud, feud.title, questions}
      else
        {nil, "", []}
      end

    {:ok,
     socket
     |> assign(:page_title, if(feud_id, do: "Edit Feud", else: "New Feud"))
     |> assign(:feud, feud)
     |> assign(:feud_title, feud_title)
     |> assign(:questions, questions)}
  end

  @impl true
  def handle_event("update_title", %{"value" => title}, socket) do
    {:noreply, assign(socket, :feud_title, title)}
  end

  def handle_event("add_question", _params, socket) do
    new_question = %{
      "content" => "",
      "answers" => [%{"text" => "", "points" => 0}]
    }

    {:noreply, assign(socket, :questions, socket.assigns.questions ++ [new_question])}
  end

  def handle_event("delete_question", %{"index" => index}, socket) do
    index = String.to_integer(index)
    questions = List.delete_at(socket.assigns.questions, index)
    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event("move_question_up", %{"index" => index}, socket) do
    index = String.to_integer(index)

    if index > 0 do
      questions = socket.assigns.questions
      {question, questions} = List.pop_at(questions, index)
      questions = List.insert_at(questions, index - 1, question)
      {:noreply, assign(socket, :questions, questions)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("move_question_down", %{"index" => index}, socket) do
    index = String.to_integer(index)
    questions = socket.assigns.questions

    if index < length(questions) - 1 do
      {question, questions} = List.pop_at(questions, index)
      questions = List.insert_at(questions, index + 1, question)
      {:noreply, assign(socket, :questions, questions)}
    else
      {:noreply, socket}
    end
  end

  def handle_event(
        "update_question_field",
        %{"index" => index, "field" => field, "value" => value},
        socket
      ) do
    index = String.to_integer(index)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)
    updated_question = Map.put(question, field, value)
    questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event("add_answer", %{"index" => index}, socket) do
    index = String.to_integer(index)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)
    answers = question["answers"] || []
    updated_answers = answers ++ [%{"text" => "", "points" => 0}]
    updated_question = Map.put(question, "answers", updated_answers)
    questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event("remove_answer", %{"index" => index, "answer" => answer_index}, socket) do
    index = String.to_integer(index)
    answer_index = String.to_integer(answer_index)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)
    answers = List.delete_at(question["answers"] || [], answer_index)
    updated_question = Map.put(question, "answers", answers)
    questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event(
        "update_answer_text",
        %{"index" => index, "answer" => answer_index, "value" => value},
        socket
      ) do
    index = String.to_integer(index)
    answer_index = String.to_integer(answer_index)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)
    answers = question["answers"] || []
    answer = Enum.at(answers, answer_index)

    updated_answer = Map.put(answer, "text", value)
    updated_answers = List.replace_at(answers, answer_index, updated_answer)
    updated_question = Map.put(question, "answers", updated_answers)
    questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event(
        "update_answer_points",
        %{"index" => index, "answer" => answer_index, "value" => value},
        socket
      ) do
    index = String.to_integer(index)
    answer_index = String.to_integer(answer_index)
    questions = socket.assigns.questions
    question = Enum.at(questions, index)
    answers = question["answers"] || []
    answer = Enum.at(answers, answer_index)

    points =
      case Integer.parse(value) do
        {num, _} -> num
        :error -> 0
      end

    updated_answer = Map.put(answer, "points", points)
    updated_answers = List.replace_at(answers, answer_index, updated_answer)
    updated_question = Map.put(question, "answers", updated_answers)
    questions = List.replace_at(questions, index, updated_question)

    {:noreply, assign(socket, :questions, questions)}
  end

  def handle_event("save", _params, socket) do
    # Validate before saving
    validation_errors = validate_feud(socket)

    if validation_errors == [] do
      case save_feud(socket) do
        {:ok, feud} ->
          {:noreply,
           socket
           |> put_flash(:info, "Feud saved successfully")
           |> push_navigate(to: ~p"/feuds/#{feud}")}

        {:error, error} ->
          error_msg = format_error(error)
          {:noreply, put_flash(socket, :error, error_msg)}
      end
    else
      {:noreply, put_flash(socket, :error, Enum.join(validation_errors, ", "))}
    end
  end

  defp validate_feud(socket) do
    errors = []

    errors =
      if socket.assigns.feud_title == "" or String.length(socket.assigns.feud_title) < 3 do
        ["Title must be at least 3 characters" | errors]
      else
        errors
      end

    errors =
      if socket.assigns.questions == [] do
        ["At least one question is required" | errors]
      else
        errors
      end

    errors =
      if length(socket.assigns.questions) > 4 do
        ["Maximum 4 questions allowed (for x1, x1, x2, x3 multipliers)" | errors]
      else
        errors
      end

    errors =
      Enum.reduce(Enum.with_index(socket.assigns.questions), errors, fn {question, idx}, acc ->
        content = question["content"] || ""

        acc =
          if String.length(content) < 3 do
            ["Question #{idx + 1}: Text must be at least 3 characters" | acc]
          else
            acc
          end

        answers = question["answers"] || []

        if answers == [] do
          ["Question #{idx + 1}: At least one answer is required" | acc]
        else
          Enum.reduce(Enum.with_index(answers), acc, fn {answer, ans_idx}, acc2 ->
            text = answer["text"] || ""

            if String.length(text) < 1 do
              ["Question #{idx + 1}, Answer #{ans_idx + 1}: Text is required" | acc2]
            else
              acc2
            end
          end)
        end
      end)

    Enum.reverse(errors)
  end

  defp format_error(error) do
    case error do
      %Ecto.Changeset{errors: errors} ->
        errors
        |> Enum.map(fn {field, {msg, _}} -> "#{field}: #{msg}" end)
        |> Enum.join(", ")

      _ ->
        "Failed to save feud. Please check all fields."
    end
  end

  defp save_feud(socket) do
    feud_attrs = %{title: socket.assigns.feud_title}

    feud_result =
      if socket.assigns.feud do
        Feuds.update_feud(socket.assigns.current_scope, socket.assigns.feud, feud_attrs)
      else
        Feuds.create_feud(socket.assigns.current_scope, feud_attrs)
      end

    case feud_result do
      {:ok, feud} ->
        # Delete existing questions if updating
        if socket.assigns.feud do
          existing_questions = Feuds.list_questions_for_feud(feud.id)
          Enum.each(existing_questions, &Feuds.delete_feud_question/1)
        end

        # Create new questions and answers
        result =
          Enum.with_index(socket.assigns.questions, 1)
          |> Enum.reduce_while({:ok, feud}, fn {question, position}, {:ok, feud} ->
            case Feuds.create_feud_question(%{
                   text: question["content"],
                   position: position,
                   feud_id: feud.id
                 }) do
              {:ok, feud_question} ->
                answer_result =
                  Enum.with_index(question["answers"] || [], 1)
                  |> Enum.reduce_while(:ok, fn {answer, ans_position}, :ok ->
                    case Feuds.create_feud_answer(%{
                           text: answer["text"],
                           points: answer["points"] || 0,
                           position: ans_position,
                           feud_question_id: feud_question.id
                         }) do
                      {:ok, _} -> {:cont, :ok}
                      {:error, changeset} -> {:halt, {:error, changeset}}
                    end
                  end)

                case answer_result do
                  :ok -> {:cont, {:ok, feud}}
                  error -> {:halt, error}
                end

              {:error, changeset} ->
                {:halt, {:error, changeset}}
            end
          end)

        result

      error ->
        error
    end
  end

  defp serialize_questions(questions) do
    Enum.map(questions, fn question ->
      %{
        "content" => question.text,
        "answers" =>
          Enum.map(question.answers, fn answer ->
            %{"text" => answer.text, "points" => answer.points}
          end)
      }
    end)
  end
end
