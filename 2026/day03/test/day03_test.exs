defmodule Day03Test do
  use ExUnit.Case
  doctest Day03

  test "part 1 with example" do
    num_squares = [1, 1, 1, 1, 2, 2, 2, 2, 5, 30]

    for {e, n} <- Enum.zip(example(), num_squares) do
      assert Day03.part1(e) == n
    end
  end

  test "part 1 with my input data" do
    assert Day03.part1(input()) == 292
  end

  test "part 2 with example" do
    num_squares = [1, 1, 1, 1, 6, 6, 5, 196]

    for {e, n} <- Enum.zip(example2(), num_squares) do
      assert Day03.part2(e) == n
    end
  end

  test "part 2 with my input data" do
    assert Day03.part2(input()) == 1021
  end

  defp example() do
    """
    #...#
    .....
    .....
    .....
    #...#

    .#..#
    .....
    .....
    .#..#

    .....
    .....
    .....
    .##..
    .##..

    .....
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#

    #..#
    .##.
    .##.
    #..#
    #...#

    #...#
    .....
    ..#.#
    .....
    #.#.#

    #...#..
    .......
    ..#...#
    .......
    #...#..
    .......
    ..#...#

    .##..
    .##.#
    .....
    #.##.
    ..##

    #.#.#
    .....
    #.#.#
    .....
    #.#.#

    #####
    #####
    #####
    #####
    #####
    """
    |> String.split("\n\n", trim: true)
    |> Enum.map(&String.split(&1, "\n", trim: true))
  end

  defp example2() do
    """
    #...#
    .....
    .....
    .....
    #...#

    .#...
    ....#
    .....
    #....
    ...#.

    ..#..
    .....
    #...#
    .....
    ..#..

    ....#..
    .......
    #......
    .......
    ......#
    .......
    ..#....

    #..#..#
    .......
    .......
    #..#..#
    .......
    .......
    #..#..#

    ..#....
    ....#..
    .#....#
    ...#...
    #....#.
    ..#....
    ....#..

    #.###
    .##.#
    ##.##
    .#.#.
    .##.#

    #######
    #######
    #######
    #######
    #######
    #######
    #######
    """
    |> String.split("\n\n", trim: true)
    |> Enum.map(&String.split(&1, "\n", trim: true))
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
