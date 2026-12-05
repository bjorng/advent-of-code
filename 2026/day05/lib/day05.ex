defmodule Day05 do
  def part1(input) do
    solve(input, 3)
  end

  def part2(input) do
    solve(input, nil)
  end

  defp solve(input, n) do
    state = 0

    parse(input)
    |> press(state, MapSet.new(), n)
    |> Enum.sum()
  end

  defp press(_buttons, _state, numbers, 0), do: numbers

  defp press(buttons, state, numbers, n) do
    press_one(buttons, buttons, state, numbers, n)
  end

  defp press_one([], _all_buttons, _state, numbers, _n), do: numbers

  defp press_one([button | buttons], all_buttons, state, numbers, n) do
    new_state = limit(n, state, press_button(button, state))

    case n === nil and MapSet.member?(numbers, new_state) do
      true ->
        press_one(buttons, all_buttons, state, numbers, n)

      false ->
        numbers = MapSet.put(numbers, new_state)

        numbers =
          if n === nil do
            press(all_buttons, new_state, numbers, n)
          else
            press(all_buttons, new_state, numbers, n - 1)
          end

        press_one(buttons, all_buttons, state, numbers, n)
    end
  end

  defp limit(n, state, new_state) do
    if n === nil and new_state > 9999, do: state, else: new_state
  end

  defp press_button(button, state) do
    case button do
      :oct ->
        Integer.to_string(state, 8)
        |> String.to_integer()

      :bksp ->
        div(state, 10)

      {:*, int} ->
        state * int

      {:div, int} ->
        div(state, int)

      {:replace, a, b} ->
        Integer.to_string(state)
        |> String.replace(a, b)
        |> String.to_integer()

      {:digit, digit} ->
        state * 10 + digit
    end
  end

  defp parse(input) do
    input
    |> hd
    |> String.split(" ", trim: true)
    |> Enum.map(&parse_button/1)
  end

  defp parse_button("[" <> rest) do
    case rest do
      "oct]" ->
        :oct

      "bksp]" ->
        :bksp

      "*" <> rest ->
        {int, "]"} = Integer.parse(rest)
        {:*, int}

      "/" <> rest ->
        {int, "]"} = Integer.parse(rest)
        {:div, int}

      _ ->
        case Integer.parse(rest) do
          {a, "->" <> rest} ->
            {b, "]"} = Integer.parse(rest)
            {:replace, Integer.to_string(a), Integer.to_string(b)}

          {digit, "]"} ->
            {:digit, digit}
        end
    end
  end
end
