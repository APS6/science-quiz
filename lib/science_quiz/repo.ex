defmodule ScienceQuiz.Repo do
  use Ecto.Repo,
    otp_app: :science_quiz,
    adapter: Ecto.Adapters.Postgres
end
