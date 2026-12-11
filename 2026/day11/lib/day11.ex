defmodule Day11 do
  def part1(input) do
    parse(input)
  end

  def part2(input) do
    parse(input)
  end

  defp parse(input) do
    input
    |> Enum.map(fn line ->
      ["acc", expr] = String.split(line, " = ")
      expr = String.split(expr, " ")
      expr = Enum.map(expr, fn arg ->
        case Integer.parse(arg) do
          :error ->
            String.to_atom(arg)
          {int, ""} ->
            int
        end
      end)
      [arg1, op, arg2 | cnd] = expr
      cnd = case cnd do
        [] ->
          true
        [:if, a, b, c] ->
          {b, a, c}
      end
      {op, arg1, arg2, cnd}
    end)
  end
end
