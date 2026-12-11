defmodule Day11 do
  def part1(input) do
    prog =
      parse(input)
      |> opt()

    solve(prog, 2026)
  end

  def part2(input) do
    prog =
      parse(input)
      |> opt

    Process.put(:prog, prog)

    Enum.reverse(prog)
    |> rev_solve(2026)
    |> Enum.sort()
    |> Enum.dedup()
    |> Enum.count()
  end

  defp solve(prog, location) do
    Enum.reduce(prog, location, &eval_one/2)
  end

  defp rev_solve([], acc) do
    prog = Process.get(:prog)

    case solve(prog, acc) do
      2026 -> [acc]
      _ -> []
    end
  end

  defp rev_solve([{true, {:-, a, :acc}} | instrs], acc) do
    prev_acc = a - acc

    rev_solve(instrs, prev_acc)
  end

  defp rev_solve([{{rel_op, :acc, c}, {:-, a, :acc}} | instrs], acc) do
    prev_acc = a - acc

    rev_solve(instrs, acc) ++
      if apply(:erlang, rel_op, [prev_acc, c]) do
        rev_solve(instrs, prev_acc)
      else
        []
      end
  end

  defp rev_solve([{true, {:+, :acc, a}} | instrs], acc) do
    prev_acc = acc - a

    rev_solve(instrs, prev_acc)
  end

  defp rev_solve([{{rel_op, :acc, c}, {:+, :acc, a}} | instrs], acc) do
    prev_acc = acc - a

    rev_solve(instrs, acc) ++
      if apply(:erlang, rel_op, [prev_acc, c]) do
        rev_solve(instrs, prev_acc)
      else
        []
      end
  end

  defp opt([{true, {:-, a, :acc}}, {true, {:-, b, :acc}} | is]) do
    opt([{true, {:+, :acc, b - a}} | is])
  end

  defp opt([{true, {:-, a, :acc}}, {true, {:+, :acc, b}} | is]) do
    opt([{true, {:-, a + b, :acc}} | is])
  end

  defp opt([{true, {:+, :acc, a}}, {true, {:-, b, :acc}} | is]) do
    opt([{true, {:-, b - a, :acc}} | is])
  end

  defp opt([{true, {:+, :acc, a}}, {true, {:+, :acc, b}} | is]) do
    opt([{true, {:+, :acc, a + b}} | is])
  end

  defp opt([i | is]), do: [i | opt(is)]
  defp opt([]), do: []

  defp eval_one({cnd, {op, arg1, arg2}}, acc) do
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

      {cnd, {op, arg1, arg2}}
    end)
  end
end
