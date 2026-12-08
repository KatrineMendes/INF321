defmodule Rumbl.Accounts do
  @moduledoc """
  Contexto de contas: cadastro, edição e remoção de usuários.
  """

  import Ecto.Query, warn: false

  alias Rumbl.Repo
  alias Rumbl.Accounts.User

  def list_users do
    Repo.all(from u in User, order_by: [asc: u.id])
  end

  def get_user!(id), do: Repo.get!(User, id)

  def get_user(id), do: Repo.get(User, id)

  def get_user_by(params), do: Repo.get_by(User, params)

  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  def change_registration(%User{} = user, params \\ %{}) do
    User.registration_changeset(user, params)
  end

  def register_user(attrs \\ %{}) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Autentica por username e senha.

  Retorna `{:ok, user}`, `{:error, :unauthorized}` (senha errada) ou
  `{:error, :not_found}` (usuário inexistente).
  """
  def authenticate_by_username_and_pass(username, given_pass) do
    user = get_user_by(username: username)

    cond do
      user && user.password_hash && Pbkdf2.verify_pass(given_pass, user.password_hash) ->
        {:ok, user}

      user ->
        {:error, :unauthorized}

      true ->
        # Gasta o mesmo tempo de um hash real (proteção contra timing attack)
        Pbkdf2.no_user_verify()
        {:error, :not_found}
    end
  end

  # UPDATE no banco
  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  # DELETE no banco
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end
end
