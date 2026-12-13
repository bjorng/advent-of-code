defmodule Day09Test do
  use ExUnit.Case
  doctest Day09

  test "single loop" do
    assert Day09.loop("""
           F-7#F7
           L7|FJ|
           FJLJFJ
           L7F7L7
           FJ|L7|
           L-J#LJ
           """) == true
  end

  test "part 1 with example" do
    #    assert Day09.part1(example()) == 50104
    #    assert Day09.part1(example3()) === 290_521
    #    assert Day09.part1(example2()) == 1_853_455
  end

  test "part 1 with my input data" do
    #    assert Day09.part1(input()) == 8_023_509_727
  end

  test "part 2 with example" do
    assert Day09.part2(example3()) == 662_985
    assert Day09.part2(example2()) == 2_663_193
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
