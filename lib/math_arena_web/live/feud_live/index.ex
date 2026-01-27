defmodule ScienceQuizWeb.FeudLive.Index do
  use ScienceQuizWeb, :live_view

  alias ScienceQuiz.Feuds

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Feuds
        <:actions>
          <.button variant="primary" navigate={~p"/feuds/new"}>
            <.icon name="hero-plus" /> New Feud
          </.button>
        </:actions>
      </.header>

      <.table
        id="feuds"
        rows={@streams.feuds}
        row_click={fn {_id, feud} -> JS.navigate(~p"/feuds/#{feud}") end}
      >
        <:col :let={{_id, feud}} label="Title">{feud.title}</:col>
        <:action :let={{_id, feud}}>
          <div class="sr-only">
            <.link navigate={~p"/feuds/#{feud}"}>Show</.link>
          </div>
          <.link navigate={~p"/feuds/#{feud}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, feud}}>
          <.link
            phx-click={JS.push("delete", value: %{id: feud.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Listing Feuds")
     |> stream(:feuds, list_feuds(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    feud = Feuds.get_feud!(socket.assigns.current_scope, id)
    {:ok, _} = Feuds.delete_feud(socket.assigns.current_scope, feud)

    {:noreply, stream_delete(socket, :feuds, feud)}
  end

  @impl true
  def handle_info({type, %ScienceQuiz.Feuds.Feud{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, stream(socket, :feuds, list_feuds(socket.assigns.current_scope), reset: true)}
  end

  defp list_feuds(current_scope) do
    Feuds.list_feuds(current_scope)
  end
end
