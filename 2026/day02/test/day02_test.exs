defmodule Day02Test do
  use ExUnit.Case
  doctest Day02

  test "part 1 with example" do
    assert Day02.part1(example()) == 16
    assert Day02.part1(example2()) == 11
  end

  test "part 1 with my input data" do
    assert Day02.part1(input()) == 3604
  end

  test "part 2 with example" do
    assert Day02.part2(["rybryb"]) == 32
    assert Day02.part2(["vrvbvg"]) == 33
    assert Day02.part2(["groovyyoyo"]) == 55
    assert Day02.part2(["roygbvroygbvroygbv"]) == 103
  end

  test "part 2 with my input data" do
    assert Day02.part2(input()) == 5965
  end

  defp example() do
    """
    obbvb
    """
    |> String.split("\n", trim: true)
  end

  defp example2() do
    """
    roygbv
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
