defmodule Day05Test do
  use ExUnit.Case
  doctest Day05

  test "part 1 with example" do
    assert Day05.part1(example()) == 4268
  end

  test "part 1 with my input data" do
    assert Day05.part1(input()) == 17661
  end

  test "part 2 with example" do
    assert Day05.part2(example()) == 35_332_647
  end

  test "part 2 with my input data" do
    assert Day05.part2(input()) == 42_533_537
  end

  defp example() do
    """
    [9] [*9] [/2] [1->9] [oct] [bksp]
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
