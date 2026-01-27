defmodule ScienceQuiz.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {NodeJS.Supervisor, [path: LiveSvelte.SSR.NodeJS.server_path(), pool_size: 4]},
      ScienceQuizWeb.Telemetry,
      ScienceQuiz.Repo,
      {DNSCluster, query: Application.get_env(:science_quiz, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ScienceQuiz.PubSub},
      # Start a worker by calling: ScienceQuiz.Worker.start_link(arg)
      # {ScienceQuiz.Worker, arg},
      # Start to serve requests, typically the last entry
      ScienceQuizWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ScienceQuiz.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ScienceQuizWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
