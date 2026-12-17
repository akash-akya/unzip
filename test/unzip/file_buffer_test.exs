defmodule Unzip.FileBufferTest do
  use ExUnit.Case, async: true

  alias Unzip.FileBuffer

  test "next_chunk/2 forward refills read only up to the limit" do
    data = :binary.copy("0123456789", 10)
    {:ok, buffer} = FileBuffer.new(data, 10, byte_size(data), 0, :forward)

    # Chunks of 7 against a buffer size of 10 leave bytes in the buffer at
    # every refill, so an over-read would run past the end of `data`.
    {chunks, _buffer} =
      Enum.map_reduce(1..15, buffer, fn _, buffer ->
        {:ok, chunk, buffer} = FileBuffer.next_chunk(buffer, 7)
        {:ok, buffer} = FileBuffer.move_forward_by(buffer, byte_size(chunk))
        {chunk, buffer}
      end)

    assert IO.iodata_to_binary(chunks) == data
  end
end
