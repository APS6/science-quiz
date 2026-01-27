defmodule ScienceQuizWeb.FeudHostLive do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Feuds

  @impl true
  def render(assigns) do
    ~H"""
    <%= case @session.status do %>
      <% "waiting" -> %>
        <div class="min-h-screen w-full flex items-center justify-center bg-gradient-to-b from-[#a7dfbc] to-[#14533c]">
          <div class="text-center">
            <button
              class="px-12 py-5 text-2xl font-bold text-white bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] to-[#14533c] border-4 border-white rounded-lg shadow-lg hover:brightness-110 transition-all cursor-pointer"
              phx-click="start_feud"
            >
              Start the Feud!
            </button>
          </div>
        </div>
      <% "finished" -> %>
        <div class="min-h-screen w-full flex flex-col items-center justify-center gap-8 bg-gradient-to-b from-[#a7dfbc] to-[#14533c]">
          <h1 class="text-7xl font-bold text-white drop-shadow-[0_2px_4px_rgba(0,0,0,0.5)]">
            Final Score
          </h1>
          <div class="flex gap-16">
            <div class="text-center">
              <div class="text-2xl text-white/90 mb-3 font-semibold">Team 1</div>
              <div class="w-40 h-40 bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] to-[#14533c] border-4 border-white rounded-lg flex items-center justify-center shadow-lg">
                <span class="text-7xl font-bold text-white drop-shadow-[0_2px_4px_rgba(0,0,0,0.5)]">
                  {@session.team1_score}
                </span>
              </div>
            </div>
            <div class="text-center">
              <div class="text-2xl text-white/90 mb-3 font-semibold">Team 2</div>
              <div class="w-40 h-40 bg-gradient-to-b from-[#5cb88a] via-[#2d8a5e] to-[#14533c] border-4 border-white rounded-lg flex items-center justify-center shadow-lg">
                <span class="text-7xl font-bold text-white drop-shadow-[0_2px_4px_rgba(0,0,0,0.5)]">
                  {@session.team2_score}
                </span>
              </div>
            </div>
          </div>
        </div>
      <% "in_progress" -> %>
        <.svelte
          name="FeudHost"
          props={
            %{
              session: @session,
              feud: @feud,
              current_question: @current_question,
              strikes: @strikes,
              multiplier: ScienceQuiz.Feuds.get_multiplier(@session.current_position)
            }
          }
          socket={@socket}
        />
    <% end %>
    """
  end

  @impl true
  def mount(%{"id" => session_id}, _session, socket) do
    case Feuds.get_feud_session!(session_id) do
      feud_session ->
        feud = Feuds.get_feud_with_questions!(socket.assigns.current_scope, feud_session.feud_id)

        current_question = Enum.at(feud.questions, feud_session.current_position - 1)

        Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "feud_host:" <> session_id)

        {:ok,
         socket
         |> assign(:page_title, "Host: #{feud.title}")
         |> assign(:session, feud_session)
         |> assign(:feud, feud)
         |> assign(:current_question, current_question)
         |> assign(:strikes, 0)}
    end
  end

  @impl true
  def handle_event("start_feud", _params, socket) do
    case Feuds.start_feud_session(socket.assigns.session) do
      {:ok, updated_session} ->
        Phoenix.PubSub.broadcast(
          ScienceQuiz.PubSub,
          "feud_session:#{socket.assigns.session.id}",
          {:update_session, %{updated_session: updated_session, strikes: 0}}
        )

        {:noreply,
         socket
         |> assign(:session, updated_session)
         |> assign(:strikes, 0)}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to start feud")}
    end
  end

  def handle_event("reveal_answer", %{"answer_id" => answer_id, "points" => points}, socket) do
    case Feuds.reveal_answer(socket.assigns.session, answer_id, points) do
      {:ok, updated_session} ->
        Phoenix.PubSub.broadcast(
          ScienceQuiz.PubSub,
          "feud_session:#{socket.assigns.session.id}",
          {:answer_revealed, %{session: updated_session}}
        )

        {:noreply, assign(socket, :session, updated_session)}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to reveal answer")}
    end
  end

  def handle_event("award_points", %{"team" => team}, socket) do
    case Feuds.award_points(socket.assigns.session, team) do
      {:ok, updated_session} ->
        Phoenix.PubSub.broadcast(
          ScienceQuiz.PubSub,
          "feud_session:#{socket.assigns.session.id}",
          {:points_awarded, %{session: updated_session, team: team}}
        )

        {:noreply, assign(socket, :session, updated_session)}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to award points")}
    end
  end

  def handle_event("add_strike", _params, socket) do
    new_strikes = min(socket.assigns.strikes + 1, 3)

    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "feud_session:#{socket.assigns.session.id}",
      {:strikes_updated, %{strikes: new_strikes}}
    )

    {:noreply, assign(socket, :strikes, new_strikes)}
  end

  def handle_event("reset_strikes", _params, socket) do
    Phoenix.PubSub.broadcast(
      ScienceQuiz.PubSub,
      "feud_session:#{socket.assigns.session.id}",
      {:strikes_updated, %{strikes: 0}}
    )

    {:noreply, assign(socket, :strikes, 0)}
  end

  def handle_event("next_question", _params, socket) do
    if socket.assigns.session.current_position < length(socket.assigns.feud.questions) do
      case Feuds.advance_to_next_question(socket.assigns.session) do
        {:ok, updated_session} ->
          current_question =
            Enum.at(socket.assigns.feud.questions, updated_session.current_position - 1)

          Phoenix.PubSub.broadcast(
            ScienceQuiz.PubSub,
            "feud_session:#{socket.assigns.session.id}",
            {:new_question,
             %{session: updated_session, current_question: current_question, strikes: 0}}
          )

          {:noreply,
           socket
           |> assign(:session, updated_session)
           |> assign(:current_question, current_question)
           |> assign(:strikes, 0)}

        {:error, _changeset} ->
          {:noreply, put_flash(socket, :error, "Failed to advance question")}
      end
    else
      case Feuds.finish_feud_session(socket.assigns.session) do
        {:ok, updated_session} ->
          Phoenix.PubSub.broadcast(
            ScienceQuiz.PubSub,
            "feud_session:#{socket.assigns.session.id}",
            {:feud_finished, %{session: updated_session}}
          )

          {:noreply,
           socket
           |> assign(:session, updated_session)
           |> assign(:current_question, nil)}

        {:error, _changeset} ->
          {:noreply, put_flash(socket, :error, "Failed to finish feud")}
      end
    end
  end

  @impl true
  def handle_info({:update_session, %{updated_session: updated_session}}, socket) do
    {:noreply, assign(socket, :session, updated_session)}
  end

  def handle_info({:answer_revealed, %{session: session}}, socket) do
    {:noreply, assign(socket, :session, session)}
  end

  def handle_info({:points_awarded, %{session: session}}, socket) do
    {:noreply, assign(socket, :session, session)}
  end

  def handle_info(
        {:new_question, %{session: session, current_question: current_question}},
        socket
      ) do
    {:noreply,
     socket
     |> assign(:session, session)
     |> assign(:current_question, current_question)
     |> assign(:strikes, 0)}
  end

  def handle_info({:feud_finished, %{session: session}}, socket) do
    {:noreply, assign(socket, :session, session)}
  end

  def handle_info({:strikes_updated, %{strikes: strikes}}, socket) do
    {:noreply, assign(socket, :strikes, strikes)}
  end
end
