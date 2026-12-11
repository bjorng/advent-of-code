defmodule Day11 do
  def part1(input) do
    prog =
      parse(input)
      |> opt()
      |> make_tree
#      |> tap(&:io.format("~p\n", [&1]))

    eval(prog, 2026)
  end

  defp eval(:acc, acc), do: acc
  defp eval({op, a, b}, acc) do
    args = Enum.map([a, b], &eval(&1, acc))
    apply(:erlang, op, args)
  end
  defp eval({rel_op, a, b, true_val, false_val}, acc) do
    IO.inspect a, label: :a
    IO.inspect b, label: :b
    IO.inspect true_val, label: :true_val
    IO.inspect false_val, label: :false_val
    args = Enum.map([a, b], &eval(&1, acc))
    if apply(:erlang, rel_op, args) do
      eval(true_val, acc)
    else
      eval(false_val, acc)
    end
  end
  defp eval(int, _acc) when is_integer(int), do: int

  def part2(input) do
    parse(input)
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

  defp opt([i | is]), do: [i | opt(is)]
  defp opt([]), do: []

  defp make_tree(instrs), do: make_tree(instrs, :acc)

  defp make_tree([{op, a, b, true} | is], acc) do
    [a, b] = eval_args(a, b, acc)
    make_tree(is, {op, a, b})
  end
  defp make_tree([{op, a, b, {cnd, c, d}} | is], acc) do
    [a, b] = eval_args(a, b, acc)
    [c, d] = eval_args(c, d, acc)
    {cnd, c, d, make_tree(is, {op, a, b}), make_tree(is, acc)}
  end
  defp make_tree([], acc), do: acc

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
