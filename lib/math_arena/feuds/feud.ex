defmodule ScienceQuiz.Feuds.Feud do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :title,
             :questions
           ]}

  schema "feuds" do
    field :title, :string

    belongs_to :user, ScienceQuiz.Accounts.User
    has_many :questions, ScienceQuiz.Feuds.FeudQuestion, preload_order: [asc: :position]
    has_many :feud_sessions, ScienceQuiz.Feuds.FeudSession

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(feud, attrs, user_scope) do
    feud
    |> cast(attrs, [:title])
    |> validate_required([:title])
    |> validate_length(:title, min: 3, max: 255)
    |> validate_length(:questions, min: 1, max: 4)
    |> put_change(:user_id, user_scope.user.id)
    |> foreign_key_constraint(:user_id)
  end
end
