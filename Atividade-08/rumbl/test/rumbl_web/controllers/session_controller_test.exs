defmodule RumblWeb.SessionControllerTest do
  use RumblWeb.ConnCase

  alias Rumbl.Accounts

  setup do
    {:ok, user} =
      Accounts.register_user(%{name: "José", username: "jose", password: "temppass"})

    %{user: user}
  end

  test "GET /sessions/new mostra o formulário de login", %{conn: conn} do
    assert conn |> get(~p"/sessions/new") |> html_response(200) =~ "login-form"
  end

  test "POST /sessions com credenciais válidas faz login", %{conn: conn, user: user} do
    conn = post(conn, ~p"/sessions", session: %{username: "jose", password: "temppass"})

    assert redirected_to(conn) == ~p"/"
    assert get_session(conn, :user_id) == user.id

    html = conn |> get(~p"/") |> html_response(200)
    assert html =~ "Welcome back!"
    assert html =~ "logout-link"
  end

  test "POST /sessions com senha errada mostra erro", %{conn: conn} do
    conn = post(conn, ~p"/sessions", session: %{username: "jose", password: "errada"})

    assert html_response(conn, 200) =~ "Invalid username/password combination"
    assert get_session(conn, :user_id) == nil
  end

  test "POST /sessions com usuário inexistente mostra o mesmo erro", %{conn: conn} do
    conn = post(conn, ~p"/sessions", session: %{username: "ninguem", password: "temppass"})
    assert html_response(conn, 200) =~ "Invalid username/password combination"
  end

  test "DELETE /sessions/:id encerra a sessão", %{conn: conn, user: user} do
    conn = conn |> init_test_session(user_id: user.id) |> delete(~p"/sessions/#{user}")
    assert redirected_to(conn) == ~p"/"

    conn = get(conn, ~p"/users")
    assert redirected_to(conn) == ~p"/"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) =~ "You must be logged in"
  end
end
