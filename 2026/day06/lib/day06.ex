defmodule Day06 do
  def part1(input) do
    g =
      parse(input)
      |> build_graph

    g
    |> find_corners()
    |> then(fn corners ->
      [corner1, corner2, corner3, _corner4] = corners
      path1 = :graph.get_short_path(g, corner1, corner2)
      path2 = :graph.get_short_path(g, corner1, corner3)
      [path | _] = Enum.sort_by([path1, path2], &length(&1))
      mid1 = Enum.at(path, div(length(path), 2))
      [corner_a | _] = path
      corner_b = List.last(path)
      [corner_c, corner_d] = corners -- [corner_a, corner_b]
      path = :graph.get_short_path(g, corner_c, corner_d)
      mid2 = Enum.at(path, div(length(path), 2))
      path = :graph.get_short_path(g, mid1, mid2)
      Enum.at(path, div(length(path), 2))
    end)
  end

  def part2(input, coordinates \\ {{47, 30}, {29, 59}, {56, 35}}) do
    g =
      parse(input)
      |> build_graph

    [corner1 | corners] = find_corners(g)

    corner2 = find_adjacent_corner(g, corner1, corners)

    # Assign coordinates to all nodes.
    y = 0
    g = assign_coordinates(g, corner1, corner2, y, MapSet.new())

    rotates = [
      [1, 0, 1, 0],
      [0, -1, 1, 0],
      [-1, 0, 0, -1],
      [0, 1, -1, 0]
    ]

    flips = [
      [1, 0, 1, 0],
      [-1, 0, 0, 1],
      [0, -1, 1, 0]
    ]

    {coord1, coord2, coord3} = coordinates

    # Try all possible orientations until we find the correct one.
    g =
      for rot <- rotates, flip <- flips do
        multiply_matrices(rot, flip)
      end
      |> Enum.find_value(fn transform ->
        g = matrix_transform(g, transform)
        g = translate(g, sub(coord1, :graph.vertex(g, 1)))

        if :graph.vertex(g, 2) === coord2 and
             :graph.vertex(g, 3) === coord3 do
          g
        end
      end)

    :graph.vertex(g, 2026, nil) || :graph.vertex(g, 7)
  end

  defp assign_coordinates(g, corner1, corner2, y, seen) do
    path = :graph.get_short_path(g, corner1, corner2)

    {g, _} =
      Enum.reduce(path, {g, 0}, fn v, {g, x} ->
        g = :graph.add_vertex(g, v, {x, y})
        {g, x + 1}
      end)

    seen = MapSet.union(seen, MapSet.new(path))

    case {find_adjacent_unseen_vertex(g, corner1, seen),
          find_adjacent_unseen_vertex(g, corner2, seen)} do
      {[corner1], [corner2]} ->
        assign_coordinates(g, corner1, corner2, y + 1, seen)

      {[], []} ->
        g
    end
  end

  defp multiply_matrices([a0, b0, c0, d0], [a, b, c, d]) do
    [a0 * a + b0 * c, a0 * b + b0 * d, c0 * a + d0 * c, c0 * b + d0 * d]
  end

  defp matrix_transform(g, [a, b, c, d]) do
    transform(g, fn {x, y} ->
      {a * x + b * y, c * x + d * y}
    end)
  end

  defp translate(g, offset) do
    transform(g, &add(&1, offset))
  end

  defp transform(g, f) do
    Enum.reduce(:graph.vertices(g), g, fn v, g ->
      :graph.add_vertex(g, v, f.(:graph.vertex(g, v)))
    end)
  end

  defp find_adjacent_unseen_vertex(g, v0, seen) do
    :graph.out_edges(g, v0)
    |> Enum.map(fn {_, v1, _} -> v1 end)
    |> Enum.reject(fn v1 ->
      v1 in seen
    end)
  end

  defp find_corners(g) do
    Enum.filter(:graph.vertices(g), fn v ->
      :graph.out_degree(g, v) === 2
    end)
  end

  defp find_adjacent_corner(g, corner, corners) do
    path1 = :graph.get_short_path(g, corner, hd(corners))
    path2 = :graph.get_short_path(g, corner, hd(tl(corners)))
    [path | _] = Enum.sort_by([path1, path2], &length(&1))
    List.last(path)
  end

  defp build_graph(connections) do
    Enum.reduce(connections, :graph.new(), fn {v0, vs}, g ->
      g = :graph.add_vertex(g, v0)

      Enum.reduce(vs, g, fn v1, g ->
        g = :graph.add_vertex(g, v1)
        g = :graph.add_edge(g, v0, v1)
        :graph.add_edge(g, v1, v0)
      end)
    end)
  end

  defp add({x0, y0}, {x1, y1}), do: {x0 + x1, y0 + y1}
  defp sub({x0, y0}, {x1, y1}), do: {x0 - x1, y0 - y1}

  defp parse(input) do
    input
    |> Enum.map(fn line ->
      {id, "-" <> rest} = Integer.parse(line)

      ids =
        String.split(rest, ",")
        |> Enum.map(&String.to_integer/1)

      {id, ids}
    end)
  end
end
