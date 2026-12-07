defmodule Day07 do
  def part1(input) do
    parse(input)
  end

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
