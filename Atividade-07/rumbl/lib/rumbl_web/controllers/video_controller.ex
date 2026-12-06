defmodule RumblWeb.VideoController do
  use RumblWeb, :controller

  alias Rumbl.Multimedia

  def index(conn, _params) do
    videos = Multimedia.list_videos()
    render(conn, :index, videos: videos)
  end

  def show(conn, %{"id" => id}) do
    video = Multimedia.get_video(id)

    if video do
      render(conn, :show, video: video)
    else
      conn
      |> put_status(:not_found)
      |> text("Vídeo não encontrado")
    end
  end
end
