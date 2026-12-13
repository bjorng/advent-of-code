defmodule Day09 do
  import Bitwise

  @up 1
  @left 2
  @down 4
  @right 8

  @damaged 15

  @obstruction 0

  @vertical (@up ||| @down)
  @horizontal (@left ||| @right)

  def part1(input) do
    grid = parse(input)
    :io.nl()
    :io.nl()
    print_grid(grid) |> IO.puts()
    grid = fix(grid)
    :io.nl()

    print_grid(grid)
    |> IO.puts()
  end

  defp fix(grid) do
    :io.nl()

    case do_fix(grid) do
      ^grid -> grid
      grid -> fix(grid)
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

    if Enum.any?(zipped, &elem(&1, 0) == 0) do
      zipped = zipped
      |> Stream.cycle

      index = Enum.find_index(zipped, &elem(&1, 0) == 0)

      zipped
      |> Stream.drop(index)
      |> Enum.take(4)
      |> IO.inspect
    else
      nil
    end

    obstructions =
      Enum.count(zipped,
        fn {dir, conn} ->
          (dir &&& conn) == 0
        end
      )

    #    IO.inspect({{row, col}, obstructions}, label: :obstructions)

    if obstructions == 2 do
      zipped
      |> Enum.reduce(0, fn {conn, dir}, state ->
        if (dir &&& conn) == 0 do
          state ||| dir
        else
          state
        end
      end)
      |> then(fn conn ->
        if false and (conn == @vertical or conn == @horizontal) do
          @damaged
        else
          conn
        end
      end)
    else
      zipped
      |> Enum.reduce(0, fn {conn, dir}, state ->
        if conn != @damaged && (conn &&& dir) != 0 do
          state ||| dir
        else
          state
        end
      end)
      |> then(fn conn ->
        case conn do
          @obstruction ->
            @damaged

          _ ->
            if Map.has_key?(grid_chars(), conn), do: conn, else: @damaged
        end
      end)
    end

    #    |> then(fn conn ->
    #      IO.inspect {{row, col}, conn}
    #      if Map.has_key?(grid_chars(), conn), do: conn, else: @damaged
    #    end)
  end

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
  end
end
