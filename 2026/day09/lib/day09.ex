defmodule Day09 do
  import Bitwise

  @up 1
  @left 2
  @down 4
  @right 8

  @damaged 15

  @obstruction 0

  @vertical @up ||| @down
  @horizontal @left ||| @right

  def part1(input) do
    grid = parse(input)
#    :io.nl()
#    :io.nl()
#    print_grid(grid) |> IO.puts()
    grid = fix(grid)
#    :io.nl()

    print_grid(grid)
    |> tap(&IO.puts(&1))

    print_time(grid)
  end

  defp print_time(grid) do
    IO.inspect grid
    grid
    |> Enum.sort
    |> Enum.map(fn {{row, col}, conn} ->
      (1 + row + 1000 * col) * conn_print_time(conn)
    end)
    |> IO.inspect
    |> Enum.sum
    |> dbg
  end

  defp conn_print_time(conn) do
    map = %{@up ||| @down => 2,
            @left ||| @right => 3,
            @down ||| @right => 5,
            @down ||| @left => 7,
            @up ||| @right => 11,
            @up ||| @left => 13}
    Map.get(map, conn, 0)
  end

  defp fix(grid) do
    :io.nl()

    case do_fix(grid) do
      ^grid ->
        grid

      grid ->
        fix(grid)
    end
  end

  defp do_fix(grid) do
    Enum.reduce(Enum.sort(grid), grid, fn {pos, conn}, grid ->
      if conn === @damaged do
        case mend(grid, pos) do
          ^conn -> grid
          conn -> Map.put(grid, pos, conn)
        end
      else
        grid
      end
    end)
  end

  defp mend(grid, pos) do
    neighbors(grid, pos)
  end

  defp neighbors(grid, {row, col}) do
    ns = [
      Map.get(grid, {row - 1, col}, @obstruction),
      Map.get(grid, {row, col - 1}, @obstruction),
      Map.get(grid, {row + 1, col}, @obstruction),
      Map.get(grid, {row, col + 1}, @obstruction)
    ]

    dirs = [@down, @right, @up, @left]

    zipped = Enum.zip(ns, dirs)

    [
      @up ||| @down,
      @left ||| @right,
      @up ||| @left,
      @up ||| @right,
      @down ||| @left,
      @down ||| @right
    ]
    |> Enum.filter(fn trace ->
      Enum.all?(zipped, fn {conn, dir} ->
        cond do
          conn == @damaged ->
            true

          (conn &&& dir) == 0 && (trace &&& invert(dir)) == 0 ->
            true

          (conn &&& dir) != 0 && (trace &&& invert(dir)) != 0 ->
            true

          true ->
            false
        end
      end)
    end)
    |> then(fn traces ->
      case traces do
        [trace] -> trace
        _ -> @damaged
      end
    end)
  end

  defp blurf(zipped) do
    [{conn1, dir1}, {conn2, dir2}, {conn3, dir3}, {conn4, _dir4}] = zipped

    cond do
      conn1 != @damaged ->
        cond do
          conn2 != @damaged ->
            cond do
              (conn1 &&& dir1) != 0 && (conn2 &&& dir2) != 0 ->
                invert(dir1) ||| invert(dir2)

              obstruction?(conn1, dir1) && obstruction?(conn2, dir2) ->
                dir1 ||| dir2

              #                (conn1 && dir1) == 0 && (conn2 &&& dir2) != 0 &&
              #                  conn3 != @damaged &&
              #                obstruction?(conn3, dir3) == 0 ->
              #                (conn2 &&& dir2) ||| invert(conn2 &&& dir2)

              true ->
                @damaged
            end

          conn3 != @damaged ->
            cond do
              (conn1 &&& dir1) != 0 && (conn3 &&& dir3) != 0 ->
                dir1 ||| dir3

              (conn1 &&& rot(dir1)) != 0 && (conn3 &&& rot(dir3)) != 0 ->
                rot(dir1) ||| rot(dir3)

              true ->
                @damaged
            end

          conn4 == @damaged ->
            cond do
              conn1 != @damaged && conn2 != @damaged && conn3 != @damaged ->
                cond do
                  (conn1 &&& dir1) == 0 && (conn2 &&& dir2) != 0 ->
                    dir1 ||| invert(dir1)

                  true ->
                    @damaged
                end

              true ->
                @damaged
            end

          true ->
            @damaged
        end

      true ->
        @damaged
    end
  end

  defp obstruction?(conn, dir) do
    conn == @obstruction ||
      ((conn &&& dir) == 0 && (conn &&& bnot(dir)) != 0)
  end

  defp rot(@up), do: @left
  defp rot(@left), do: @down
  defp rot(@down), do: @right
  defp rot(@right), do: @up

  defp invert(@up), do: @down
  defp invert(@down), do: @up
  defp invert(@left), do: @right
  defp invert(@right), do: @left

  def part2(input) do
    parse(input)
  end

  defp parse(input) do
    parse_grid(input)
  end

  defp grid_chars() do
    %{
      @obstruction => ?\#,
      @damaged => ?.,
      (@up ||| @down) => ?|,
      (@left ||| @right) => ?-,
      (@down ||| @right) => ?F,
      (@down ||| @left) => ?7,
      (@up ||| @right) => ?L,
      (@up ||| @left) => ?J
    }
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
      {pos,
       case char do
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
    {{max_row, _}, _} = Enum.max_by(grid, fn {{row, _}, _} -> row end)
    {{_, max_col}, _} = Enum.max_by(grid, fn {{_, col}, _} -> col end)

    map = %{
      @obstruction => ?\#,
      @damaged => ?.,
      (@up ||| @down) => ?|,
      (@left ||| @right) => ?-,
      (@down ||| @right) => ?F,
      (@down ||| @left) => ?7,
      (@up ||| @right) => ?L,
      (@up ||| @left) => ?J
    }

    for row <- 0..max_row do
      [
        for col <- 0..max_col do
          Map.fetch!(map, Map.fetch!(grid, {row, col}))
        end
        | ~c"\n"
      ]
    end
    |> then(&:erlang.iolist_to_binary/1)
  end
end
