defmodule Day03 do
  def part1(input) do
    grid = parse(input)
    count_squares(grid, false)
  end

  def part2(input) do
    grid = parse(input)
    count_squares(grid, true)
  end

  defp count_squares(grid, aligned) do
    for {x0, y0} = coord0 <- grid do
      Enum.filter(grid, fn {x, y} ->
        (x > x0 and y == y0) or (aligned and x > x0 and y > y0)
      end)
      |> Enum.map(fn coord ->
        cs = [
          add(rot90cw(sub(coord0, coord)), coord),
          add(rot90ccw(sub(coord, coord0)), coord0)
        ]

        if Enum.all?(cs, &MapSet.member?(grid, &1)) do
          1
        else
          0
        end
      end)
      |> Enum.sum()
    end
    |> Enum.sum()
  end

  defp rot90ccw({x, y}), do: {-y, x}
  defp rot90cw({x, y}), do: {y, -x}

  defp sub({x0, y0}, {x1, y1}), do: {x0 - x1, y0 - y1}
  defp add({x0, y0}, {x1, y1}), do: {x0 + x1, y0 + y1}

  defp parse(input) do
    parse_grid(input)
  end

  defp parse_grid(grid) do
    grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, row} ->
      String.to_charlist(line)
      |> Enum.with_index()
      |> Enum.flat_map(fn {char, col} ->
        if char === ?\# do
          position = {col, row}
          [position]
        else
          []
        end
      end)
    end)
    |> MapSet.new()
  end
end
