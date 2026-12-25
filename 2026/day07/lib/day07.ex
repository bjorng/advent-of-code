defmodule Day07 do
  @debug false
  def part1(input) do
    instructions =
      parse(input)
      |> Map.new()

    eval("SHOVEL", instructions)
  end

  defp eval(expr, instructions) do
    case expr do
      {:div, a, b} ->
        {x, y} = eval(a, instructions)
        b = eval(b, instructions)
        {div(x, b), div(y, b)}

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
  defp mul({x, y}, const) when is_integer(const), do: {const * x, const * y}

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

    # {root, input} = fixpoint(&simp/1, {"X", input})
    root = "X"

    equations =
      make_equations(input)
      |> tap(&check_equations/1)
      |> relevant_equations(root)
      |> Enum.with_index()
      |> Enum.map(fn {eq, index} ->
        {index, eq}
      end)
      |> Map.new()

    print_equations(equations)

    solutions = solve(equations)

    get_solution(solutions, "X")
  end

  def raw_solve(equations) do
    print_equations(equations)
    solutions = solve(equations)
    print_solutions(solutions)
    get_solution(solutions, "X")
  end

  defp solve(equations) do
    vars = init_vars(equations)

    solutions = %{}
    state = {equations, vars, solutions}

    {_eqs, _vars, solutions} =
      fixpoint(
        fn {eqs, vars, solutions} ->
          print_info(eqs, vars, solutions)

          solve(eqs, vars, solutions)
        end,
        state
      )

    IO.puts("# solutions before back substituting")
    print_solutions(solutions)

    solutions = fixpoint(&back_subst/1, solutions)

    #    IO.puts("# solutions after back substituting")
    #    print_solutions(solutions)

    solutions
  end

  defp print_info(eqs, vars, solutions) do
    if @debug do
      IO.puts("# equations")
      print_equations(eqs)

      IO.puts("# variables")
      print_vars(vars)

      IO.puts("# solutions")
      print_solutions(solutions)
    end
  end

  defp solve(eqs, vars, solutions) do
    {eqs, vars, solutions} =
      fixpoint(
        fn {eqs, vars, solutions} ->
          IO.puts("## peeling units...")
          {eqs, vars, solutions} = peel_unit(eqs, vars, solutions)
          print_info(eqs, vars, solutions)

          IO.puts("## peeling leaves...")

          {eqs, vars, solutions} =
            fixpoint(
              fn {eqs, vars, solutions} ->
                peel_leaves(eqs, vars, solutions)
              end,
              {eqs, vars, solutions}
            )

          print_info(eqs, vars, solutions)

          {eqs, vars, solutions}
        end,
        {eqs, vars, solutions}
      )

    case choose_pivot(vars, eqs) do
      nil ->
        {eqs, vars, solutions}

      {var, eq_id} ->
        eq = Map.get(eqs, eq_id)
        {subst, eqs} = subst_pivot(eqs, var, eq)
        vars = init_vars(eqs)
        solutions = Map.put(solutions, var, subst)
        {eqs, vars, solutions}
    end
  end

  defp init_vars(equations) do
    equations
    |> Enum.flat_map(fn {index, {terms, _}} ->
      for {_, var} <- terms, do: {var, index}
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Map.new()
  end

  defp get_solution(solutions, var) do
    case do_get_solution(solutions, var) do
      {{1, ^var}, [], value} ->
        value

      _ ->
        nil
    end
  end

  defp back_subst(solutions) do
    Enum.map(solutions, fn {var, _} ->
      {var, do_get_solution(solutions, var)}
    end)
    |> Map.new()
  end

  defp do_get_solution(solutions, var) do
    case solutions do
      %{^var => {{n, ^var}, [], {x, y}}} ->
        {{1, var}, [], {div(x, n), div(y, n)}}

      %{^var => {{n0, ^var}, terms, value} = rule} ->
        IO.inspect(rule, label: :rule)
        Enum.map(terms, fn {n, var} ->
          {n, do_get_solution(solutions, var)}
        end)
        |> then(fn rules ->
          IO.inspect(rules, label: :rules)
          product = Enum.product_by(rules, fn {_, {{n, _}, _, _}} -> n end)
          |> IO.inspect(label: :product)
          rule = mul_rule(rule, product)
          |> IO.inspect(label: :new_rule)
          Enum.reduce(
            rules,
            {[], value},
            fn {n1, {{n2, var}, v_terms, v_value}}, {free, value} ->
              IO.inspect({{n2, var}, v_terms, v_value}, label: :yyy)
              blurf = div(n1 * product, n2)
              v_terms = Enum.map(v_terms, fn {n, v} -> {blurf * n, v} end)
              free = v_terms ++ free
              value = add(value, mul(blurf, v_value))
              {free, value}
            end
          )
        end)
        |> then(fn {free, value} ->
          IO.inspect {free, value}, label: :fixed
          {free, _} = normalize({free, {0, 0}})

          case free do
            [] ->
              {x, y} = value
              {{1, var}, [], {div(x, n0), div(y, n0)}}

            [_ | _] ->
              {{n0, var}, free, value}
          end
        end)

      %{} ->
        # Free variable
        {{1, var}, [{1, var}], {0, 0}}
    end
  end

  defp mul_rule({{n, var}, terms, value}, factor) do
    {{n * factor, var},
     Enum.map(terms, fn {n, v} -> {n * factor, v} end),
     mul(factor, value)}
  end

  defp normalize({terms, {x, y} = value}) do
    terms
    |> Enum.sort_by(&elem(&1, 1))
    |> Enum.chunk_by(&elem(&1, 1))
    |> Enum.flat_map(fn [{_, var} | _] = chunk ->
      case Enum.sum_by(chunk, &elem(&1, 0)) do
        0 ->
          []

        n ->
          [{n, var}]
      end
    end)
    |> then(fn terms ->
      gcd = Integer.gcd(x, y)

      gcd =
        Enum.reduce(terms, gcd, fn {n, _}, gcd ->
          Integer.gcd(gcd, n)
        end)

      if gcd == 0 do
        {terms, value}
      else
        terms = Enum.map(terms, fn {n, v} -> {div(n, gcd), v} end)
        value = {div(x, gcd), div(y, gcd)}
        {terms, value}
      end
    end)
  end

  defp choose_pivot(vars, equations) do
    if map_size(vars) == 0 do
      nil
    else
      Enum.min_by(vars, fn {var, eq_ids} ->
        Enum.min_by(eq_ids, fn eq_id ->
          {terms, _} = Map.get(equations, eq_id)
          length(terms)
        end)
        |> then(fn eq_id ->
          {terms, _} = Map.get(equations, eq_id)
          (length(terms) - 1) * (length(eq_ids) - 1)
        end)
      end)
      |> then(fn {var, eq_ids} ->
        {var,
         Enum.min_by(eq_ids, fn eq_id ->
           {terms, _} = Map.get(equations, eq_id)
           length(terms)
         end)}
      end)
    end
  end

  defp peel_unit(eqs, vars, solutions) do
    state = {eqs, vars, solutions}

    Enum.reduce(eqs, state, fn {eq_id, eq}, {eqs, vars, solutions} = state ->
      case eq do
        {[{_, var} = term], value} ->
          {subst, eqs} = subst_pivot(eqs, var, eq)
          solutions = Map.put(solutions, var, subst)
          # vars = Map.delete(vars, var)
          vars = init_vars(eqs)

          {eqs, vars, solutions}

        _ ->
          state
      end
    end)
  end

  defp subst_pivot(eqs, var, {terms, value}) do
    {n, var} = List.keyfind(terms, var, 1)

    terms = List.keydelete(terms, var, 1)

    if n < 0 do
      value = neg(value)
      eqs = subst(eqs, {-n, var}, terms, value)
      {{{-n, var}, terms, value}, eqs}
    else
      terms = Enum.map(terms, fn {n, term} -> {-n, term} end)
      eqs = subst(eqs, {n, var}, terms, value)
      {{{n, var}, terms, value}, eqs}
    end
  end

  defp subst(eqs, {subst_n, var}, subst_terms, subst_value) do
    Enum.reduce(eqs, eqs, fn {eq_id, {terms, value}}, eqs ->
      case List.keyfind(terms, var, 1) do
        nil ->
          eqs

        {n, ^var} ->
          case List.keydelete(terms, var, 1) do
            [] ->
              Map.delete(eqs, eq_id)

            terms ->
              subst_terms = for {n1, var} <- subst_terms, do: {n * n1, var}
              terms = for {n1, var} <- terms, do: {subst_n * n1, var}
              terms = subst_terms ++ terms

              subst_value = mul(n, subst_value)

              value = mul(subst_n, value)
              value = sub(value, subst_value)

              case normalize({terms, value}) do
                {[], value} ->
                  {0, 0} = value
                  Map.delete(eqs, eq_id)

                {terms, value} ->
                  Map.put(eqs, eq_id, {terms, value})
              end
          end
      end
    end)
  end

  defp peel_leaves(eqs, vars, solutions) do
    state = {eqs, vars, solutions}

    vars = init_vars(eqs)

    vars
    |> Enum.sort_by(&length(elem(&1, 1)))
    |> Enum.reduce_while(state, fn {var, eq_ids}, {eqs, vars, solutions} = state ->
      case eq_ids do
        [eq_id] ->
          if is_map_key(eqs, eq_id) do
            {eqs, vars, solutions} = peel_leaf(var, eq_id, state)
            vars = init_vars(eqs)
            {eqs, vars, solutions}
            {:halt, state}
          else
            {:cont, state}
          end

        [id1, id2] ->
          {eqs, vars, solutions} = sub_equations(eqs, vars, solutions, var, id1, id2)
          print_info(eqs, vars, solutions)
          {:cont, {eqs, vars, solutions}}

        [_ | _] ->
          vars = init_vars(eqs)
          state = {eqs, vars, solutions}
          {:halt, state}
      end
    end)
  end

  defp sub_equations(eqs, vars, solutions, var, id1, id2) do
    case eqs do
      %{^id1 => {terms1, value1} = eq1, ^id2 => {terms2, value2} = eq2} ->
        gv = &elem(&1, 1)

        set1 = MapSet.new(Enum.map(terms1, gv))
        set2 = MapSet.new(Enum.map(terms2, gv))
        intersection = MapSet.intersection(set1, set2)
        union = MapSet.union(set1, set2)

        if MapSet.size(union) - MapSet.size(intersection) > 2 do
          {eqs, vars, solutions}
        else
          IO.puts("## subtracting equations: (#{id1}) - (#{id2})")

          {n1, _} = List.keyfind(terms1, var, 1)
          {n2, _} = List.keyfind(terms2, var, 1)

          terms1 = Enum.map(terms1, fn {m, v} -> {m * n2, v} end)
          terms2 = Enum.map(terms2, fn {m, v} -> {m * -n1, v} end)

          terms = terms1 ++ terms2
          value = sub(mul(n2, value1), mul(n1, value2))
          eq = normalize({terms, value})

          eqs = Map.put(eqs, id1, eq)

          case terms2 do
            [_, _] ->
              peel_leaf(var, id2, {eqs, vars, solutions})

            _ ->
              vars = init_vars(eqs)
              {eqs, vars, solutions}
          end
        end

      %{} ->
        {eqs, vars, solutions}
    end
  end

  defp peel_leaf(var, eq_id, {eqs, vars, solutions}) when is_integer(eq_id) do
    {terms, value} = Map.get(eqs, eq_id)
    {n, ^var} = List.keyfind(terms, var, 1)
    term_vars = Enum.map(terms, &elem(&1, 1))
    terms = List.keydelete(terms, var, 1)

    solution =
      if n < 0 do
        {{-n, var}, terms, neg(value)}
      else
        terms = Enum.map(terms, fn {n, v} -> {-n, v} end)
        {{n, var}, terms, value}
      end

    solutions = Map.put(solutions, var, solution)
    eqs = Map.delete(eqs, eq_id)
    vars = init_vars(eqs)

    {eqs, vars, solutions}
  end

  defp print_vars(vars) do
    vars
    |> Enum.sort()
    |> Enum.map(fn {var, eq_ids} ->
      [
        var,
        ": ",
        Enum.map(eq_ids, &Integer.to_string(&1))
        |> Enum.join(", "),
        "\n"
      ]
    end)
    |> IO.puts()
  end

  defp print_equations(equations) do
    equations
    |> Enum.map(fn {index, {list, {x, y}}} ->
      [
        "#{index}: ",
        list
        |> Enum.flat_map(fn {n, var} ->
          case n do
            0 -> []
            1 -> [var]
            -1 -> ["-#{var}"]
            _ -> ["#{n}*#{var}"]
          end
        end)
        |> Enum.join(" + ")
        |> then(&[&1, " = (#{x}, #{y})\n"])
      ]
    end)
    |> IO.puts()
  end

  defp print_solutions(solutions) do
    solutions
    |> Enum.map(fn {var, {{n, var}, terms, {x, y}}} ->
      [
        case n do
          0 -> []
          1 -> [var]
          -1 -> ["-#{var}"]
          _ -> ["#{n}*#{var}"]
        end,
        " = ",
        terms
        |> Enum.flat_map(fn {n, var} ->
          case n do
            0 -> []
            1 -> [var]
            -1 -> ["-#{var}"]
            _ -> ["#{n}*#{var}"]
          end
        end)
        |> then(&(&1 ++ ["(#{x}, #{y})\n"]))
        |> Enum.join(" + ")
      ]
    end)
    |> IO.puts()
  end

  defp check_equations(es) do
    es
    |> Enum.group_by(&elem(&1, 0))
    |> Enum.each(fn {_, list} ->
      case Enum.frequencies_by(list, &elem(&1, 1)) |> Map.to_list() do
        [_] ->
          nil

        _freq ->
          raise "inconsistent"
      end
    end)
  end

  defp make_equations(input) do
    Enum.flat_map(input, fn {a, expr} ->
      case expr do
        {:const, c} ->
          [{[{1, a}], c}]

        {:+, {:const, c}, b} ->
          # a = c + b
          # a - b = c
          [{[{1, a}, {-1, b}], c}]

        {:+, {:*, {:const, c}, b}, d} when is_binary(b) and is_binary(d) ->
          # a = b * c + d
          # a - d = b * c
          # a - d - b * c = {0, 0}
          [{[{1, a}, {-1, d}, {-c, b}], {0, 0}}]

        {:-, {:const, c}, b} when is_binary(b) ->
          # a = c - b
          # a + b = c
          [{[{1, a}, {1, b}], c}]

        {:-, {:*, {:const, c1}, b}, {:const, c2}} when is_binary(b) ->
          # a = c1 * b - c2
          # a - c1 * b = -c2
          # c2 = -a + c1
          [{[{-1, a}, {c1, b}], c2}]

        {:-, {:*, {:const, c}, b}, d} when is_binary(b) and is_binary(d) ->
          # a = b * c - d
          # a + d = b * c
          # a + d - b * c = {0, 0}
          [{[{1, a}, {1, d}, {-c, b}], {0, 0}}]

        {:div, {:+, {:const, c1}, b}, {:const, c2}} when is_binary(b) ->
          # a = (b + c1) / c2
          # c2 * a = b + c1
          # c2 * a - b = c1
          [{[{c2, a}, {-1, b}], c1}]

        {:div, {:+, b, d}, {:const, c}} when is_binary(b) and is_binary(d) ->
          # a = (b + d) / c
          # c * a = b + d
          # c * a - b - d = {0, 0}
          [{[{c, a}, {-1, b}, {-1, d}], {0, 0}}]
      end
      |> Enum.flat_map(fn {[{n, a} | vs], d} = eq ->
        case Enum.find(input, &match?({^a, {:const, _}}, &1)) do
          {^a, {:const, value}} ->
            case vs do
              [] ->
                [eq]

              _ ->
                [{vs, sub(d, mul(n, value))}]
            end

          nil ->
            [eq]
        end
      end)
    end)
    |> Enum.map(fn {terms, value} ->
      terms = Enum.sort_by(terms, &elem(&1, 1))

      case terms do
        [{n, _} | _] when n < 0 ->
          terms = for {n, var} <- terms, do: {-n, var}
          {terms, neg(value)}

        _ ->
          {terms, value}
      end
    end)
    |> Enum.sort()
    |> Enum.dedup()
  end

  defp simp({root, input}) do
    input = simplify(input)
    forest = create_disjoint_set(input)

    constants =
      Enum.filter(input, fn {_, expr} ->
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
      {new_root, simplified}
    end)
  end

  defp simp_expr(expr, forest, constants) do
    case expr do
      {:+, b, c} ->
        [b, c] =
          [simp_expr(b, forest, constants), simp_expr(c, forest, constants)]
          |> Enum.sort()

        {:+, b, c}

      {:div, b, c} ->
        {:div, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

      {:*, b, c} ->
        {:*, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

      {:-, b, c} ->
        {:-, simp_expr(b, forest, constants), simp_expr(c, forest, constants)}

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
      get_vars(input)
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

      {:other_side, e1, e2} ->
        "other_side(#{print_expr(e1)}, #{print_expr(e2)})"

      var when is_binary(var) ->
        var

      int when is_integer(int) ->
        Integer.to_string(int)
    end
  end

  defp relevant_equations(input, var) do
    {result, _} = do_relevant_equations(input, var, MapSet.new(), [])

    result
    |> Enum.sort()
    |> Enum.dedup()
  end

  defp do_relevant_equations(input, next, seen, result) do
    if MapSet.member?(seen, next) do
      {result, seen}
    else
      seen = MapSet.put(seen, next)

      Enum.filter(input, fn e ->
        Enum.any?(get_vars(e), &(&1 == next))
      end)
      |> then(fn new ->
        result = new ++ result

        new
        |> Enum.flat_map(fn {list, _} ->
          Enum.map(list, &elem(&1, 1))
        end)
        |> Enum.uniq()
        |> Enum.reduce({result, seen}, fn var, {result, seen} ->
          do_relevant_equations(input, var, seen, result)
        end)
      end)
    end
  end

  defp get_vars(name) when is_binary(name), do: [name]
  defp get_vars(tag) when is_atom(tag), do: []
  defp get_vars(int) when is_integer(int), do: []

  defp get_vars({v, e}) do
    get_vars(v) ++ get_vars(e)
  end

  defp get_vars({a, b, c}) do
    get_vars(a) ++ get_vars(b) ++ get_vars(c)
  end

  defp get_vars([head | tail]) do
    get_vars(head) ++ get_vars(tail)
  end

  defp get_vars([]), do: []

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
              {{_, {:+, var1, {:const, _} = const1}}, {_, {:+, var2, {:const, _} = const2}}} ->
                [{var1, {:+, var2, sub(const2, const1)}}, {var2, {:+, var1, sub(const1, const2)}}]

              {{_, {:const, _} = const1}, {_, {:+, var2, {:const, _} = const2}}} ->
                [{var2, sub(const1, const2)}]

              {{_, {:+, var1, const1}}, {_, {:const, _} = const2}} ->
                [{var1, sub(const2, const1)}]

              {{_, {:div, {:+, a, b}, const}}, {_, {:div, {:+, c, d}, const}}} ->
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
                    [{{:const, _}, {:const, _}}] ->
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
          {:div, {:+, b, c}, {:const, 2}} ->
            const_a = get_const(groups, a) || a
            const_b = get_const(groups, b) || b
            const_c = get_const(groups, c) || c

            [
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
        {var, {:div, {:+, a, b}, {:const, 2}}}

      [coords, "from", a] ->
        {var, {:+, parse_coordinates(coords), a}}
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
