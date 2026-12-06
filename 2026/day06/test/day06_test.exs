defmodule Day06Test do
  use ExUnit.Case
  doctest Day06

  test "part 1 with example" do
    assert Day06.part1(example()) == 6
  end

  test "part 1 with my input data" do
    assert Day06.part1(input()) == 943
  end

  test "part 2 with example" do
    coordinates = {{11, 20}, {10, 22}, {12, 20}}
    assert Day06.part2(example(), coordinates) == {12, 22}
  end

  test "part 2 with my input data" do
    assert Day06.part2(input()) == {43, 58}
  end

  defp example() do
    """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
