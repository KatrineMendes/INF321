defmodule RumblWeb.UserController do
  use RumblWeb, :controller

  import Phoenix.Component, only: [to_form: 1]

  alias Rumbl.Accounts
  alias Rumbl.Accounts.User

  # 1º: só usuários logados acessam estas ações (halt + redirect se não houver login)
  plug :authenticate when action in [:index, :show, :edit, :update, :delete]

  # 2º: um usuário só pode editar/remover a própria conta.
  # Precisa vir depois de :authenticate, pois usa conn.assigns.current_user.id
  plug :authorize_user when action in [:edit, :update, :delete]

  def index(conn, _params) do
    users = Accounts.list_users()
    render(conn, :index, users: users)
  end

  def show(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    render(conn, :show, user: user)
  end

  def new(conn, _params) do
    changeset = Accounts.change_registration(%User{})
    render(conn, :new, form: to_form(changeset))
  end

  def create(conn, %{"user" => user_params}) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        conn
        |> RumblWeb.Auth.login(user)
        |> put_flash(:info, "Usuário #{user.name} criado com sucesso!")
        |> redirect(to: ~p"/users/#{user}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, form: to_form(changeset))
    end
  end

  def edit(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    changeset = Accounts.change_user(user)
    render(conn, :edit, user: user, form: to_form(changeset))
  end

  def update(conn, %{"id" => id, "user" => user_params}) do
    user = Accounts.get_user!(id)

    case Accounts.update_user(user, user_params) do
      {:ok, user} ->
        conn
        |> put_flash(:info, "Usuário atualizado com sucesso!")
        |> redirect(to: ~p"/users/#{user}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, user: user, form: to_form(changeset))
    end
  end

  def delete(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    {:ok, _user} = Accounts.delete_user(user)

    conn
    |> put_flash(:info, "Usuário removido com sucesso!")
    |> redirect(to: ~p"/")
  end

  # Plug de função: exige usuário logado
  defp authenticate(conn, _opts) do
    if conn.assigns.current_user do
      conn
    else
      conn
      |> put_flash(:error, "You must be logged in to access that page")
      |> redirect(to: ~p"/")
      |> halt()
    end
  end

  # Plug de função: o :id da URL precisa ser o do usuário logado
  defp authorize_user(conn, _opts) do
    if conn.params["id"] == to_string(conn.assigns.current_user.id) do
      conn
    else
      conn
      |> put_flash(:error, "You cannot edit other users")
      |> redirect(to: ~p"/users")
      |> halt()
    end
  end
end
