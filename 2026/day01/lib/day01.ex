defmodule Day01 do
  def part1(input) do
    parse(input)
    |> Enum.frequencies
    |> Enum.sort_by(&elem(&1, 1), :desc)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product
  end

  def part2(input) do
    parse(input)
    |> Enum.frequencies
    |> Enum.sort_by(&elem(&1, 1), :asc)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product
  end

  defp parse(input) do
    input
    |> Enum.map(&String.to_integer(&1))
  end
end
