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
      |> tap(&:io.format("~p\n", [&1]))

    Process.put(:prog, prog)

    Enum.reverse(prog)
    |> rev_solve(2026)
    |> Enum.sort()
    |> Enum.dedup()
    |> Enum.filter(&(solve(prog, &1) == 2026))
    |> Enum.count()
  end

  defp solve(prog, location) do
    Enum.reduce(prog, location, &eval_one/2)
  end

  defp rev_solve([], acc) do
    prog = Process.get(:prog)
    case solve(prog, acc) do
      2026 -> [acc]
      other ->
#        IO.puts "#{acc} -> #{other}\n"
      []
    end
  end

  defp rev_solve([{:-, a, :acc, true} | instrs], acc) do
    prev_acc = a - acc

    rev_solve(instrs, prev_acc)
  end

  defp rev_solve([{:-, a, :acc, {rel_op, :acc, c}} | instrs], acc) do
    prev_acc = a - acc

    rev_solve(instrs, acc) ++
      if apply(:erlang, rel_op, [prev_acc, c]) do
        rev_solve(instrs, prev_acc)
      else
        []
      end
  end

  defp rev_solve([{:+, :acc, a, true} | instrs], acc) do
    prev_acc = acc - a

    rev_solve(instrs, prev_acc)
  end

  defp rev_solve([{:+, :acc, a, {rel_op, :acc, c}} | instrs], acc) do
    prev_acc = acc - a

    rev_solve(instrs, acc) ++
      if apply(:erlang, rel_op, [prev_acc, c]) do
        rev_solve(instrs, prev_acc)
      else
        []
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
