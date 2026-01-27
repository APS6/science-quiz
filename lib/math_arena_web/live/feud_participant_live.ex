defmodule ScienceQuizWeb.FeudParticipantLive do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Feuds
  alias ScienceQuiz.Feuds.{FeudQuestion, FeudAnswer}
  import Ecto.Query

  @impl true
  def render(assigns) do
    ~H"""
    <%= case @session.status do %>
      <% "waiting" -> %>
        <div class="min-h-screen w-full flex items-center justify-center bg-gradient-to-b from-[#a7dfbc] to-[#14533C]">
          <div class="text-center">
            <h1 class="text-9xl font-bold text-white drop-shadow-[2px_2px_4px_rgba(0,0,0,0.8)] mb-6">
              Math Feud
            </h1>
          </div>
        </div>
      <% "finished" -> %>
        <div class="min-h-screen w-full flex flex-col items-center justify-center gap-8 bg-gradient-to-b from-[#a7dfbc] to-[#14533C] p-8">
          <h1 class="text-8xl font-bold text-white drop-shadow-[2px_2px_4px_rgba(0,0,0,0.8)]">
            Final Score
          </h1>
          <div class="flex gap-8 md:gap-16">
            <div class="text-center bg-gradient-to-b from-[#5cb88a] via-[#259660] to-[#14533C] border-4 border-white rounded-2xl px-8 py-6 shadow-2xl min-w-[140px]">
              <div class="text-xl text-white/90 mb-2 font-semibold">Team 1</div>
              <span class="text-6xl md:text-8xl font-bold text-white drop-shadow-[2px_2px_4px_rgba(0,0,0,0.8)]">
                {@session.team1_score}
              </span>
            </div>
            <div class="text-center bg-gradient-to-b from-[#5cb88a] via-[#259660] to-[#14533C] border-4 border-white rounded-2xl px-8 py-6 shadow-2xl min-w-[140px]">
              <div class="text-xl text-white/90 mb-2 font-semibold">Team 2</div>
              <span class="text-6xl md:text-8xl font-bold text-white drop-shadow-[2px_2px_4px_rgba(0,0,0,0.8)]">
                {@session.team2_score}
              </span>
            </div>
          </div>
        </div>
      <% "in_progress" -> %>
        <.svelte
          name="FeudParticipant"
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
        # Load feud with questions and answers
        questions_query =
          from(q in FeudQuestion,
            where: q.feud_id == ^feud_session.feud_id,
            order_by: [asc: q.position],
            preload: [answers: ^from(a in FeudAnswer, order_by: [asc: a.position])]
          )

        questions = ScienceQuiz.Repo.all(questions_query)

        feud = %{
          id: feud_session.feud_id,
          title: "Family Feud",
          questions: questions
        }

        current_question = Enum.at(questions, feud_session.current_position - 1)

        Phoenix.PubSub.subscribe(ScienceQuiz.PubSub, "feud_session:" <> session_id)

        {:ok,
         socket
         |> assign(:page_title, "Participant: #{feud.title}")
         |> assign(:session, feud_session)
         |> assign(:feud, feud)
         |> assign(:current_question, current_question)
         |> assign(:strikes, 0)}
    end
  end

  @impl true
  def handle_info({:update_session, %{updated_session: updated_session} = payload}, socket) do
    strikes = Map.get(payload, :strikes, socket.assigns.strikes)

    {:noreply,
     socket
     |> assign(:session, updated_session)
     |> assign(:strikes, strikes)}
  end

  def handle_info({:answer_revealed, %{session: session}}, socket) do
    {:noreply, assign(socket, :session, session)}
  end

  def handle_info({:points_awarded, %{session: session}}, socket) do
    {:noreply, assign(socket, :session, session)}
  end

  def handle_info(
        {:new_question, %{session: session, current_question: current_question} = payload},
        socket
      ) do
    strikes = Map.get(payload, :strikes, 0)

    {:noreply,
     socket
     |> assign(:session, session)
     |> assign(:current_question, current_question)
     |> assign(:strikes, strikes)}
  end

  def handle_info({:feud_finished, %{session: session}}, socket) do
    {:noreply, assign(socket, :session, session)}
  end

  def handle_info({:strikes_updated, %{strikes: strikes}}, socket) do
    {:noreply, assign(socket, :strikes, strikes)}
  end
end
