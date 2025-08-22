defmodule Day8 do
    def solve(input) do
        {frequencies, _, bound} = input |> process_input
        #for each frequency, reduce to a set of antinodes and union with antinodes found so far
        #MapSet to ensure no duplicate locations
        p1 = Enum.reduce(frequencies, MapSet.new, fn freq, acc ->
                MapSet.union(acc, reduce_freq(MapSet.new, elem(freq, 1), bound, &find_antinodes/3))
            end) |> MapSet.size

        p2 = Enum.reduce(frequencies, MapSet.new, fn freq,acc ->
                MapSet.union(acc, reduce_freq(MapSet.new, elem(freq, 1), bound, &find_antinodes_line/3))
            end) |> MapSet.size
        {p1, p2}
    end

    defp process_input(input) do
        input
        |> String.graphemes
        |> Enum.reduce({%{}, 0, 0}, fn
                ".", {acc, col, row} -> {acc, col+1, row}
                "\n", {acc, _, row} -> {acc, 0, row+1}
                char, {acc, col, row} ->
                    {Map.update(acc, char, [{col, row}], & [{col,row} | &1]), col+1, row}
            end)
    end

    defp reduce_freq(antinodes, [_], _, _), do: antinodes

    defp reduce_freq(antinodes, [antenna | rest], bound, func) do
        Enum.reduce(rest, antinodes, fn i, acc ->
            for antinode <- func.(antenna, i, bound), reduce: acc do
                acc -> MapSet.put(acc, antinode)
            end
        end) |> reduce_freq(rest, bound, func)
    end

    defp find_antinodes_line({x,_}, {x,_}, bound), do: for y <- 0..bound-1, do: {x,y}
    defp find_antinodes_line({_,y}, {_,y}, bound), do: for x <- 0..bound-1, do: {x,y}

    #could restructure in some way that finds first valid coord in range
    #then steps by grad denominator to find rest in range
    #would mean only bound/step checks are made
    defp find_antinodes_line({x1,y1}, {x2, y2}, bound) do
        grad = if x1>x2, do: {y1-y2, x1-x2}, else: {y2-y1, x2-x1}
        c_num = abs(grad |> elem(1)) * y1 - (grad |> elem(0)) * x1
        Enum.reduce_while(0..bound-1, [], fn x, acc ->
            y_num = elem(grad, 0) * x + c_num
            case div(y_num, elem(grad, 1)) do
                y when y >= 0 and y < bound ->
                    if rem(y_num, elem(grad, 1)) == 0 do
                        {:cont, [{x,y}|acc]}
                    else
                        {:cont, acc}
                    end
                #could halt early dependent on gradient, y, and y-intercept
                _ -> {:cont, acc}
            end
        end)
    end

    defp find_antinodes({x1, y1}, {x2, y2}, bound) do
        xdiff = abs(x1-x2)
        ydiff = abs(y1-y2)
        {x1, x2} = case {x1, x2} do
                _ when x1 < x2 -> {x1 - xdiff, x2 + xdiff}
                _ -> {x1 + xdiff, x2 - xdiff}
            end
        {y1, y2} = case {y1, y2} do
                _ when y1 < y2 -> {y1 - ydiff, y2 + ydiff}
                _ -> {y1 + ydiff, y2 - ydiff}
            end
        case {x1 < bound && x1 >= 0 && y1 < bound && y1 >= 0, x2 < bound && x2 >= 0 && y2 < bound && y2 >= 0} do
            {true, true} -> [{x1,y1}, {x2,y2}]
            {true, _} -> [{x1,y1}]
            {_, true} -> [{x2,y2}]
            _ -> []
        end
    end
end

Path.join(__DIR__, "input") |> File.read!
|> Day8.solve
|> then(&IO.puts("Part one:\n#{elem(&1,0)}\nPart two:\n#{elem(&1,1)}"))
