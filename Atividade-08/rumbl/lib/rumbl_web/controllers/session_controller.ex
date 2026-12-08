defmodule RumblWeb.SessionController do
  use RumblWeb, :controller

  import Phoenix.Component, only: [to_form: 2]

  alias Rumbl.Accounts

  def new(conn, _params) do
    render(conn, :new, form: login_form())
  end

  def create(conn, %{"session" => %{"username" => username, "password" => pass}}) do
    case Accounts.authenticate_by_username_and_pass(username, pass) do
      {:ok, user} ->
        conn
        |> RumblWeb.Auth.login(user)
        |> put_flash(:info, "Welcome back!")
        |> redirect(to: ~p"/")

      {:error, _reason} ->
        conn
        |> put_flash(:error, "Invalid username/password combination")
        |> render(:new, form: login_form(%{"username" => username}))
    end
  end

  def delete(conn, _params) do
    conn
    |> RumblWeb.Auth.logout()
    |> redirect(to: ~p"/")
  end

  # Login não é uma entidade do banco: formulário sem changeset,
  # com os campos agrupados sob a chave "session"
  defp login_form(data \\ %{}), do: to_form(data, as: :session)
end
