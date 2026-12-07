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
    assert Day07.part2(example3()) == {0, 0}
    assert Day07.part2(example5()) == {-5, -5}
    assert Day07.part2(example2()) == {7, 1}
    assert Day07.part2(example4()) == {0, 0}
    assert Day07.part2(example6()) == {3, 2}
    assert Day07.part2(example7()) == nil
    assert Day07.part2(example8()) == {3, 2}
  end

  test "raw equations" do
    equations0 = %{
      0 => {[{1, "A"}, {-2, "M"}], {0, 0}},
      1 => {[{1, "A"}, {-2, "N"}], {-2, -4}},
      3 => {[{1, "N"}, {-1, "M"}, {-1, "X"}], {0, 0}}
    }

    assert Day07.raw_solve(equations0) == {1, 2}

    # test choosing of pivot
    equations1 = %{
      0 => {[{1, "A"}, {1, "B"}, {1, "C"}], {6, 0}},
      1 => {[{1, "A"}, {1, "B"}, {1, "X"}], {7, 0}},
      2 => {[{1, "A"}, {1, "C"}, {1, "X"}], {8, 0}},
      3 => {[{1, "B"}, {1, "C"}, {1, "X"}], {9, 0}}
    }

    assert Day07.raw_solve(equations1) == {4, 0}

    solutions = %{
      "M" => {{2, "M"}, [{1, "A"}, {1, "B"}], {0, 0}},
      "X" => {{1, "X"}, [{1, "M"}], {3, 5}}
    }

    assert Day07.raw_get_solution(solutions, "X") == {{2, "X"}, [{1, "A"}, {1, "B"}], {6, 10}}

    assert_raise RuntimeError, ~r/unexpected rule shape/, fn ->
      Day07.raw_get_solution(%{"X" => {{1, "Y"}, [], {1, 1}}}, "X")
    end
  end

  test "part 2 with my input data" do
    assert Day07.part2(input()) == {10783, 16349}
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

  defp example2() do
    """
    A is at 0,0
    D is at 2,0
    A is between B and C
    D is between B and E
    C is between D and E
    X is 1,1 from C
    """
    |> String.split("\n", trim: true)
  end

  defp example3() do
    """
    A is at 0,2
    SHOVEL is at 1,0
    D is +1,+0 from SHOVEL
    A is between B and C
    D is between B and E
    C is between D and E
    X is -10,+8 from E
    """
    |> String.split("\n", trim: true)
  end

  defp example4() do
    """
    A is at 0,2
    SHOVEL is at 1,0
    D is +1,+0 from SHOVEL
    A is between B and C
    D is between B and E
    C is between D and E
    X is -10,+8 from E
    G is between C and F
    H is between E and F
    """
    |> String.split("\n", trim: true)
  end

  defp example5() do
    """
    A is at 0,0
    A is between SHOVEL and X
    SHOVEL is 10,10 from X
    """
    |> String.split("\n", trim: true)
  end

  defp example6() do
    """
    M is between A and B
    N is between A and B
    N is 2,6 from Q
    Q is at 4,1
    M is 3,5 from X
    """
    |> String.split("\n", trim: true)
  end

  defp example7() do
    """
    A is -12,-14 from B
    X is 0,0 from A
    """
    |> String.split("\n", trim: true)
  end

  defp example8() do
    """
    M is between A and B
    N is between A and B
    N is 2,6 from Q
    Q is at 4,1
    M is 3,5 from X
    A is 2,0 from B
    """
    |> String.split("\n", trim: true)
  end

  defp input() do
    File.read!("input.txt")
    |> String.split("\n", trim: true)
  end
end
