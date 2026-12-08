defmodule Rumbl.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :name, :string
    field :username, :string
    # Existe apenas na struct em memória (nunca vai para o banco)
    field :password, :string, virtual: true, redact: true
    # Coluna real no PostgreSQL
    field :password_hash, :string, redact: true

    timestamps(type: :utc_datetime)
  end

  @doc """
  Changeset de usuário (dados não sensíveis: `name` e `username`).

  O `username` deve conter apenas letras, números e underlines.
  """
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :username])
    |> validate_required([:name, :username])
    |> validate_length(:username, min: 1, max: 20)
    |> validate_format(:username, ~r/^[a-zA-Z0-9_]+$/,
      message: "deve conter apenas letras, números e underlines"
    )
    |> unique_constraint(:username, message: "já está em uso")
  end

  @doc """
  Changeset de cadastro: valida a senha e gera o `password_hash`.
  """
  def registration_changeset(user, attrs) do
    user
    |> changeset(attrs)
    |> cast(attrs, [:password])
    |> validate_required([:password])
    |> validate_length(:password, min: 6, max: 100)
    |> put_pass_hash()
  end

  # Só calcula o hash (caro) se o changeset já for válido
  defp put_pass_hash(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: pass}} ->
        put_change(changeset, :password_hash, Pbkdf2.hash_pwd_salt(pass))

      _ ->
        changeset
    end
  end
end
