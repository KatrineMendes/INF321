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

  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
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
