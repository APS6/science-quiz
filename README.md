# Science Quiz

A live science quiz platform with two game modes — a buzzer-style team game and a KBC-style multiple-choice quiz — built for school science competitions.

Built with **Phoenix LiveView**.

## Game modes

### Team Buzzer Game (`/game/:id/:house`)
- House/team-based competition
- Buzzer-style answering
- Live scoreboard via `/screen/:id`

### KBC Quiz (`/kbc`)
- Multiple-choice questions with timed rounds
- 50/50 lifeline
- Separate host view (`/kbc/host/:id`) and participant view (`/kbc/participant/:id`)
- Points-based scoring

## Stack

- [Phoenix](https://phoenixframework.org/) 1.8 + LiveView
- PostgreSQL
- Tailwind CSS

## Getting started

```bash
mix setup        # install deps + create + migrate DB
mix phx.server   # start at http://localhost:4000
```

Register an account to create and manage quizzes.
