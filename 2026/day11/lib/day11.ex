defmodule Day11 do
  def part1(input) do
    parse(input)
    |> Enum.reduce(2026, &eval_one/2)
  end

  defp eval_one({cnd, {op, arg1, arg2}}, acc) do
    case eval_cond(cnd, acc) do
      true ->
        args = eval_args(arg1, arg2, acc)

        apply(Kernel, op, args)

      false ->
        acc
    end
  end

  defp eval_cond(true, _acc), do: true

  defp eval_cond({op, arg1, arg2}, acc) do
    args = eval_args(arg1, arg2, acc)
    apply(Kernel, op, args)
  end

  defp eval_args(arg1, arg2, acc) do
    Enum.map([arg1, arg2], fn arg ->
      if arg == :acc, do: acc, else: arg
    end)
  end

  def part2(input) do
    parse(input)
    |> Enum.reverse()
    |> rev_solve([2026..2026])
    |> Enum.sum_by(&Range.size(&1))
  end

  defp rev_solve([], acc) do
    acc
  end

  defp rev_solve([{cnd, expr} | instrs], acc) do
    prev_acc = rev_eval(expr, acc)

    acc =
      case cnd do
        true ->
          prev_acc

        {rel_op, :acc, c} ->
          r_union(r_rel_op(acc, invert_op(rel_op), c), r_rel_op(prev_acc, rel_op, c))
      end

    rev_solve(instrs, acc)
  end

  defp rev_eval({:-, a, :acc}, acc), do: r_sub(a, acc)
  defp rev_eval({:+, :acc, a}, acc), do: r_sub(acc, a)

  #
  # The range-handling functions rely on the following invariants:
  #
  # * All ranges have a step of 1.
  # * All ranges are nonempty.
  # * No particular ordering of the ranges within a list is required.
  #

  defp r_sub(ranges, c) when is_list(ranges) and is_integer(c) do
    Enum.map(ranges, fn r -> Range.shift(r, -c) end)
  end

  defp r_sub(c, ranges) when is_list(ranges) and is_integer(c) do
    Enum.map(ranges, fn min..max//1 ->
      (c - max)..(c - min)//1
    end)
  end

  # Compute the union of two lists of ranges, coalescing adjacent
  # or overlapping ranges.
  defp r_union(ranges1, ranges2) do
    (ranges1 ++ ranges2)
    |> Enum.sort()
    |> Enum.reduce([], fn
      r, [] ->
        [r]

      min0..max0//1 = r0, [min1..max1//1 = r1 | acc] ->
        if min0 <= max1 + 1 do
          [min1..max(max0, max1)//1 | acc]
        else
          [r0, r1 | acc]
        end
    end)
  end

  # Retain only values that satisfy the relational condition,
  # shrinking or removing ranges as necessary.
  defp r_rel_op(ranges, rel_op, c) when is_list(ranges) and is_integer(c) do
    {rel_op, c} =
      case rel_op do
        :<= -> {:<, c + 1}
        :> -> {:>=, c + 1}
        _ -> {rel_op, c}
      end

    Enum.reduce(ranges, [], fn min..max//1 = range, acc ->
      cond do
        c in range ->
          {r1, r2} = Range.split(range, c - min)
          r = if rel_op == :<, do: r1, else: r2
          if Range.size(r) == 0, do: acc, else: [r | acc]

        rel_op == :< ->
          if max < c, do: [range | acc], else: acc

        rel_op == :>= ->
          if min >= c, do: [range | acc], else: acc
      end
    end)
  end

  defp invert_op(:<), do: :>=
  defp invert_op(:>), do: :<=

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

      {cnd, {op, arg1, arg2}}
    end)
  end
end
