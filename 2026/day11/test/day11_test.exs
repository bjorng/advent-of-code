defmodule Day11Test do
  use ExUnit.Case
  doctest Day11

  test "part 1 with example" do
    assert Day11.part1(example()) == 3545
  end

  test "part 1 with my input data" do
    #    assert Day11.part1(input()) == 14_666_648
  end

  test "part 2 with example" do
    #    assert Day11.part2(example()) == nil
  end

  test "part 2 with my input data" do
    #    assert Day11.part2(input()) == nil
  end

  defp example() do
    """
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
