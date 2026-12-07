defmodule Day07 do
  def part1(input) do
    solve(input, "SHOVEL")
  end

  def part2(input) do
    solve(input, "X")
  end

  def solve(input, root) do
    input
    |> parse
    |> make_equations()
    |> relevant_equations(root)
    |> Enum.with_index()
    |> Enum.into(%{}, fn {eq, index} ->
      {index, eq}
    end)
    |> solve_equations(root)
  end

  def raw_solve(equations) do
    solve_equations(equations, "X")
  end

  defp solve_equations(equations, root) do
    solutions = %{}

    {_equations, solutions} =
      fixpoint(
        fn {equations, solutions} ->
          do_solve(equations, solutions)
        end,
        {equations, solutions}
      )

    solutions = fixpoint(&back_subst/1, solutions)

    get_solution(solutions, root)
  end

  defp do_solve(equations, solutions) do
    {equations, solutions} =
      fixpoint(
        fn {equations, solutions} ->
          {equations, solutions} = peel_unit(equations, solutions)
          peel_leaves(equations, solutions)
        end,
        {equations, solutions}
      )

    if map_size(equations) == 0 do
      {equations, solutions}
    else
      # Choose an equation and an unknown in that equation to eliminate.
      {var, eq_id} = choose_pivot(equations)
      eq = Map.get(equations, eq_id)
      {subst, equations} = subst_pivot(equations, var, eq)
      solutions = Map.put(solutions, var, subst)
      {equations, solutions}
    end
  end

  defp back_subst(solutions) do
    Enum.into(%{}, solutions, fn {var, _} ->
      {var, raw_get_solution(solutions, var)}
    end)
  end

  defp get_solution(solutions, var) do
    case raw_get_solution(solutions, var) do
      {{1, ^var}, [], value} ->
        value

      _ ->
        nil
    end
  end

  def raw_get_solution(solutions, var) do
    case solutions do
      %{^var => {{n, ^var}, [], {x, y}}} when n != 0 ->
        {{1, var}, [], {xdiv(x, n), xdiv(y, n)}}

      # To avoid divisions and to keep values as integers, we
      # sometimes have entries such as:
      #
      #   2*M = A - (4, 8)
      #
      # If we are to replace M in the following equation:
      #
      #   X = M + (5, 6)
      #
      # we must first multiply the equation by 2:
      #
      #   2*X = 2*M + (10, 12)
      #
      # We can then substitute 2*M into the equation:
      #
      #   2*X = A - (4, 8) + (10, 12)
      #
      # which can be simplified to:
      #
      #   2*X = A + (6, 4)
      %{^var => {{n0, ^var}, terms, value}} when n0 != 0 ->
        Enum.map(terms, fn {n, var} ->
          {n, raw_get_solution(solutions, var)}
        end)
        |> then(fn rules ->
          scale =
            Enum.product_by(rules, fn {_, {{n, _}, _, _}} -> n end)

          Enum.reduce(
            rules,
            {[], mul(scale, value)},
            fn {n1, {{n2, _}, v_terms, v_value}}, {terms, value} ->
              factor = div(n1 * scale, n2)
              terms = mul_terms(v_terms, factor) ++ terms
              value = add(value, mul(factor, v_value))
              {terms, value}
            end
          )
          |> then(fn {terms, value} ->
            normalize({{n0 * scale, var}, terms, value})
          end)
        end)

      %{^var => other} ->
        raise "unexpected rule shape for #{var}: #{inspect(other)}"

      %{} ->
        # This is a free variable.
        {{1, var}, [{1, var}], {0, 0}}
    end
  end

  defp normalize({terms, value}) do
    {{0, ""}, terms, value} = normalize({{0, ""}, terms, value})
    {terms, value}
  end

  defp normalize({{n0, var}, terms, {x, y}}) do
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
      gcd =
        Integer.gcd(x, y)
        |> Integer.gcd(n0)

      gcd =
        Enum.reduce(terms, gcd, fn {n, _}, gcd ->
          Integer.gcd(gcd, n)
        end)

      gcd = if gcd == 0, do: 1, else: gcd

      terms = Enum.map(terms, fn {n, v} -> {div(n, gcd), v} end)
      value = {div(x, gcd), div(y, gcd)}

      case div(n0, gcd) do
        n when n < 0 ->
          {{-n, var}, mul_terms(terms, -1), neg(value)}

        n ->
          {{n, var}, terms, value}
      end
    end)
  end

  defp peel_unit(equations, solutions) do
    state = {equations, solutions}

    Enum.reduce(equations, state, fn {_, eq}, {equations, solutions} = state ->
      case eq do
        {[{_, var}], _value} ->
          # This equation has only one variable left. We can
          # substitute the value in all other equations.
          {subst, equations} = subst_pivot(equations, var, eq)
          solutions = Map.put(solutions, var, subst)
          {equations, solutions}

        _ ->
          state
      end
    end)
  end

  # Find the "best" unknown and row (equation) to eliminate. We use a
  # heuristic that attempts to minimize the number of new unknowns
  # introduced in other rows, in order to retain the equation system
  # as sparse as possible.
  #
  # It turns out that this function was never called. The peeling
  # steps done earlier was sufficient to solve the puzzle (at
  # least with my puzzle input).
  #
  # Reference: https://algorithm.tamnd.com/markowitz-pivoting/
  defp choose_pivot(equations) do
    for {eq_id, {terms, _}} <- equations,
        {n, var} <- terms do
      {var, {eq_id, length(terms), abs(n)}}
    end
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Enum.flat_map(fn {var, rows} ->
      for {eq_id, len, abs_n} <- rows do
        # Markowitz count: (row length − 1) * (column degree − 1)
        score = (len - 1) * (length(rows) - 1)
        # When scores are equal, prefer smaller coefficients.
        {{score, abs_n, var}, {var, eq_id}}
      end
    end)
    |> Enum.min_by(&elem(&1, 0))
    |> elem(1)
  end

  defp subst_pivot(equations, var, {terms, value}) do
    {term, terms} = List.keytake(terms, var, 1)
    terms = mul_terms(terms, -1)
    equations = subst(equations, term, terms, value)
    subst = normalize({term, terms, value})
    {subst, equations}
  end

  defp subst(equations, {subst_n, var}, subst_terms, subst_value) do
    Enum.reduce(equations, equations, fn {eq_id, {terms, value}}, equations ->
      case List.keytake(terms, var, 1) do
        nil ->
          equations

        {{n, ^var}, terms} ->
          terms = mul_terms(subst_terms, n) ++ mul_terms(terms, subst_n)
          value = sub(mul(subst_n, value), mul(n, subst_value))

          update_equation(equations, eq_id, {terms, value})
      end
    end)
  end

  defp peel_leaves(equations, solutions) do
    state = {equations, solutions}

    equations
    |> Enum.flat_map(fn {index, {terms, _}} ->
      for {_, var} <- terms, do: {var, index}
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Enum.sort_by(&length(elem(&1, 1)))
    |> Enum.reduce_while(state, fn {var, eq_ids}, state ->
      case eq_ids do
        [eq_id] ->
          # This variable appears in only one equation. We can save
          # the solution and remove the equation.
          state = peel_leaf(state, var, eq_id) || state
          {:cont, state}

        [id1, id2] ->
          # If the equations share most of their unknowns, we can
          # subtract them.
          case sub_equations(state, var, id1, id2) do
            nil ->
              {:cont, state}

            state ->
              {:halt, state}
          end

        [_ | _] ->
          # This variable and the remaining ones appear in more than
          # two equations.
          {:halt, state}
      end
    end)
  end

  defp peel_leaf({equations, solutions}, var, eq_id) do
    case equations do
      %{^eq_id => {terms, value}} ->
        {{n, ^var}, terms} = List.keytake(terms, var, 1)

        solution = normalize({{-n, var}, terms, neg(value)})
        solutions = Map.put(solutions, var, solution)
        equations = Map.delete(equations, eq_id)

        {equations, solutions}

      %{} ->
        # This equation has already been peeled.
        nil
    end
  end

  defp sub_equations({equations, solutions}, var, id1, id2) do
    case equations do
      %{^id1 => {terms1, value1}, ^id2 => {terms2, value2}} ->
        set1 = MapSet.new(get_vars(terms1))
        set2 = MapSet.new(get_vars(terms2))
        intersection = MapSet.intersection(set1, set2)
        union = MapSet.union(set1, set2)

        if MapSet.size(union) - MapSet.size(intersection) > 2 do
          nil
        else
          # Most of the variables are common -- subtract the equations.

          {n1, _} = List.keyfind(terms1, var, 1)
          {n2, _} = List.keyfind(terms2, var, 1)

          terms = mul_terms(terms1, n2) ++ mul_terms(terms2, -n1)
          value = sub(mul(n2, value1), mul(n1, value2))

          equations = update_equation(equations, id1, {terms, value})

          case terms2 do
            [_, _] ->
              peel_leaf({equations, solutions}, var, id2)

            _ ->
              {equations, solutions}
          end
        end

      %{} ->
        # At least one of the equations was a leaf and has already been peeled.
        nil
    end
  end

  defp update_equation(equations, eq_id, eq) do
    case normalize(eq) do
      {[], {0, 0}} ->
        Map.delete(equations, eq_id)

      {[], nonzero} ->
        raise "inconsistent system: {0, 0} == #{nonzero}"

      {terms, value} ->
        Map.put(equations, eq_id, {terms, value})
    end
  end

  defp get_vars(terms) do
    Enum.map(terms, &elem(&1, 1))
  end

  defp mul_terms(terms, n) do
    for {m, v} <- terms, do: {m * n, v}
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
          # c2 = -a + c1 * b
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
    end)
    |> Enum.map(fn {terms, value} ->
      terms = Enum.sort_by(terms, &elem(&1, 1))

      case terms do
        [{n, _} | _] when n < 0 ->
          terms = mul_terms(terms, -1)
          {terms, neg(value)}

        _ ->
          {terms, value}
      end
    end)
  end

  # Removing irrelevant equations is not necessary for correctness, but
  # it speeds up part 1 quite a bit (solving for SHOVEL).
  defp relevant_equations(input, var) do
    {result, _} = do_relevant_equations(input, var, MapSet.new(), [])
    Enum.uniq(result)
  end

  defp do_relevant_equations(input, next, seen, result) do
    if MapSet.member?(seen, next) do
      {result, seen}
    else
      seen = MapSet.put(seen, next)

      Enum.filter(input, fn {terms, _} ->
        Enum.any?(terms, &(elem(&1, 1) == next))
      end)
      |> then(fn new ->
        result = new ++ result

        for({terms, _} <- new, {_, var} <- terms, do: var)
        |> Enum.reduce({result, seen}, fn var, {result, seen} ->
          do_relevant_equations(input, var, seen, result)
        end)
      end)
    end
  end

  defp fixpoint(f, input) do
    case f.(input) do
      ^input -> input
      input -> fixpoint(f, input)
    end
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

  defp xdiv(a, b) do
    case div(a, b) do
      q when b * q == a -> q
      _ -> raise "inexact division #{a}/#{b}"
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

  ## Functions for debugging.

  def print_vars(vars) do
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

  def print_equations(equations) do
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

  def print_solutions(solutions) do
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
end
