defmodule Day02 do
  def part1(input) do
    program = parse(input)
    waypoints = Stream.cycle(~w(r o y g b v)a)
    cache = distance_cache(waypoints)

    walk(program, cache)
  end

  def part2(input) do
    program = parse(input)
    waypoints = Stream.cycle(~w(r o y g b v)a)
    cache = distance_cache(waypoints)

    best_cache =
      Enum.group_by(
        cache,
        fn {{from, _to}, _distance} ->
          from
        end,
        fn {{_from, to}, distance} ->
          {distance, to}
        end
      )
      |> Enum.into(%{}, fn {current, destinations} ->
        destinations =
          Enum.sort_by(destinations, &elem(&1, 0), :desc)
          |> Enum.map(&elem(&1, 1))

        {current, destinations}
      end)

    program = rearrange(program, best_cache, :r)

    walk(program, cache)
  end

  defp walk(program, cache) do
    Enum.reduce(program, {0, :r}, fn next, {steps, current} ->
      {steps + Map.get(cache, {current, next}), next}
    end)
    |> then(&elem(&1, 0))
  end

  defp rearrange([], _, _), do: []

  defp rearrange(program, cache, current) do
    [next | program] = choose_best(current, program, cache)
    [next | rearrange(program, cache, next)]
  end

  defp choose_best(current, program, cache) do
    choices = Map.get(cache, current)

    Enum.find_value(choices, fn next ->
      case Enum.find_index(program, &(&1 === next)) do
        nil ->
          nil

        index ->
          {first, [best | rest]} = Enum.split(program, index)
          [best | first ++ rest]
      end
    end)
  end

  defp distance_cache(waypoints) do
    for next <- Enum.take(waypoints, 6),
        wps <- Enum.chunk_every(Enum.take(waypoints, 12), 7, 1),
        into: %{} do
      key = {next, hd(wps)}
      steps = 6 - Enum.find_index(wps, &(&1 === next))
      {key, steps}
    end
  end

  defp parse(input) do
    input
    |> hd
    |> String.split("", trim: true)
    |> Enum.map(&String.to_atom/1)
  end
end
