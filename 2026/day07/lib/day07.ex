defmodule Day07 do
  def part1(input) do
    instructions = parse(input)
    |> Map.new
    eval("SHOVEL", instructions)
  end

  defp eval(expr, instructions) do
    case expr do
      {:between, lower, upper} ->
        {x1, y1} = eval(lower, instructions)
        {x2, y2} = eval(upper, instructions)
        {div(x1 + x2, 2), div(y1 + y2, 2)}
      {:from, a, b} ->
        a = eval(a, instructions)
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
    g = parse(input)
    |> Enum.reduce(:graph.new(), &build_graph/2)

    c = :graph.components(g)
    |> Enum.filter(fn list ->
      "X" in list
    end)
    |> tap(&IO.inspect(length(&1)))
    |> hd
    |> Enum.map(fn v ->
      edges = :graph.out_edges(g, v)
      |> Enum.map(fn {^v, other, _label} ->
        other
      end)
      label = :graph.vertex(g, v)
      {v, {label, edges}}
    end)
    |> Map.new
    |> IO.inspect

    :graph.edges(g, "GQJ")
    |> IO.inspect(label: :xxx)

    :graph.edges(g, 807)
    |> IO.inspect(label: :xxx)

    :graph.reverse_postorder(g, ["X"])
    |> Enum.map(fn v ->
      {v, Map.get(c, v)}
    end)
    |> IO.inspect
  end

  defp build_graph({var, expr}, g) do
    g = :graph.add_vertex(g, var, var)
    {v, g} = build_expr(expr, g)
    :graph.add_edge(g, var, v, :assign)
  end

  defp build_expr(expr, g) do
    case expr do
      {:between, a, b} ->
        {v, g} = :graph.add_vertex(g)
        g = :graph.add_vertex(g, v, :between)
        {v1, g} = build_expr(a, g)
        {v2, g} = build_expr(b, g)
        g = :graph.add_edge(g, v, v1)
        g = :graph.add_edge(g, v, v2)
        {v, g}
      {:from, a, b} ->
        {v, g} = :graph.add_vertex(g)
        g = :graph.add_vertex(g, v, :from)
        {v1, g} = build_expr(a, g)
        {v2, g} = build_expr(b, g)
        g = :graph.add_edge(g, v, v1)
        g = :graph.add_edge(g, v, v2)
        {v, g}
      {_, _} ->
        {v, g} = :graph.add_vertex(g)
        g = :graph.add_vertex(g, v, expr)
        {v, g}
      var when is_binary(var) ->
        case :graph.has_vertex(g, var) do
          true ->
            {var, g}
          false ->
            g = :graph.add_vertex(g, var, var)
            {var, g}
        end
    end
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
