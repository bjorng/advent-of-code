defmodule Day11 do
  def part1(input) do
    prog = parse(input)
    Enum.reduce(prog, 2026, &eval_one/2)
  end

  def part2(input) do
    parse(input)
  end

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
