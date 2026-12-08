defmodule Rumbl.AccountsTest do
  use Rumbl.DataCase

  alias Rumbl.Accounts
  alias Rumbl.Accounts.User

  @valid %{name: "José Valim", username: "jose_valim"}

  describe "validação de formato do username" do
    test "rejeita caracteres especiais" do
      changeset = Accounts.change_user(%User{}, %{name: "Test", username: "user@invalid!"})

      refute changeset.valid?
      assert "deve conter apenas letras, números e underlines" in errors_on(changeset).username
    end

    test "rejeita espaços" do
      changeset = Accounts.change_user(%User{}, %{name: "José", username: "jose valim"})

      refute changeset.valid?
      assert %{username: [_ | _]} = errors_on(changeset)
    end

    test "aceita letras, números e underlines" do
      changeset = Accounts.change_user(%User{}, %{name: "Test", username: "User_123"})
      assert changeset.valid?
    end
  end

  describe "CRUD" do
    test "create_user/1 com dados válidos" do
      assert {:ok, %User{} = user} = Accounts.create_user(@valid)
      assert user.username == "jose_valim"
    end

    test "create_user/1 com username inválido" do
      assert {:error, %Ecto.Changeset{}} = Accounts.create_user(%{@valid | username: "jose valim"})
    end

    test "update_user/2 altera o registro no banco" do
      {:ok, user} = Accounts.create_user(@valid)

      assert {:ok, updated} = Accounts.update_user(user, %{name: "Novo Nome"})
      assert updated.name == "Novo Nome"
      assert Accounts.get_user!(user.id).name == "Novo Nome"
    end

    test "update_user/2 mantém a validação de formato" do
      {:ok, user} = Accounts.create_user(@valid)

      assert {:error, changeset} = Accounts.update_user(user, %{username: "inválido!"})
      assert %{username: [_ | _]} = errors_on(changeset)
      assert Accounts.get_user!(user.id).username == "jose_valim"
    end

    test "delete_user/1 remove o registro do banco" do
      {:ok, user} = Accounts.create_user(@valid)

      assert {:ok, _} = Accounts.delete_user(user)
      assert Accounts.get_user(user.id) == nil
    end
  end

  describe "registration_changeset/2" do
    test "senha curta é inválida" do
      changeset =
        User.registration_changeset(%User{}, %{username: "max", name: "Max", password: "123"})

      refute changeset.valid?
      assert %{password: [_ | _]} = errors_on(changeset)
      refute Map.has_key?(changeset.changes, :password_hash)
    end

    test "senha válida gera o password_hash" do
      changeset =
        User.registration_changeset(%User{}, %{
          username: "max",
          name: "Max",
          password: "asecret"
        })

      assert changeset.valid?
      assert changeset.changes.password_hash =~ "pbkdf2"
    end
  end

  describe "authenticate_by_username_and_pass/2" do
    setup do
      {:ok, user} =
        Accounts.register_user(%{name: "José", username: "jose", password: "temppass"})

      %{user: user}
    end

    test "credenciais corretas", %{user: user} do
      assert {:ok, %User{id: id}} = Accounts.authenticate_by_username_and_pass("jose", "temppass")
      assert id == user.id
    end

    test "senha errada" do
      assert {:error, :unauthorized} = Accounts.authenticate_by_username_and_pass("jose", "errada")
    end

    test "usuário inexistente" do
      assert {:error, :not_found} = Accounts.authenticate_by_username_and_pass("ninguem", "x")
    end

    test "usuário sem password_hash (legado) não autentica" do
      {:ok, _} = Accounts.create_user(%{name: "Legado", username: "legado"})
      assert {:error, :unauthorized} = Accounts.authenticate_by_username_and_pass("legado", "x")
    end
  end
end
