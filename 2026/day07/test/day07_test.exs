defmodule Day07Test do
  use ExUnit.Case
  doctest Day07

  test "part 1 with example" do
    assert Day07.part1(example()) == {10185, 13797}
  end

  test "part 1 with my input data" do
    assert Day07.part1(input()) == {14770, 18422}
  end

  test "part 2 with example" do
    #    assert Day07.part2(example()) == nil
  end

  test "part 2 with my input data" do
    assert Day07.part2(input()) == nil
  end

  defp example() do
    """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
