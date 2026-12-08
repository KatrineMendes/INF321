defmodule Rumbl.Multimedia do
  alias Rumbl.Multimedia.Video

  def list_videos do
    [
      %Video{
        id: "1",
        title: "UFV inicia comemoração de seu centenário",
        url: "https://youtu.be/fUBXqlvKQUM"
      },
      %Video{
        id: "2",
        title: "Há 100 anos, a ufv plantou uma semente",
        url: "https://youtu.be/3MesojAdfvE"
      }
    ]
  end

  def get_video(id) do
    Enum.find(list_videos(), fn video -> video.id == id end)
  end
end
