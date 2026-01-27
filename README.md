# ScienceQuiz

Science Quiz is an interactive learning platform featuring two engaging math games:

## Games

### 1. Quiz Game (Who Wants to Be a Millionaire Style)
- Multiple choice math questions
- Point-based scoring system
- Lifelines (50/50 and Audience Poll)
- Timed questions
- Host and participant views
- Real-time updates using Phoenix LiveView

### 2. Family Feud Math Game
- Team-based competition
- Multiple answers per question with point values
- Reveal answers one by one
- Accumulate points on the board
- Award points to teams
- Classic Family Feud UI design
- Host view with full game control

## Getting Started

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

### Quick Start Guide

1. Register an account or log in
2. Create a Quiz or Feud from the navigation menu
3. Add questions and answers
4. Start a game session
5. Open the host view to control the game

## Features

- User authentication and authorization
- Real-time game updates with Phoenix PubSub
- Responsive UI with Tailwind CSS
- Database persistence with PostgreSQL
- Svelte components for interactive quiz interface
- Pure LiveView implementation for feud game

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://hexdocs.pm/phoenix/overview.html
* Docs: https://hexdocs.pm/phoenix
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
