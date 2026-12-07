defmodule Day07 do
  def part1(input) do
    instructions =
      parse(input)
      |> Map.new()

    eval("SHOVEL", instructions)
  end

  defp eval(expr, instructions) do
    case expr do
      {:between, lower, upper} ->
        {x1, y1} = eval(lower, instructions)
        {x2, y2} = eval(upper, instructions)
        {div(x1 + x2, 2), div(y1 + y2, 2)}

      {:+, a, b} ->
        a = eval(a, instructions)
        b = eval(b, instructions)
        add(a, b)

      {:const, const} ->
        const

      var when is_binary(expr) ->
        eval(Map.fetch!(instructions, var), instructions)
    end
  end

  defp add({x0, y0}, {x1, y1}), do: {x0 + x1, y0 + y1}
  defp neg({x, y}), do: {-x, -y}

  def part2(input) do
    input
    |> parse()
    |> Enum.flat_map(fn {var, expr} ->
      [
        {var, expr}
        | case expr do
            {:+, a, {:const, b}} ->
              [{a, {:+, var, {:const, neg(b)}}}]

            _ ->
              []
          end
      ]
    end)
    |> Enum.group_by(&elem(&1, 0))
    |> IO.inspect()

    nil
  end

  defp parse(input) do
    input
    |> Enum.map(fn line ->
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
        {var, {:between, a, b}}

      [coords, "from", a] ->
        {var, {:+, a, parse_coordinates(coords)}}
    end
  end

  defp parse_coordinates(coords) do
    String.split(coords, ",")
    |> Enum.map(&String.to_integer/1)
    |> List.to_tuple()
    |> then(&{:const, &1})
  end
end
