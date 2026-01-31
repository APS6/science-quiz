defmodule ScienceQuizWeb.Router do
  use ScienceQuizWeb, :router

  import ScienceQuizWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ScienceQuizWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", ScienceQuizWeb do
    pipe_through :browser

    get "/", PageController, :home

    # Team tablet routes (house-based, no auth required)
    live "/game/:id/:house", TeamLive

    # KBC participant view (no auth required)
    live "/kbc/participant/:id", KbcParticipantLive

    # Screen view (display-only host view, no auth required)
    live "/screen/:id", ScreenLive
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:science_quiz, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: ScienceQuizWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", ScienceQuizWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{ScienceQuizWeb.UserAuth, :require_authenticated}] do
      # Team Quiz management
      live "/quizzes", QuizLive.Index, :index
      live "/quizzes/new", QuizLive.Form, :new
      live "/quizzes/:id", QuizLive.Show, :show
      live "/quizzes/:id/edit", QuizLive.Form, :edit

      # Team quiz host view
      live "/host/:id", HostLive

      # KBC Solo Quiz management
      live "/kbc", KbcQuizLive.Index, :index
      live "/kbc/new", KbcQuizLive.Form, :new
      live "/kbc/:id", KbcQuizLive.Show, :show
      live "/kbc/:id/edit", KbcQuizLive.Form, :edit

      # KBC host view
      live "/kbc/host/:id", KbcHostLive

      # User settings
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", ScienceQuizWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{ScienceQuizWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end
end
