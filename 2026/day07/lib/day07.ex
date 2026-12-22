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

  defp mul({:const, a}, {:const, b}) do
    {:const, mul(a, b)}
  end

  defp mul(const, {x, y}) when is_integer(const), do: {const * x, const * y}

  defp sub({:const, a}, {:const, b}) do
    {:const, sub(a, b)}
  end

  defp sub({x0, y0}, {x1, y1}), do: {x0 - x1, y0 - y1}

  defp neg({x, y}), do: {-x, -y}

  defp between({:const, {x0, y0}}, {:const, {x1, y1}}) do
    {:const, {div(x0 + x1, 2), div(y0 + y1, 2)}}
  end

  defp other_side({:const, {x0, y0}}, {:const, {x1, y1}}) do
    {:const, {2 * x0 - x1, 2 * y0 - y1}}
  end

  def part2(input) do
    input =
      input
      |> parse()
      |> Enum.sort()

    {root, input} = fixpoint(&simp/1, {"X", input})
    sub_tree = get_sub_tree(input, root)
    IO.inspect(root, label: :root)

    Enum.each(sub_tree, fn {v, e} ->
      :io.format("~s = ~s\n", [v, print_expr(e)])
    end)
  end

  defp simp({root, input}) do
    input = simplify(input)
    forest = create_disjoint_set(input)

    constants =
      Enum.filter(input, fn {a, expr} ->
        match?({:const, _}, expr)
      end)
      |> Map.new()

    input
    |> Enum.flat_map(fn {var1, expr} ->
      var1 = find(forest, var1)

      case simp_expr(expr, forest, constants) do
        var2 when is_binary(var2) ->
          []

        expr ->
          [{var1, expr}]
      end
    end)
    |> Enum.sort()
    |> Enum.dedup()
    |> then(fn simplified ->
      new_root = find(forest, root)
      IO.puts("#{root} => #{new_root}")
      {new_root, simplified}
    end)
  end

  defp simp_expr(expr, forest, constants) do
    case expr do
      {:+, b, c} ->
        {:+, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

      {:div, b, c} ->
        {:div, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

      {:*, b, c} ->
        {:*, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

      {:-, b, c} ->
        {:-, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

      {:between, var2, var3} ->
        [var2, var3] =
          [var2, var3]
          |> Enum.map(&simp_expr(&1, forest, constants))
          |> Enum.sort()

        {:between, var2, var3}

      {:const, _} ->
        expr

      _ when is_binary(expr) ->
        case constants do
          %{^expr => {:const, _} = const} -> const
          %{} -> find(forest, expr)
        end

      _ when is_integer(expr) ->
        expr
    end
    |> simp_eval
  end

  defp simp_eval(e) do
    case e do
      {:+, {:const, _} = b, {:const, _} = c} ->
        add(b, c)

      {:-, {:const, _} = b, {:const, _} = c} ->
        sub(b, c)

      {:*, {:const, _} = b, {:const, _} = c} ->
        mul(b, c)

      {:div, {:const, {x, y}}, {:const, c}} when is_integer(c) ->
        {:const, {div(x, c), div(y, c)}}

      {:between, {:const, _} = b, {:const, _} = c} ->
        between(b, c)

      _ ->
        e
    end
  end

  def show_eq(forest) do
    Enum.group_by(forest, fn {node, _} ->
      find(forest, node)
    end)
    |> Enum.map(fn {_, list} ->
      Enum.map(list, &elem(&1, 0))
      |> Enum.sort()
    end)
    |> Enum.filter(&(length(&1) != 1))
    |> Enum.sort()
    |> Enum.map(fn list ->
      Enum.each(list, &:io.format("~s ", [&1]))
      IO.puts("")
    end)
  end

  defp create_disjoint_set(input) do
    locations =
      blarf(input)
      |> Enum.sort()
      |> Enum.dedup()

    forest = union_find_init(locations)

    Enum.reduce(input, forest, fn {var, e}, forest ->
      if is_binary(e) do
        {_, forest} = add_pair(forest, {var, e})
        forest
      else
        forest
      end
    end)
  end

  defp print_expr(e) do
    case e do
      {:const, {x, y}} ->
        "(#{x}, #{y})"

      {:const, int} when is_integer(int) ->
        Integer.to_string(int)

      {:+, b, c} ->
        [print_expr(b), " + ", print_expr(c)]

      {:-, b, c} ->
        [print_expr(b), " - ", print_expr(c)]

      {:div, b, c} ->
        ["div(", print_expr(b), ", ", print_expr(c), ")"]

      {:*, b, c} ->
        [print_expr(b), " * ", print_expr(c)]

      {:between, e1, e2} ->
        "between(#{print_expr(e1)}, #{print_expr(e2)})"

      {:other_side, e1, e2} ->
        "other_side(#{print_expr(e1)}, #{print_expr(e2)})"

      var when is_binary(var) ->
        var

      int when is_integer(int) ->
        Integer.to_string(int)
    end
  end

  defp get_sub_tree(input, var) do
    {result, _} = blurf(input, var, MapSet.new(), [])

    result
    |> Enum.sort()
    |> Enum.dedup()
  end

  defp blurf(input, next, seen, result) do
    if MapSet.member?(seen, next) do
      {result, seen}
    else
      seen = MapSet.put(seen, next)

      Enum.filter(input, fn e ->
        case e do
          {^next, _} -> true
          {_, ^next} -> true
          {_, {:between, ^next, _}} -> true
          {_, {:between, _, ^next}} -> true
          {_, {:other_side, ^next, _}} -> true
          {_, {:other_side, _, ^next}} -> true
          {_, {:+, ^next, _}} -> true
          {_, _} -> false
        end
      end)
      |> then(fn new ->
        case Enum.find_value(new, fn
               #               {^next, {:const, _}} = value ->
               #                 value

               _ ->
                 nil
             end) do
          nil ->
            result = new ++ result

            blarf(new)
            |> List.flatten()
            |> Enum.uniq()
            |> Enum.reduce({result, seen}, fn var, {result, seen} ->
              blurf(input, var, seen, result)
            end)

          found ->
            {[found | result], seen}
        end
      end)
    end
  end

  defp blarf(name) when is_binary(name), do: [name]
  defp blarf(tag) when is_atom(tag), do: []
  defp blarf(int) when is_integer(int), do: []

  defp blarf({v, e}) do
    blarf(v) ++ blarf(e)
  end

  defp blarf({a, b, c}) do
    blarf(a) ++ blarf(b) ++ blarf(c)
  end

  defp blarf([head | tail]) do
    blarf(head) ++ blarf(tail)
  end

  defp blarf([]), do: []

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

    add1 =
      groups
      |> Enum.flat_map(fn {_, list} ->
        Enum.flat_map(pairs(list), fn
          pair ->
            case pair do
              {{_, {:+, var1, const1}}, {_, {:+, var2, const2}}} ->
                [{var1, {:+, var2, sub(const2, const1)}}, {var2, {:+, var1, sub(const1, const2)}}]

              {{_, {:const, _} = const1}, {_, {:+, var2, const2}}} ->
                [{var2, sub(const1, const2)}]

              {{_, {:+, var1, const1}}, {_, {:const, _} = const2}} ->
                [{var1, sub(const2, const1)}]

              {{_, {:between, a, b}}, {_, {:between, c, d}}} ->
                cond do
                  b === c ->
                    [{a, d}]

                  b === d ->
                    [{a, c}]

                  a === c ->
                    [{b, d}]

                  a === d ->
                    [{b, c}]

                  true ->
                    []
                end
                |> then(fn result ->
                  case result do
                    [{:const, _}, {:const, _}] ->
                      []

                    [{{:const, _} = b, c}] ->
                      [{c, b}]

                    _ ->
                      result
                  end
                end)

              {{var, {:const, c1}}, {var, {:const, c2}}} when c1 != c2 ->
                :erlang.error({:inconsistent, var, c1, c2})

              {{_v, _e1}, {_, _e2}} ->
                []
            end
        end)
      end)
      |> Enum.flat_map(fn
        {a, expr} when is_binary(a) ->
          case expr do
            {:+, b, {:const, {0, 0}}} ->
              [{a, b}]

            _ ->
              [{a, expr}]
          end

        _ ->
          []
      end)

    add2 =
      Enum.flat_map(input, fn {a, expr} ->
        case expr do
          #          {:+, b, {:const, location}} ->
          #            [{b, {:+, a, {:const, neg(location)}}}]

          #          {:between, b, c} ->
          #            [{b, {:other_side, a, c}}, {c, {:other_side, a, b}}]

          {:between, b, c} ->
            const_a = get_const(groups, a) || a
            const_b = get_const(groups, b) || b
            const_c = get_const(groups, c) || c

            [
              {a, {:div, {:+, const_b, const_c}, {:const, 2}}},
              {b, {:-, {:*, {:const, 2}, const_a}, const_c}},
              {c, {:-, {:*, {:const, 2}, const_a}, const_b}}
            ]
            |> Enum.flat_map(fn result ->
              case result do
                {{:const, _}, _} ->
                  []

                _ ->
                  [result]
              end
            end)

          _ ->
            []
        end
      end)

    add3 =
      Enum.flat_map(input, fn {a, expr} ->
        case expr do
          {:+, b, const} when is_binary(b) and not is_binary(const) ->
            case {get_const(groups, a), get_const(groups, b)} do
              {nil, nil} ->
                []

              {nil, b} ->
                [{a, add(b, const)}]

              {a, nil} ->
                [{b, sub(a, const)}]

              {a, b} ->
                # Assertion
                ^a = add(b, const)
                []
            end

          {:between, b, c} ->
            case {get_const(groups, a), get_const(groups, b), get_const(groups, c)} do
              {nil, nil, nil} ->
                []

              {_, b, c} when not is_nil(b) and not is_nil(c) ->
                [{a, between(b, c)}]

              {a, nil, c} when not is_nil(a) and not is_nil(c) ->
                [{b, other_side(a, c)}]

              {a, b, nil} when not is_nil(a) and not is_nil(b) ->
                [{c, other_side(a, b)}]

              {_, _, _} ->
                []
            end

          _ ->
            []
        end
      end)

    (add1 ++ add2 ++ add3 ++ input)
    |> Enum.sort()
    |> Enum.dedup()
  end

  defp get_const(_groupds, const) when is_integer(const), do: const
  defp get_const(_groupds, {:const, _} = const), do: const

  defp get_const(groups, var) do
    case groups do
      %{^var => list} ->
        Enum.find_value(list, fn {^var, expr} ->
          case expr do
            {:const, _} ->
              expr

            _ ->
              nil
          end
        end)

      %{} ->
        nil
    end
  end

  defp pairs(list) do
    for x <- list, y <- list, x != y, uniq: true do
      if x < y, do: {x, y}, else: {y, x}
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

  # Here follows an implementation of the union-find data structure.
  defp union_find_init(points) do
    points
    |> Enum.map(&{&1, {&1, 1}})
    |> Map.new()
  end

  defp add_pair(forest, {a, b}) do
    pa = find(forest, a)
    pb = find(forest, b)

    if pa === pb do
      {false, forest}
    else
      union(forest, pa, pb)
    end
  end

  defp find(forest, p) do
    case forest do
      %{^p => {^p, _}} ->
        p

      %{^p => {parent, _}} ->
        find(forest, parent)
    end
  end

  defp union(forest, a, b) do
    {_, size_a} = Map.get(forest, a)
    {_, size_b} = Map.get(forest, b)
    size = size_a + size_b

    forest =
      if size_a > size_b do
        Map.put(forest, b, {a, size_b})
        |> Map.put(a, {a, size})
      else
        Map.put(forest, a, {b, size_a})
        |> Map.put(b, {b, size})
      end

    done? = size === map_size(forest)
    {done?, forest}
  end
end
