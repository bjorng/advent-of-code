defmodule Day04Test do
  use ExUnit.Case
  doctest Day04

  test "part 1 with example" do
    assert Day04.part1(example()) == 16
  end

  test "part 1 with my input data" do
    assert Day04.part1(input()) == 8027
  end

  test "part 2 with example" do
    assert Day04.part2(example2()) == 16
  end

  test "part 2 with my input data" do
    assert Day04.part2(input()) == 1696
  end

  defp example() do
    """
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """
    |> String.split("\n", trim: true)
  end

  defp example2() do
    """
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
