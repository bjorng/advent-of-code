defmodule Day09 do
  import Bitwise

  @up 1
  @left 2
  @down 4
  @right 8

  @damaged 15

  @obstruction 0

  def part1(input) do
    parse(input)
    |> fix_part1
    |> print_time
  end

  defp fix_part1(grid) do
    case do_fix(grid) do
      ^grid ->
        grid

      grid ->
        fix_part1(grid)
    end
  end

  def part2(input) do
    Process.put(:counter, 0)
    parse(input)
    |> fix_part1
    |> tap(&IO.puts(print_grid(&1)))
    |> fix_part2
    |> tap(&IO.puts(print_grid(&1)))
    |> print_time
  end

  def loop(input) do
    input
    |> String.split("\n", trim: true)
    |> parse
#    |> tap(&IO.puts(print_grid(&1)))
    |> single_circuit?
  end

  defp print_time(grid) do
    grid
    |> Enum.sum_by(fn
      {:expected, _} ->
        0

      {{row, col}, conn} ->
        (1 + row + 1000 * col) * conn_print_time(conn)
    end)
  end

  defp conn_print_time(conn) do
    map = %{
      (@up ||| @down) => 2,
      (@left ||| @right) => 3,
      (@down ||| @right) => 5,
      (@down ||| @left) => 7,
      (@up ||| @right) => 11,
      (@up ||| @left) => 13
    }

    Map.get(map, conn, 0)
  end

  defp fix_part2(grid) do
    grid = fix_part1(grid)

    traces = find_easiest(grid)

    case traces do
      nil ->
        counter = Process.get(:counter)
        Process.put(:counter, counter + 1)
        if rem(counter, 100) === 0 do
          :io.format("\r~p   ", [counter])
        end
        if single_circuit?(grid), do: grid, else: nil

      {pos, traces} ->
        Enum.find_value(traces, fn trace ->
          grid = Map.put(grid, pos, trace)

          try do
            fix_part2(grid)
          catch
            :throw, :impossible ->
              nil
          end
        end)
    end
  end

  defp find_easiest(grid) do
    Enum.find_value(grid, fn {pos, conn} ->
      if conn != @damaged do
        nil
      else
        case neighbors(grid, pos) do
          [_, _] = ns -> {pos, ns}
          _ -> nil
        end
      end
    end)
    |> then(fn
      nil ->
        Enum.flat_map(grid, fn {pos, conn} ->
          if conn != @damaged do
            []
          else
            case neighbors(grid, pos) do
              [] ->
                []

              ns ->
                [{length(ns), pos, ns}]
            end
          end
        end)
        |> Enum.sort()
        |> then(fn sorted ->
          case sorted do
            [] -> nil
            [{_, pos, ns} | _] -> {pos, ns}
          end
        end)

      traces ->
        traces
    end)
  end

  defp single_circuit?(nil), do: nil

  defp single_circuit?(grid) do
    seen = MapSet.new()
    pos = {0, 0}
    {count, _} = count_reachable(grid, pos, seen)
    expected = Map.get(grid, :expected)
    count == expected
  end

  defp count_reachable(grid, {row, col} = pos, seen) do
    case MapSet.member?(seen, pos) do
      true ->
        {0, seen}

      false ->
        seen = MapSet.put(seen, pos)
        trace = Map.get(grid, pos, @obstruction)

        if trace == @obstruction do
          throw(:impossible)
        else
          [@up, @left, @down, @right]
          |> Enum.reduce({1, seen}, fn dir, {sum, seen} ->
            if (trace &&& dir) == 0 do
              {sum, seen}
            else
              neighbor =
                case dir do
                  @up -> {row - 1, col}
                  @down -> {row + 1, col}
                  @left -> {row, col - 1}
                  @right -> {row, col + 1}
                end

              {new_sum, seen} = count_reachable(grid, neighbor, seen)
              {sum + new_sum, seen}
            end
          end)
        end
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
    |> then(fn traces ->
      case traces do
        [] ->
          throw(:impossible)

        [trace] ->
          trace

        _traces ->
          @damaged
      end
    end)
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
  end

  defp invert(@up), do: @down
  defp invert(@down), do: @up
  defp invert(@left), do: @right
  defp invert(@right), do: @left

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
    |> then(fn grid ->
      expected = Enum.count(grid, &(elem(&1, 1) != @obstruction))
      Map.put(grid, :expected, expected)
    end)
  end

  def print_grid(grid) do
    grid = Map.delete(grid, :expected)
    {{max_row, _}, _} = Enum.max_by(grid, fn {{row, _}, _} -> row end)
    {{_, max_col}, _} = Enum.max_by(grid, fn {{_, col}, _} -> col end)

    map = grid_chars()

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
