defmodule Day08 do
  def part1(input) do
    solve(input)
  end

  def part2(input) do
    solve(input, 100_000_000_000_000)
  end

  defp solve(input, offset \\ 0) do
    {seed, start, len} = parse(input)
    start = start + offset

    find_positions(byte_size(seed), start, byte_size(seed), len, 1)
    |> Enum.map(&String.at(seed, &1 - 1))
    |> Enum.join()
  end

  defp find_positions(pass_len, start, seed_len, len, step)
       when start + len <= pass_len do
    step = step - 1

    Enum.map(start..(start + len - 1), fn pos ->
      reduce_positions(step, pos, pass_len, seed_len)
    end)
  end

  defp find_positions(pass_len, start, seed_len, len, step) do
    find_positions(pass_len + step, start, seed_len, len, step + 1)
  end

  defp reduce_positions(step, position, pass_len, seed_len) do
    cond do
      position <= seed_len ->
        position

      position > pass_len ->
        position = 2 * (step + 1) - (position - pass_len)
        reduce_positions(step, position, pass_len, seed_len)

      true ->
        reduce_positions(step - 1, position, pass_len - step, seed_len)
    end
  end

  defp parse(input) do
    input
    |> Enum.map(&String.split(&1, ": "))
    |> then(fn [[_, seed], [_, start], [_, length]] ->
      {seed, String.to_integer(start), String.to_integer(length)}
    end)
  end
end
