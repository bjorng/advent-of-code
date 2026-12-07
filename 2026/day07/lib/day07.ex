defmodule Day07 do
  def part1(input) do
    instructions = parse(input)
    |> IO.inspect
    eval("SHOVEL", instructions)
  end

  defp eval(expr, instructions) do
    IO.inspect expr
    case expr do
      {:between, lower, upper} ->
        {x1, y1} = eval(lower, instructions)
        {x2, y2} = eval(upper, instructions)
        {div(x1 + x2, 2), div(y1 + y2, 2)}
      {:from, a, b} ->
        a = eval(expr, instructions)
        add(a, b)
      {x, y} when is_integer(x) and is_integer(y) ->
        {x, y}
      var when is_binary(expr) ->
        eval(Map.get(instructions, var), instructions)
    end
  end

  defp add({x0, y0}, {x1, y1}), do: {x0 + x1, y0 + y1}
#  defp sub({x0, y0}, {x1, y1}), do: {x0 - x1, y0 - y1}

  def part2(input) do
    parse(input)
  end

  defp parse(input) do
    input
    |> Enum.into(%{}, fn line ->
      String.split(line, " ", trim: true)
      |> parse_line
    end)
  end

  defp parse_line([var, "is" | definition]) do
    case definition do
      ["at", coords] ->
        coords = parse_coordinates(coords)
        {var, coords}
      ["between", a, "and", b] ->
        {var, {:between,a,b}}
      [coords, "from", a] ->
        {var, {:from, a, parse_coordinates(coords)}}
    end
  end

  defp parse_coordinates(coords) do
    String.split(coords, ",")
    |> Enum.map(&String.to_integer/1)
    |> List.to_tuple
  end
end
