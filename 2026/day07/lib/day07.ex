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

  defp add({:const, a}, {:const, b}) do
    {:const, add(a, b)}
  end

  defp add({x0, y0}, {x1, y1}), do: {x0 + x1, y0 + y1}
  defp neg({x, y}), do: {-x, -y}

  def part2(input) do
    input =
      input
      |> parse()
      |> Enum.sort()

    input =
      fixpoint(&simplify/1, input)
      |> Enum.sort()

    :io.format("~p\n", [input])
  end

  defp fixpoint(f, input) do
    case f.(input) do
      ^input -> input
      input -> fixpoint(f, input)
    end
  end

  defp simplify(input) do
    groups =
      input
      |> Enum.group_by(&elem(&1, 0))

    sub =
      groups
      |> Enum.flat_map(fn {_, list} ->
        list = Enum.sort(list)

        case list do
          [{_, {:+, var1, const}}, {_, {:+, var2, const}} | _] ->
            cond do
              Map.has_key?(groups, var1) and var1 != "X" ->
                [{var1, var2}]

              Map.has_key?(groups, var2) and var2 != "X" ->
                [{var2, var1}]

              true ->
                []
            end

          [{_, {:between, a, b}}, {_, {:between, c, d}} | _] ->
            cond do
              b === c and is_binary(d) ->
                [{d, a}]

              b === d and is_binary(c) ->
                [{c, a}]

              a === c and is_binary(b) ->
                [{b, d}]

              a === d and is_binary(b) ->
                [{b, d}]

              a === d and is_binary(c) ->
                [{c, b}]

              true ->
                []
            end

          _ ->
            for {_, {:const, _}} = s <- list do
              s
            end
        end
      end)
      |> Map.new()

    sub2 =
      input
      |> Enum.group_by(&elem(&1, 1))
      |> Enum.flat_map(fn {_, list} ->
        case Enum.map(list, &elem(&1, 0)) do
          [_] ->
            []

          [var1, var2 | _] ->
            cond do
              Map.has_key?(groups, var1) and var1 != "X" ->
                [{var1, var2}]

              Map.has_key?(groups, var2) and var2 != "X" ->
                [{var2, var1}]

              true ->
                []
            end
        end
      end)
      |> Map.new()

    :io.format("~p\n", [sub2])

    input = sub_all(input, sub)
    #      |> tap(&:io.format("++ ~p\n", [length(&1)]))

    sub_all(input, sub2)
    #      |> tap(&:io.format("== ~p\n", [length(&1)]))
  end

  defp sub_all(input, sub) do
    input
    |> Enum.reject(fn {var, _} ->
      Map.get(sub, var) === var
    end)
    |> Enum.map(fn {var, instr} ->
      sub_instr(var, instr, sub)
    end)
    |> Enum.sort()
    |> Enum.dedup()
  end

  defp sub_instr(var, instr, sub) do
    case do_sub_instr(var, instr, sub) do
      {^var, ^instr} ->
        {var, instr}
      {var, instr} ->
        sub_instr(var, instr, sub)
    end
  end

  defp do_sub_instr(var, instr, sub) do
    case instr do
      {:between, a, b} ->
        a = sub_var(sub, a)
        b = sub_var(sub, b)

        case {a, b} do
          {{:const, c1}, {:const, c2}} ->
            {x, y} = add(c1, c2)
            {var, {:const, {div(x, 2), div(y, 2)}}}

          {_, _} ->
            [a, b] = Enum.sort([a, b])
            {var, {:between, a, b}}
        end

      {:+, a, const} ->
        case sub_var(sub, a) do
          {:const, _} = const ->
            {var, add(const, const)}

          a ->
            {var, {:+, a, const}}
        end

      {:const, _} ->
        {var, instr}
    end
  end

  defp sub_var(sub, var) do
    Map.get(sub, var, var)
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
