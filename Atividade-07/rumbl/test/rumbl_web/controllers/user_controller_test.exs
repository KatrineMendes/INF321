defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase

  alias Rumbl.Accounts

  defp user_fixture(attrs \\ %{}) do
    {:ok, user} = Accounts.create_user(Enum.into(attrs, %{name: "José", username: "jose"}))
    user
  end

  test "GET /users lista os usuários", %{conn: conn} do
    user = user_fixture()
    html = conn |> get(~p"/users") |> html_response(200)
    assert html =~ "user-#{user.id}"
  end

  test "POST /users com username inválido mostra erro de formato", %{conn: conn} do
    conn = post(conn, ~p"/users", user: %{name: "José", username: "jose valim"})
    assert html_response(conn, 200) =~ "deve conter apenas letras, números e underlines"
  end

  test "POST /users válido cria e redireciona", %{conn: conn} do
    conn = post(conn, ~p"/users", user: %{name: "José", username: "jose_valim"})
    assert %{id: id} = redirected_params(conn)
    assert redirected_to(conn) == ~p"/users/#{id}"
  end

  test "GET /users/:id/edit renderiza o formulário", %{conn: conn} do
    user = user_fixture()
    assert conn |> get(~p"/users/#{user}/edit") |> html_response(200) =~ "user-form"
  end

  test "PUT /users/:id atualiza no banco", %{conn: conn} do
    user = user_fixture()
    conn = put(conn, ~p"/users/#{user}", user: %{name: "Outro Nome"})

    assert redirected_to(conn) == ~p"/users/#{user}"
    assert Accounts.get_user!(user.id).name == "Outro Nome"
  end

  test "PUT /users/:id inválido re-renderiza com erro", %{conn: conn} do
    user = user_fixture()
    conn = put(conn, ~p"/users/#{user}", user: %{username: "a b"})

    assert html_response(conn, 200) =~ "deve conter apenas letras, números e underlines"
    assert Accounts.get_user!(user.id).username == "jose"
  end

  test "DELETE /users/:id remove do banco", %{conn: conn} do
    user = user_fixture()
    conn = delete(conn, ~p"/users/#{user}")

    assert redirected_to(conn) == ~p"/users"
    assert Accounts.get_user(user.id) == nil
  end
end
