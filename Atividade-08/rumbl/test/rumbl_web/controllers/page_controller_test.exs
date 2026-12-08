defmodule RumblWeb.PageControllerTest do
  use RumblWeb.ConnCase

  test "GET / como visitante mostra Register e Log in", %{conn: conn} do
    html = conn |> get(~p"/") |> html_response(200)

    assert html =~ "Bem-vindo ao Rumbl.io!"
    assert html =~ "register-link"
    assert html =~ "login-link"
    refute html =~ "logout-link"
  end

  test "GET / logado mostra o username e Log out", %{conn: conn} do
    {:ok, user} =
      Rumbl.Accounts.register_user(%{name: "José", username: "jose", password: "temppass"})

    html = conn |> init_test_session(user_id: user.id) |> get(~p"/") |> html_response(200)

    assert html =~ "current-user"
    assert html =~ "logout-link"
    refute html =~ "login-link"
  end
end
