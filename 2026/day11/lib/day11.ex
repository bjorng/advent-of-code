defmodule Day11 do
  import Bitwise

  def part1(input) do
    prog =
      parse(input)
      |> opt()

    #      |> make_tree
    #      |> tap(&:io.format("~p\n", [&1]))
    #      |> simplify_tree
    #      |> tap(&:io.format("~p\n", [&1]))

    Enum.reduce(prog, 2026, &eval_one/2)
  end

  defp eval(:arg, acc), do: acc

  defp eval({op, a, b}, acc) do
    args = Enum.map([a, b], &eval(&1, acc))
    apply(:erlang, op, args)
  end

  defp eval({rel_op, a, b, true_val, false_val}, acc) do
    args = Enum.map([a, b], &eval(&1, acc))

    if apply(:erlang, rel_op, args) do
      eval(true_val, acc)
    else
      eval(false_val, acc)
    end
  end

  defp eval(int, _acc) when is_integer(int), do: int

  def part2(input) do
    prog =
      parse(input)
      |> opt
#      |> tap(&:io.format("~p\n", [&1]))

    solve(prog, 412)

    Enum.reverse(prog)
    |> blarf(2026)
    |> Enum.sort()
    |> Enum.dedup()
    |> Enum.filter(&(solve(prog, &1) == 2026))
    |> Enum.count()
  end

  defp solve(prog, location) do
    Enum.reduce(prog, location, &eval_one/2)
  end

  defp blarf([], acc), do: [acc]

  defp blarf([{:-, a, :acc, true} | instrs], acc) do
    prev_acc =
      a - acc

    blarf(instrs, prev_acc)
  end

  defp blarf([{:-, a, :acc, {rel_op, :acc, c}} | instrs], acc) do
    prev_acc = a - acc

    blarf(instrs, acc) ++
      if apply(:erlang, rel_op, [prev_acc, c]) do
        blarf(instrs, prev_acc)
      else
        []
      end
  end

  defp blarf([{:+, :acc, a, true} | instrs], acc) do
    prev_acc = acc - a

    blarf(instrs, prev_acc)
  end

  defp blarf([{:+, :acc, a, {rel_op, :acc, c}} | instrs], acc) do
    prev_acc =
      acc - a

    blarf(instrs, acc) ++
      if apply(:erlang, rel_op, [prev_acc, c]) do
        blarf(instrs, prev_acc)
      else
        []
      end
  end

  defp simplify_tree(tree) do
    range = [-bsl(1, 64)..bsl(1, 64)]
    simplify_tree(tree, range)
  end

  defp simplify_tree({_rel_op, _a, _b, _c, _d}, []), do: nil

  defp simplify_tree({rel_op, a, b, c, d}, arg) do
    #    IO.inspect {rel_op, a, b, arg}, label: :rel_op
    #    IO.inspect update_range(arg, false, rel_op, b)
    #    c = simplify_tree(c, update_range(arg, false, rel_op, b))
    #    IO.inspect update_range(arg, true, rel_op, b)
    d = simplify_tree(d, update_range(arg, true, rel_op, b))

    cond do
      is_nil(c) and not is_nil(d) -> d
      is_nil(d) and not is_nil(c) -> c
      c != nil and d != nil -> {rel_op, a, b, c, d}
    end

    #    case range_rel_op(rel_op, arg, b) do
    #      true -> c
    #      false -> d
    #      nil -> {rel_op, a, b, c, d}
    #    end
  end

  defp simplify_tree({:+, :arg, a} = tree, _arg) when is_integer(a) do
    tree
  end

  defp simplify_tree({:-, a, :arg} = tree, _arg) when is_integer(a) do
    tree
  end

  defp update_range(arg, negated, op, a) do
    r =
      case op do
        :< when negated -> a..bsl(1, 64)
        :> when negated -> -bsl(1, 64)..a
        :> when not negated -> (a + 1)..bsl(1, 64)
        :< when not negated -> -bsl(1, 64)..(a - 1)
      end

    #    IO.inspect arg, label: :arg
    #    IO.inspect r, label: :r
    res =
      meet_ranges(arg, r)
      |> merge_ranges

    #    |> IO.inspect
    #    :io.nl
    res
  end

  defp meet_ranges([], _r), do: []

  defp meet_ranges([r0 | rs], r) do
    case Range.disjoint?(r0, r) do
      true ->
        #        IO.inspect {r0, r}, label: :disjoint
        meet_ranges(rs, r)

      false ->
        orig_r = r
        r = max(r0.first, r.first)..min(r0.last, r.last)
        #        IO.inspect {r0, orig_r, r}, label: :blurf
        [r | meet_ranges(rs, r)]
    end
  end

  defp range_rel_op(op, [], val), do: nil

  defp range_rel_op(op, arg, val) do
    r1 = hd(arg)
    r2 = List.last(arg)

    cond do
      apply(:erlang, op, [r2.last, val]) -> true
      apply(:erlang, op, [val, r1.first]) -> false
      true -> nil
    end
  end

  defp opt([{:-, a, :acc, true}, {:-, b, :acc, true} | is]) do
    opt([{:+, :acc, b - a, true} | is])
  end

  defp opt([{:-, a, :acc, true}, {:+, :acc, b, true} | is]) do
    opt([{:-, a + b, :acc, true} | is])
  end

  defp opt([{:+, :acc, a, true}, {:-, b, :acc, true} | is]) do
    opt([{:-, b - a, :acc, true} | is])
  end

  defp opt([{:+, :acc, a, true}, {:+, :acc, b, true} | is]) do
    opt([{:+, :acc, a + b, true} | is])
  end

  defp opt([i | is]), do: [i | opt(is)]
  defp opt([]), do: []

  defp make_tree(instrs), do: make_tree(instrs, :arg)

  defp make_tree([{op, a, b, true} | is], acc) do
    [a, b] = eval_args(a, b, acc)
    body = simplify({op, a, b})
    make_tree(is, body)
  end

  defp make_tree([{op, a, b, {cnd, c, d}} | is], acc) do
    [a, b] = eval_args(a, b, acc)
    [c, d] = eval_args(c, d, acc)
    body = simplify({op, a, b})
    simplify({cnd, c, d, make_tree(is, body), make_tree(is, acc)})
  end

  defp make_tree([], acc), do: acc

  defp simplify({:-, {:-, a, :arg}, b}) when is_integer(a) and is_integer(b) do
    simplify({:-, a - b, :arg})
  end

  defp simplify({:-, a, {:-, b, :arg}}) when is_integer(a) and is_integer(b) do
    simplify({:+, :arg, a - b})
  end

  defp simplify({:-, a, {:+, :arg, b}}) when is_integer(a) and is_integer(b) do
    simplify({:-, a - b, :arg})
  end

  defp simplify({:+, {:-, a, :arg}, b}) when is_integer(a) and is_integer(b) do
    simplify({:-, a + b, :arg})
  end

  defp simplify({:+, {:+, :arg, a}, b}) when is_integer(a) and is_integer(b) do
    simplify({:+, :arg, a + b})
  end

  defp simplify({:+, {:+, a, :arg}, b}) when is_integer(a) and is_integer(b) do
    simplify({:+, :arg, a + b})
  end

  defp simplify({op, a, b}) do
    case {simplify(a), simplify(b)} do
      {^a, ^b} ->
        {op, a, b}

      {a, b} ->
        simplify({op, a, b})
    end
  end

  defp simplify({rel_op, {:-, a, :arg}, b, true_val, false_val})
       when is_integer(a) and is_integer(b) do
    rel_op =
      case rel_op do
        :> -> :<
        :< -> :>
      end

    simplify({rel_op, :arg, b - a, true_val, false_val})
  end

  defp simplify({rel_op, {:+, :arg, a}, b, true_val, false_val})
       when is_integer(a) and is_integer(b) do
    simplify({rel_op, :arg, b - a, true_val, false_val})
  end

  defp simplify({:<, :arg, a, {:<, :arg, b, c, d}, false_val})
       when is_integer(a) and is_integer(b) do
    body = if a < b, do: c, else: d
    simplify({:<, :arg, a, body, false_val})
  end

  defp simplify({:<, :arg, a, true_val, {:>, :arg, b, c, _d}})
       when is_integer(a) and is_integer(b) and a >= b do
    simplify({:<, :arg, a, true_val, c})
  end

  defp simplify({:>, :arg, a, {:>, :arg, b, c, d}, false_val})
       when is_integer(a) and is_integer(b) do
    body = if a > b, do: c, else: d
    simplify({:<, :arg, a, body, false_val})
  end

  defp simplify({:<, :arg, a, {:>, :arg, b, _c, d}, false_val})
       when is_integer(a) and is_integer(b) and a < b do
    simplify({:<, :arg, a, d, false_val})
  end

  defp simplify({rel_op, a, b, true_val, false_val}) do
    case {simplify(a), simplify(b), simplify(true_val), simplify(false_val)} do
      {^a, ^b, ^true_val, ^false_val} ->
        {rel_op, a, b, true_val, false_val}

      {a, b, true_val, false_val} ->
        simplify({rel_op, a, b, true_val, false_val})
    end
  end

  defp simplify({rel_op, a, b, true_val, false_val}) do
    {rel_op, a, b, true_val, false_val}
  end

  defp simplify(:arg), do: :arg
  defp simplify(int) when is_integer(int), do: int

  defp eval_one({op, arg1, arg2, cnd}, acc) do
    case eval_cond(cnd, acc) do
      true ->
        args = eval_args(arg1, arg2, acc)

        apply(:erlang, op, args)

      false ->
        acc
    end
  end

  def eval_cond(true, _acc), do: true

  def eval_cond({op, arg1, arg2}, acc) do
    args = eval_args(arg1, arg2, acc)
    apply(:erlang, op, args)
  end

  defp eval_args(arg1, arg2, acc) do
    Enum.map([arg1, arg2], fn arg ->
      if arg == :acc, do: acc, else: arg
    end)
  end

  defp merge_ranges([]), do: []

  defp merge_ranges([r1, r2 | ranges]) do
    cond do
      r1.last + 1 === r2.first ->
        merge_ranges([r1.first..r2.last | ranges])

      r1.last in r2 ->
        merge_ranges([r1.first..r2.last | ranges])

      r1.last > r2.last ->
        merge_ranges([r1 | ranges])

      true ->
        [r1 | merge_ranges([r2 | ranges])]
    end
  end

  defp merge_ranges([range | ranges]) do
    [range | merge_ranges(ranges)]
  end

  defp parse(input) do
    input
    |> Enum.map(fn line ->
      ["acc", expr] = String.split(line, " = ")
      expr = String.split(expr, " ")

      expr =
        Enum.map(expr, fn arg ->
          case Integer.parse(arg) do
            :error ->
              String.to_atom(arg)

            {int, ""} ->
              int
          end
        end)

      [arg1, op, arg2 | cnd] = expr

      cnd =
        case cnd do
          [] ->
            true

          [:if, a, b, c] ->
            {b, a, c}
        end

      {op, arg1, arg2, cnd}
    end)
  end
end
