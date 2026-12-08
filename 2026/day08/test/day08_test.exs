defmodule Day08Test do
  use ExUnit.Case
  doctest Day08

  test "part 1 with example" do
    assert Day08.part1(example()) == "dceacbed"
  end

  test "part 1 with my input data" do
    assert Day08.part1(input()) == "jgbgqwfjgqnkfwbg"
  end

  test "part 2 with example" do
    assert Day08.part2(example()) == "edebcaac"
  end

  test "part 2 with my input data" do
    assert Day08.part2(input()) == "kfjqgbwnkffwqgbw"
  end

  defp example() do
    """
    Seed: abcde
    Password start: 60
    Password length: 8
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
