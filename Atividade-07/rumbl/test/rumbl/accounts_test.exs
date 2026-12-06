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
end
