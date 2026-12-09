defmodule Day09 do
  import Bitwise

  @up    1
  @down  2
  @left  4
  @right 8
  @obstruction 16

  def part1(input) do
    parse(input)
  end

  def part2(input) do
    parse(input)
  end

  defp parse(input) do
    parse_grid(input)
  end

  defp parse_grid(grid) do
    grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, row} ->
      String.to_charlist(line)
      |> Enum.with_index()
      |> Enum.map(fn {char, col} ->
        {{row, col}, char}
      end)
    end)
    |> Enum.map(fn {pos, char} ->
      {pos, case char do
              ?\# -> @obstruction
              ?. -> 0
              ?| -> @up ||| @down
              ?- -> @left ||| @right
              ?F -> @down ||| @right
              ?7 -> @down ||| @left
              ?L -> @up ||| @right
              ?J -> @up ||| @left
            end}
    end)
    |> Map.new()
  end
end
