defmodule RumblWeb.UserHTML do
  use RumblWeb, :html

  embed_templates "user_html/*"

  @doc """
  Formulário compartilhado entre as páginas de novo usuário e edição.
  """
  attr :form, :any, required: true
  attr :action, :string, required: true
  attr :submit_label, :string, default: "Salvar"
  attr :with_password, :boolean, default: false, doc: "mostra o campo de senha (cadastro)"

  def user_form(assigns) do
    ~H"""
    <.form for={@form} action={@action} id="user-form" class="max-w-md">
      <.input field={@form[:name]} type="text" label="Nome" />
      <.input field={@form[:username]} type="text" label="Username" />
      <.input
        :if={@with_password}
        field={@form[:password]}
        type="password"
        label="Senha"
        value={nil}
      />

      <div class="mt-4 flex items-center gap-4">
        <.button variant="primary" id="user-submit">{@submit_label}</.button>
        <.link navigate={~p"/users"} class="text-sm text-blue-700 underline hover:text-blue-900">
          Cancelar
        </.link>
      </div>
    </.form>
    """
  end
end
