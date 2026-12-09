defmodule Day09 do
  import Bitwise

  # Each trace is represented by a bitwise OR of two of the
  # direction constants defined below. For example, F is
  # @down ||| @right, and | is @up ||| @down.
  #
  # Each tile is represented by a list of its possible traces.
  # For example, the tile L is represented by [@up ||| @right].
  # Immediately after parsing the input, a damaged tile (.)
  # has all six possible traces. An obstruction is represented
  # by [@obstruction].
  #
  # To repair damaged tiles, we filter the list of possible
  # traces for each tile, eliminating incompatible traces.
  # When only one possible trace remains, the tile is considered
  # repaired.
  #
  # For part 2, we also tentatively assign each candidate trace
  # to a damaged tile, propagate the resulting constraints, and
  # eliminate candidates that lead to contradictions or
  # prematurely closed circuits.
  #
  # We repeat these steps until no further candidates can be
  # eliminated.

  @up 1
  @left 2
  @down 4
  @right 8

  @obstruction 0

  @directions [@up, @left, @down, @right]

  def part1(input) do
    parse(input)
    |> propagate_constraints
    |> print_time
  end

  defp propagate_constraints(grid) do
    region = Map.keys(grid)
    fixpoint(grid, &mend_region(&1, region))
  end

  def part2(input) do
    grid = parse(input)
    expected_count = Enum.count(grid, &(elem(&1, 1) != [@obstruction]))

    grid
    |> fixpoint(fn grid ->
      grid
      |> propagate_constraints
      |> eliminate_candidates(expected_count)
    end)
    |> tap(fn grid ->
      tiles = damaged_tiles(grid)

      unless tiles == [] do
        raise "#{length(tiles)} damaged tiles remain"
      end
    end)
    |> print_time
  end

  defp print_time(grid) do
    Enum.sum_by(grid, fn {{row, col}, tile} ->
      (1 + row + 1000 * col) * tile_print_time(tile)
    end)
  end

  defp tile_print_time([tile]) do
    map = %{
      (@up ||| @down) => 2,
      (@left ||| @right) => 3,
      (@down ||| @right) => 5,
      (@down ||| @left) => 7,
      (@up ||| @right) => 11,
      (@up ||| @left) => 13
    }

    Map.get(map, tile, 0)
  end

  defp tile_print_time([_, _ | _]), do: 0

  defp eliminate_candidates(grid, expected_count) do
    damaged_tiles(grid)
    |> Enum.reduce(grid, fn {position, _}, grid ->
      # Find the connected region of damaged tiles.
      region = expand_region(grid, position)

      traces =
        filter_traces(grid, position)
        |> Enum.filter(fn trace ->
          # Try this trace for the current tile.
          grid = Map.put(grid, position, [trace])

          try do
            grid = mend_region(grid, region)
            potential_circuit?(grid, position, trace, expected_count)
          catch
            :throw, :impossible ->
              # A tile in this region cannot be connected consistently
              # to its neighbors.
              false
          end
        end)

      Map.put(grid, position, traces)
    end)
  end

  defp mend_region(grid, region) do
    fixpoint(grid, fn grid ->
      Enum.reduce(region, grid, fn position, grid ->
        case grid do
          %{^position => [_]} ->
            # Already repaired or undamaged.
            grid

          %{^position => [_, _ | _] = tile} ->
            case mend(grid, position) do
              ^tile -> grid
              [_ | _] = tile -> Map.put(grid, position, tile)
            end
        end
      end)
    end)
  end

  defp mend(grid, position) do
    case filter_traces(grid, position) do
      [] -> throw(:impossible)
      [_ | _] = traces -> traces
    end
  end

  defp expand_region(grid, position) do
    expand_region(grid, position, MapSet.new())
  end

  defp expand_region(grid, position, seen) do
    if MapSet.member?(seen, position) do
      seen
    else
      case Map.get(grid, position) do
        [_, _ | _] ->
          seen = MapSet.put(seen, position)

          Enum.reduce(@directions, seen, fn dir, seen ->
            expand_region(grid, neighbor(position, dir), seen)
          end)

        [_] ->
          seen

        nil ->
          seen
      end
    end
  end

  # Check whether the candidate trace closes a circuit prematurely.
  # Follow the circuit through tiles with a single remaining trace.
  # If an unresolved tile is encountered, the circuit may still be
  # completed. If the circuit is closed, it must cover every
  # non-obstruction tile on the mainboard.
  #
  # Assumes that the connections between tiles with known traces are
  # consistent.
  defp potential_circuit?(grid, position, trace, expected_count) do
    next =
      Enum.find_value(@directions, fn dir ->
        connected?(trace, dir) && neighbor(position, dir)
      end)

    count = count_circuit(grid, next, position, position, 1)
    is_nil(count) || count == expected_count
  end

  defp count_circuit(_grid, to, _from, to, count) do
    count
  end

  defp count_circuit(grid, position, from, to, count) do
    trace = Map.get(grid, position)

    case trace do
      [@obstruction] ->
        nil

      [_, _ | _] ->
        nil

      [tile] ->
        @directions
        |> Enum.find_value(fn dir ->
          if connected?(tile, dir) do
            next = neighbor(position, dir)
            if next !== from, do: next, else: nil
          end
        end)
        |> then(fn next ->
          if is_nil(next) do
            nil
          else
            count_circuit(grid, next, position, to, count + 1)
          end
        end)
    end
  end

  defp neighbor({row, col}, dir) do
    case dir do
      @up -> {row - 1, col}
      @down -> {row + 1, col}
      @left -> {row, col - 1}
      @right -> {row, col + 1}
    end
  end

  # Return the candidate traces that are compatible with all adjacent
  # tiles whose traces are already known.
  defp filter_traces(grid, position) do
    neighbors =
      @directions
      |> Enum.map(fn dir ->
        {Map.get(grid, neighbor(position, dir), [@obstruction]), dir}
      end)

    Map.fetch!(grid, position)
    |> Enum.filter(fn trace ->
      Enum.all?(neighbors, fn
        {[tile], dir} ->
          connected?(tile, invert(dir)) == connected?(trace, dir)

        {[_, _ | _], _dir} ->
          true
      end)
    end)
  end

  defp connected?(trace, dir) do
    (trace &&& dir) != 0
  end

  defp invert(@up), do: @down
  defp invert(@down), do: @up
  defp invert(@left), do: @right
  defp invert(@right), do: @left

  defp damaged_tiles(grid) do
    Enum.filter(grid, fn
      {_position, [_]} -> false
      {_position, [_, _ | _]} -> true
    end)
  end

  defp fixpoint(value, f) do
    case f.(value) do
      ^value -> value
      value -> fixpoint(value, f)
    end
  end

  defp parse(grid) do
    grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, row} ->
      String.to_charlist(line)
      |> Enum.with_index()
      |> Enum.map(fn {char, col} ->
        {{row, col}, char}
      end)
    end)
    |> Enum.into(%{}, fn {position, char} ->
      {position,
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
  end

  def print_grid(grid) do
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

  defp grid_chars do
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
end
