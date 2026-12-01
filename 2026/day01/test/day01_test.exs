defmodule Day01Test do
  use ExUnit.Case
  doctest Day01

  test "part 1 with example" do
    assert Day01.part1(example()) == 186276
  end

  test "part 1 with my input data" do
    assert Day01.part1(input()) == 147517440
  end

  test "part 2 with example" do
    assert Day01.part2(example()) == 193050
  end

  test "part 2 with my input data" do
    assert Day01.part2(input()) == 333520242
  end

  defp example() do
    """
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
