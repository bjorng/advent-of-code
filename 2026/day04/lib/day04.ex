defmodule Day04 do
  def part1(input) do
    parse(input)
    |> Enum.map(fn barcode ->
      search(barcode, barcode, length(barcode), [])
    end)
    |> Enum.sum()
  end

  def part2(input) do
    input = parse(input)
    barcode = List.flatten(input)
    search(barcode, barcode, length(barcode), [])
  end

  defp search(pats, full_pat, result_size, acc) do
    case correctly_printed?(full_pat, acc, result_size) do
      true ->
        length(acc)

      false ->
        case pats do
          [?? | pats] ->
            chars = ~c"roygbv"
            search(pats, full_pat, result_size, [chars | acc])

          [char | pats] ->
            search(pats, full_pat, result_size, [char | acc])
        end
    end
  end

  defp correctly_printed?(_full_pat, [], _result_size), do: false

  defp correctly_printed?(full_pat, prefix, result_size) do
    prefix = Enum.reverse(prefix)
    prefix_len = length(prefix)
    do_correctly_printed?(full_pat, prefix, prefix_len, result_size)
  end

  defp do_correctly_printed?(_full_pat, _prefix, _prefix_len, 0) do
    true
  end

  defp do_correctly_printed?(full_pat, prefix, prefix_len, result_size) do
    n = min(result_size, prefix_len)
    pat = Enum.take(full_pat, n)
    current = Enum.take(prefix, n)

    case matches(pat, current, []) do
      nil ->
        false

      prefix ->
        full_pat = Enum.drop(full_pat, n)
        do_correctly_printed?(full_pat, prefix, prefix_len, result_size - n)
    end
  end

  defp matches([], [], acc), do: Enum.reverse(acc)

  defp matches([?? | pat], [[_ | _] = chars | current], acc) do
    matches(pat, current, [chars | acc])
  end

  defp matches([?? | pat], [char | current], acc) do
    matches(pat, current, [char | acc])
  end

  defp matches([char | pat], [[_ | _] = chars | current], acc) do
    if char in chars do
      matches(pat, current, [char | acc])
    else
      nil
    end
  end

  defp matches([char | pat], [char | current], acc) do
    matches(pat, current, [char | acc])
  end

  defp matches([_ | _], [_ | _], _) do
    nil
  end

  defp parse(input) do
    input
    |> Enum.map(&String.to_charlist/1)
  end
end
