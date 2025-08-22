defmodule Day11 do
    def solve(input) do
        stones = input
            |> String.trim
            |> String.split(" ", trim: true)
            |> Enum.map(&String.to_integer/1)
        #infinite_stones = Stream.iterate(stones, &blink/1) |> Stream.map(&length/1)
        {blink_x_times(stones, 25), blink_x_times(stones, 75)}
        #{infinite_stones |> Enum.at(25), infinite_stones |> Enum.at(75)} #too memory intensive, need to look into how can figure out without actually processing (or at least processing whole input)
    end

    defp blink(stones) do
        Enum.reduce(stones, [], fn
            0, acc -> [1 | acc]
            num, acc ->
                case Integer.digits(num) do
                    y when rem(length(y), 2) == 0 ->
                        {pre, post} = Enum.split(y, div(length(y), 2))
                        [Integer.undigits(post), Integer.undigits(pre) | acc]
                    _ -> [num * 2024 | acc]
                end
        end) #|> Enum.reverse (order doesn't actually change anything)
    end

    defp blink_x_times(stones, x) do
        Enum.reduce(stones, {0, %{}}, fn stone, {acc, memo} ->
                {val, map} = dynamic_blink(stone, x, memo)
                {acc + val, map}
            end)
        |> elem(0)
    end

    defp dynamic_blink(_, 0, memo), do: {1, memo}

    defp dynamic_blink(stone, iter, memo) do
        case Map.get(memo, {stone, iter}) do
            nil ->
                case Map.get(memo, stone) do
                    nil ->
                        case stone do
                            0 ->
                                memo = Map.put(memo, {0,1}, 1)
                                    |> Map.put(1, & dynamic_blink(0, &1+1, &2))
                                    |> Map.put({0,2}, 1)
                                    |> Map.put(2024, & dynamic_blink(0, &1+2, &2))
                                    |> Map.put(0, fn i, map ->
                                            {val1, map1} = dynamic_blink(20, i-3, map)
                                            {val2, map2} = dynamic_blink(24, i-3, map1)
                                            {val1 + val2, map2}
                                        end)
                                dynamic_blink(0, iter, memo)
                            num ->
                                case Integer.digits(num) do
                                    y when rem(length(y), 2) == 0 ->
                                        {pre, post} = Enum.split(y, div(length(y), 2))
                                        memo = Map.put(memo, {num, 1}, 2)
                                            |> Map.put(num, fn i, map ->
                                                    {val1, map1} = dynamic_blink(Integer.undigits(pre), i-1, map)
                                                    {val2, map2} = dynamic_blink(Integer.undigits(post), i-1, map1)
                                                    {val1 + val2, map2}
                                                end)
                                        dynamic_blink(num, iter, memo)
                                    _ ->
                                        memo = Map.put(memo, {num, 1}, 1)
                                            |> Map.put(num, & dynamic_blink(num*2024, &1-1, &2))
                                        dynamic_blink(num, iter, memo)
                                end
                        end
                    func ->
                        {num, map} = func.(iter, memo)
                        {num, Map.put(map, {stone, iter}, num)}
                end
            num -> {num, memo}
        end
    end
end

input = Path.join(__DIR__, "input") |> File.read!
{p1, p2} = Day11.solve(input)
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
