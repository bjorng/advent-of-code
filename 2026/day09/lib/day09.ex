defmodule Day09 do
  import Bitwise

  @up 1
  @left 2
  @down 4
  @right 8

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
    |> tap(&IO.puts(print_grid(&1)))
    |> fix_part1
    |> pre_fix_part2
    |> fix_part1
    |> pre_fix_part2
    |> fix_part1
    |> tap(&Process.put(:printed, print_grid(&1)))
    |> tap(fn grid ->
      grid = Map.delete(grid, :expected)

      Enum.count(grid, fn {_, conn} -> length(conn) > 1 end)
      |> IO.inspect(label: :damaged)
    end)
    |> fix_part2
    |> tap(&IO.puts(print_grid(&1)))
    |> print_time
  end

  def loop(input) do
    input
    |> String.split("\n", trim: true)
    |> parse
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

  defp conn_print_time([conn]) do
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

  defp conn_print_time([_, _ | _]), do: 0

  defp pre_fix_part2(grid) do
    positions =
      Enum.filter(grid, fn
        {:expected, _} ->
          nil

        {_pos, trace} ->
          case trace do
            [_] -> false
            [_, _ | _] -> true
          end
      end)

    Enum.map(positions, fn {pos, _} ->
      traces = neighbors(grid, pos)
      part = blurf(grid, pos)

      Enum.filter(traces, fn trace ->
        grid = Map.put(grid, pos, [trace])

        try do
          grid = fix_sub_grid(grid, part)
          potential_circuit?(grid, pos, trace)
        catch
          :throw, :impossible ->
            nil
        end
      end)
      |> then(fn traces ->
        {pos, traces}
      end)
    end)
    |> then(fn fixed ->
      #      IO.inspect fixed
      #      Enum.each(fixed, fn {pos, _fix} ->
      #        orig = Map.get(grid, pos)
      #        if orig !== fix do
      #          IO.inspect {pos, orig, fix}
      #        end
      #      end)
      Map.merge(grid, Map.new(fixed))
    end)
  end

  defp fix_part2(grid) do
    pos =
      Enum.find(grid, fn
        {:expected, _} ->
          nil

        {_pos, trace} ->
          case trace do
            [_] -> false
            [_, _ | _] -> true
          end
      end)

    case pos do
      nil ->
        if single_circuit?(grid), do: grid, else: nil

      {pos, _} ->
        counter = Process.get(:counter)
        Process.put(:counter, counter + 1)

        if (counter &&& 0xFFF) === 0 do
          if (counter &&& 0x3FFF) === 0 do
            left = Process.get(:printed)
            right = print_grid(grid)
            Process.put(:printed, right)
            IO.write([IO.ANSI.clear(), "\n", RedDiff.mark(right, left)])
          end

          :io.format("\r~p  ", [counter])
        end

        part = blurf(grid, pos)
        pos = Enum.min(part)
        traces = neighbors(grid, pos)

        Enum.find_value(traces, fn trace ->
          grid = Map.put(grid, pos, [trace])

          try do
            grid = fix_sub_grid(grid, part)

            if potential_circuit?(grid, pos, trace) do
              fix_part2(grid)
            else
              nil
            end
          catch
            :throw, :impossible ->
              nil
          end
        end)
    end
  end

  defp fix_sub_grid(grid, part) do
    case do_fix_sub_grid(grid, part) do
      ^grid -> grid
      grid -> fix_sub_grid(grid, part)
    end
  end

  defp do_fix_sub_grid(grid, part) do
    Enum.reduce(part, grid, fn pos, grid ->
      conn = Map.fetch!(grid, pos)

      case conn do
        [_] ->
          grid

        [_, _ | _] ->
          case mend(grid, pos) do
            ^conn -> grid
            conn when is_list(conn) -> Map.put(grid, pos, conn)
          end
      end
    end)
  end

  defp blurf(grid, pos) do
    blurf(grid, pos, MapSet.new())
  end

  defp blurf(grid, pos, seen) do
    if MapSet.member?(seen, pos) do
      seen
    else
      case Map.get(grid, pos) do
        [_, _ | _] ->
          seen = MapSet.put(seen, pos)
          {row, col} = pos

          [{row - 1, col}, {row, col - 1}, {row + 1, col}, {row, col + 1}]
          |> Enum.reduce(seen, fn pos, seen ->
            blurf(grid, pos, seen)
          end)

        [_] ->
          seen

        nil ->
          seen
      end
    end
  end

  defp potential_circuit?(grid, {row, col}, trace) do
    [@up, @down, @left, @right]
    |> Enum.find_value(fn dir ->
      next =
        case trace &&& dir do
          @up -> {row - 1, col}
          @down -> {row + 1, col}
          @left -> {row, col - 1}
          @right -> {row, col + 1}
          0 -> nil
        end

      next
    end)
    |> then(fn pos ->
      to = {row, col}
      count = count_reachable(grid, pos, to, to, 1)
      #      IO.inspect {pos1, pos2, count, Map.get(grid, :expected)}
      if is_nil(count) do
        true
      else
        count == Map.get(grid, :expected)
      end
    end)
  end

  defp single_circuit?(nil), do: nil

  defp single_circuit?(grid) do
    from = {0, 0}
    pos = {0, 1}

    count =
      count_reachable(grid, pos, from, from, 1)
      |> IO.inspect()

    expected = Map.get(grid, :expected)
    count == expected
  end

  defp count_reachable(grid, to, _from, to, count) do
    trace = Map.get(grid, to)

    case trace do
      #      [@obstruction] ->
      #        nil

      #      [_, _ | _] ->
      #        nil

      _ ->
        count
    end
  end

  defp count_reachable(grid, {row, col} = pos, from, to, count) do
    trace = Map.get(grid, pos)

    case trace do
      [@obstruction] ->
        nil

      [_, _ | _] ->
        nil

      [conn] when is_integer(conn) ->
        [@up, @left, @down, @right]
        |> Enum.find_value(fn dir ->
          if (conn &&& dir) == 0 do
            nil
          else
            next =
              case dir do
                @up -> {row - 1, col}
                @down -> {row + 1, col}
                @left -> {row, col - 1}
                @right -> {row, col + 1}
              end

            if next !== from, do: next, else: nil
          end
        end)
        |> then(fn next ->
          if is_nil(next) do
            nil
          else
            count_reachable(grid, next, pos, to, count + 1)
          end
        end)
    end
  end

  defp do_fix(grid) do
    Enum.reduce(grid, grid, fn
      {:expected, _}, grid ->
        grid

      {pos, conn}, grid ->
        case conn do
          [_] ->
            grid

          [_, _ | _] ->
            case mend(grid, pos) do
              ^conn -> grid
              conn when is_list(conn) -> Map.put(grid, pos, conn)
            end
        end
    end)
  end

  defp mend(grid, pos) do
    neighbors(grid, pos)
    |> then(fn traces ->
      case traces do
        [] ->
          throw(:impossible)

        traces when is_list(traces) ->
          traces
      end
    end)
  end

  defp neighbors(grid, {row, col}) do
    ns = [
      Map.get(grid, {row - 1, col}, [@obstruction]),
      Map.get(grid, {row, col - 1}, [@obstruction]),
      Map.get(grid, {row + 1, col}, [@obstruction]),
      Map.get(grid, {row, col + 1}, [@obstruction])
    ]

    dirs = [@down, @right, @up, @left]

    zipped = Enum.zip(ns, dirs)

    Map.fetch!(grid, {row, col})
    |> Enum.filter(fn trace ->
      Enum.all?(zipped, fn
        {[conn], dir} ->
          cond do
            (conn &&& dir) == 0 && (trace &&& invert(dir)) == 0 ->
              true

            (conn &&& dir) != 0 && (trace &&& invert(dir)) != 0 ->
              true

            true ->
              false
          end

        {[_, _ | _], _dir} ->
          true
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
      [@obstruction] => ?\#,
      [@up ||| @down] => ?|,
      [@left ||| @right] => ?-,
      [@down ||| @right] => ?F,
      [@down ||| @left] => ?7,
      [@up ||| @right] => ?L,
      [@up ||| @left] => ?J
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
         ?. ->
           [
             @up ||| @down,
             @left ||| @right,
             @up ||| @left,
             @up ||| @right,
             @down ||| @left,
             @down ||| @right
           ]

         ?\# ->
           [@obstruction]

         ?| ->
           [@up ||| @down]

         ?- ->
           [@left ||| @right]

         ?F ->
           [@down ||| @right]

         ?7 ->
           [@down ||| @left]

         ?L ->
           [@up ||| @right]

         ?J ->
           [@up ||| @left]
       end}
    end)
    |> Map.new()
    |> then(fn grid ->
      expected = Enum.count(grid, &(elem(&1, 1) != [@obstruction]))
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
          Map.get(map, Map.fetch!(grid, {row, col}), ?.)
        end
        | ~c"\n"
      ]
    end
    |> then(&:erlang.iolist_to_binary/1)
  end
end

defmodule RedDiff do
  @open [IO.ANSI.bright(), IO.ANSI.white(), IO.ANSI.red_background()]
  @reset IO.ANSI.reset()

  @doc """
  Marks every byte of `left` that differs from `right` in bold red.

  Assumes ASCII, equal byte size, and line breaks at the same offsets.
  Returns iodata; hand it straight to `IO.write/1`.
  """
  def mark(left, right) when left === right, do: left

  def mark(left, right) when is_binary(left) and is_binary(right) do
    size = byte_size(left)

    unless byte_size(right) == size do
      raise ArgumentError, "size mismatch: #{size} vs #{byte_size(right)}"
    end

    pre = min(:binary.longest_common_prefix([left, right]), size)
    suf = min(:binary.longest_common_suffix([left, right]), size - pre)
    mid = size - pre - suf

    [
      binary_part(left, 0, pre),
      paint(binary_part(left, pre, mid), binary_part(right, pre, mid), [], :same),
      binary_part(left, pre + mid, suf)
    ]
  end

  # middle exhausted, outside a run
  defp paint(<<>>, <<>>, acc, :same), do: acc
  # middle exhausted inside a run -> must close bold red
  defp paint(<<>>, <<>>, acc, :diff), do: [acc, @reset]

  # equal byte, outside a run: copy it through
  defp paint(<<b, l::binary>>, <<b, r::binary>>, acc, :same),
    do: paint(l, r, [acc, b], :same)

  # equal byte ends the run
  defp paint(<<b, l::binary>>, <<b, r::binary>>, acc, :diff),
    do: paint(l, r, [acc, @reset, b], :same)

  # first differing byte opens the run
  defp paint(<<a, l::binary>>, <<_b, r::binary>>, acc, :same),
    do: paint(l, r, [acc, @open, a], :diff)

  # subsequent differing byte stays inside the run
  defp paint(<<a, l::binary>>, <<_b, r::binary>>, acc, :diff),
    do: paint(l, r, [acc, a], :diff)
end
