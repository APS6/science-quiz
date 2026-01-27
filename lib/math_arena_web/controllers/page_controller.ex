defmodule ScienceQuizWeb.PageController do
  use ScienceQuizWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
