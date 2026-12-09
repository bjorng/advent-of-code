defmodule Day09 do
  import Bitwise

  @up    1
  @down  2
  @left  4
  @right 8

  @damaged 16

  @left_mask (@left ||| @damaged)
  @right_mask (@right ||| @damaged)

  @obstruction 0

  def part1(input) do
    grid = parse(input)
    grid = fix(grid)
    IO.inspect @left_mask
    :io.nl()
    :io.nl()
    print_grid(grid)
    |> IO.puts
  end

  defp fix(grid) do
    :io.nl
    case do_fix(grid) do
      ^grid -> grid
      grid -> fix(grid)
    end
  end

  defp do_fix(grid) do
    Enum.reduce(Enum.sort(grid), grid, fn {pos, conn}, grid ->
      if conn === @damaged do
        IO.inspect pos, label: :position
        case mend(grid, neighbors(grid, pos)) do
          ^conn -> grid
          conn -> Map.put(grid, pos, conn)
        end
      else
        grid
      end
    end)
  end

  defp mend(grid, neighbors) do
    IO.inspect neighbors
    case neighbors do
#      [@obstruction, _, @obstruction, _] -> @down ||| @right
#      [@obstruction, _, _, @obstruction] -> @down ||| @left
#      [_, @obstruction, _, @obstruction] -> @up ||| @left
#      [_, @obstruction, @obstruction, _] -> @up ||| @right

      [_, _, left, right] when (left &&& @right_mask) == @right and (right &&& @left_mask) == @left ->
        @left ||| @right

        [up, _, left, right] when (up &&& @down) == 0 and (left &&& @right) == 0 and
        (right &&& @right_mask) == 0 ->
        @down ||| @right

      [up, _, _, right] when (up &&& @down) == 0 and (right &&& @left) == 0 ->
        @down ||| @left

#      [_, _, left, right] when (left &&& @right) != 0 and (right &&& @left) != 0 ->
#        @left ||| @right

#      [@obstruction, down, left, _] when (down &&& @up) != 0 and (left &&& @right) != 0 ->
#        @left ||| @down

#      [up, down, _, _] when (up &&& @down) != 0 and (down &&& @up) != 0 ->
#        @up ||| @down

      _ ->
        @damaged
    end
  end

  defp neighbors(grid, {row, col}) do
    [Map.get(grid, {row - 1, col}, @obstruction),
     Map.get(grid, {row + 1, col}, @obstruction),
     Map.get(grid, {row, col - 1}, @obstruction),
     Map.get(grid, {row, col + 1}, @obstruction)]
  end

  def part2(input) do
    parse(input)
  end

  defp parse(input) do
    parse_grid(input)
  end

  defp parse_grid(grid) do
    grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, row} ->
      String.to_charlist(line)
      |> Enum.with_index()
      |> Enum.map(fn {char, col} ->
        {{row, col}, char}
      end)
    end)
    |> Enum.map(fn {pos, char} ->
      {pos, case char do
              ?\# -> @obstruction
              ?. -> @damaged
              ?| -> @up ||| @down
              ?- -> @left ||| @right
              ?F -> @down ||| @right
              ?7 -> @down ||| @left
              ?L -> @up ||| @right
              ?J -> @up ||| @left
            end}
    end)
    |> Map.new()
  end

  defp print_grid(grid) do
    {{max_row,_}, _} = Enum.max_by(grid, fn {{row, _}, _} -> row end)
  {{_, max_col}, _} = Enum.max_by(grid, fn {{_, col}, _} -> col end)

  map = %{@obstruction => ?\#,
          @damaged => ?.,
          @up ||| @down => ?|,
          @left ||| @right => ?-,
          @down ||| @right => ?F,
          @down ||| @left => ?7,
          @up ||| @right => ?L,
          @up ||| @left => ?J
         }

    for row <- 0..max_row do
      [for col <- 0..max_col do
           Map.fetch!(map, Map.fetch!(grid, {row, col}))
      end | ~c"\n"]
    end
  end
end
