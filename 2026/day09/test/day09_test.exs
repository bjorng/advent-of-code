defmodule Day09Test do
  use ExUnit.Case
  doctest Day09

  test "part 1 with example" do
#    assert Day09.part1(example3()) === nil
    assert Day09.part1(example2()) ===
             """
             F7F-.....7
             |||F..|L..
             ..||FJL-..
             ...LJF-..J
             L..7#L..-7
             F..JF-.F7|
             |F7#L..|||
             |||F...JLJ
             ||||..---7
             LJLJL----J
             """

    #    assert Day09.part1(example()) == 50104
    #    assert Day09.part1(example2()) == 1853455
  end

  test "part 1 with my input data" do
    #    assert Day09.part1(input()) == nil
  end

  test "part 2 with example" do
    #    assert Day09.part2(example()) == nil
  end

  test "part 2 with my input data" do
    #    assert Day09.part2(input()) == nil
  end

  defp example() do
    """
    F-7
    |#|
    L-J
    """
    |> String.split("\n", trim: true)
  end

  defp example2() do
    """
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
    """
    |> String.split("\n", trim: true)
  end

  defp example3() do
    """
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
