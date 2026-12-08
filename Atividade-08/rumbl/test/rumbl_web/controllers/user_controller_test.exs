defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase

  alias Rumbl.Accounts

  defp user_fixture(attrs \\ %{}) do
    {:ok, user} =
      attrs
      |> Enum.into(%{name: "José", username: "jose", password: "temppass"})
      |> Accounts.register_user()

    user
  end

  defp log_in(conn, user), do: init_test_session(conn, user_id: user.id)

  describe "visitante (sem login)" do
    test "GET /users/new é público", %{conn: conn} do
      assert conn |> get(~p"/users/new") |> html_response(200) =~ "Novo Usuário"
    end

    test "GET /users redireciona para a home com erro", %{conn: conn} do
      conn = get(conn, ~p"/users")

      assert redirected_to(conn) == ~p"/"
      assert conn.halted
      assert Phoenix.Flash.get(conn.assigns.flash, :error) =~ "You must be logged in"
    end

    test "GET /users/:id/edit não vaza para quem não está logado", %{conn: conn} do
      user = user_fixture()
      conn = get(conn, ~p"/users/#{user}/edit")

      assert redirected_to(conn) == ~p"/"
      assert conn.halted
    end

    test "PUT e DELETE não alteram nada sem login", %{conn: conn} do
      user = user_fixture()

      conn = put(conn, ~p"/users/#{user}", user: %{name: "Hacker"})
      assert redirected_to(conn) == ~p"/"
      assert Accounts.get_user!(user.id).name == "José"

      conn = delete(build_conn(), ~p"/users/#{user}")
      assert redirected_to(conn) == ~p"/"
      assert Accounts.get_user(user.id)
    end

    test "POST /users com username inválido mostra erro de formato", %{conn: conn} do
      conn =
        post(conn, ~p"/users", user: %{name: "José", username: "jose valim", password: "temppass"})

      assert html_response(conn, 200) =~ "deve conter apenas letras, números e underlines"
    end

    test "POST /users com senha curta mostra erro", %{conn: conn} do
      conn = post(conn, ~p"/users", user: %{name: "José", username: "jose", password: "123"})
      assert html_response(conn, 200) =~ "should be at least 6 character"
    end

    test "POST /users válido cria, loga e redireciona", %{conn: conn} do
      conn =
        post(conn, ~p"/users", user: %{name: "José", username: "jose_valim", password: "temppass"})

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/users/#{id}"
      assert get_session(conn, :user_id) == String.to_integer(id)

      # a sessão criada dá acesso à área restrita
      assert conn |> get(~p"/users") |> html_response(200) =~ "jose_valim"
    end
  end

  describe "usuário logado" do
    setup %{conn: conn} do
      user = user_fixture()
      %{conn: log_in(conn, user), user: user}
    end

    test "GET /users lista os usuários", %{conn: conn, user: user} do
      html = conn |> get(~p"/users") |> html_response(200)
      assert html =~ "user-#{user.id}"
    end

    test "GET /users/:id/edit da própria conta renderiza o formulário", %{conn: conn, user: user} do
      assert conn |> get(~p"/users/#{user}/edit") |> html_response(200) =~ "user-form"
    end

    test "PUT /users/:id atualiza a própria conta", %{conn: conn, user: user} do
      conn = put(conn, ~p"/users/#{user}", user: %{name: "Outro Nome"})

      assert redirected_to(conn) == ~p"/users/#{user}"
      assert Accounts.get_user!(user.id).name == "Outro Nome"
    end

    test "PUT /users/:id inválido re-renderiza com erro", %{conn: conn, user: user} do
      conn = put(conn, ~p"/users/#{user}", user: %{username: "a b"})

      assert html_response(conn, 200) =~ "deve conter apenas letras, números e underlines"
      assert Accounts.get_user!(user.id).username == "jose"
    end

    test "PUT /users/:id não altera a senha", %{conn: conn, user: user} do
      put(conn, ~p"/users/#{user}", user: %{name: "X", password: "novasenha"})
      assert Accounts.get_user!(user.id).password_hash == user.password_hash
    end

    test "DELETE /users/:id remove a própria conta", %{conn: conn, user: user} do
      conn = delete(conn, ~p"/users/#{user}")

      assert redirected_to(conn) == ~p"/"
      assert Accounts.get_user(user.id) == nil
    end
  end

  describe "autorização: não é possível mexer em outro usuário" do
    setup %{conn: conn} do
      jose = user_fixture()
      maria = user_fixture(%{name: "Maria", username: "maria"})
      %{conn: log_in(conn, jose), jose: jose, maria: maria}
    end

    test "GET /users/:id/edit de outro usuário é bloqueado", %{conn: conn, maria: maria} do
      conn = get(conn, ~p"/users/#{maria}/edit")

      assert redirected_to(conn) == ~p"/users"
      assert conn.halted
      assert Phoenix.Flash.get(conn.assigns.flash, :error) == "You cannot edit other users"
    end

    test "PUT /users/:id de outro usuário é bloqueado e não altera o banco", %{
      conn: conn,
      maria: maria
    } do
      conn = put(conn, ~p"/users/#{maria}", user: %{name: "Hacker"})

      assert redirected_to(conn) == ~p"/users"
      assert Phoenix.Flash.get(conn.assigns.flash, :error) == "You cannot edit other users"
      assert Accounts.get_user!(maria.id).name == "Maria"
    end

    test "DELETE /users/:id de outro usuário é bloqueado", %{conn: conn, maria: maria} do
      conn = delete(conn, ~p"/users/#{maria}")

      assert redirected_to(conn) == ~p"/users"
      assert Accounts.get_user(maria.id)
    end

    test "a listagem só oferece Editar/Excluir na própria conta", %{
      conn: conn,
      jose: jose,
      maria: maria
    } do
      html = conn |> get(~p"/users") |> html_response(200)

      assert html =~ ~s(href="/users/#{jose.id}/edit")
      refute html =~ ~s(href="/users/#{maria.id}/edit")
    end
  end
end
