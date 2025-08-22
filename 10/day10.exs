defmodule Day10 do
    def solve(input) do
        {map, trailpoints,_,_} = String.graphemes(input)
            |> Enum.reduce({%{}, [], 0, 0}, fn
                    "\n", {map, tps, _, row} -> {map, tps, 0, row+1}
                    "0", {map, tps, col, row} -> {Map.put(map, {col,row}, 0), [{col,row}|tps], col+1, row}
                    num, {map, tps, col, row} -> {Map.put(map, {col,row}, String.to_integer(num)), tps, col+1, row}
                end)
        trailpoints
        |> Task.async_stream(& find_score_and_rating(&1, map))
        |> Enum.reduce({0,0}, fn {_, {score, rating}}, {acc1, acc2} -> {acc1 + score, acc2 + rating} end)
    end

    defp find_score_and_rating(trailpoint, map) do
        {endpoints, rating} = find_endpoints_and_trails(trailpoint, map, 0)
        {endpoints |> MapSet.size, rating}
    end

    defp find_endpoints_and_trails({x,y}, map, 8) do
        Enum.reduce([{x,y-1},{x+1,y},{x,y+1},{x-1,y}], {MapSet.new, 0}, fn i, {acc1, acc2} ->
            case Map.get(map, i) do
                9 -> {MapSet.put(acc1, i), acc2+1}
                _ -> {acc1, acc2}
            end
        end)
    end

    defp find_endpoints_and_trails({x,y}, map, height) do
        goal = height+1
        Enum.reduce([{x,y-1},{x+1,y},{x,y+1},{x-1,y}], {MapSet.new, 0}, fn i, {acc1, acc2} ->
            case Map.get(map, i) do
                ^goal ->
                    {endpoints, trails} = find_endpoints_and_trails(i, map, goal)
                    {MapSet.union(acc1, endpoints), acc2 + trails}
                _ -> {acc1, acc2}
            end
        end)
    end
end

input = Path.join(__DIR__, "input") |> File.read!
{p1,p2} = Day10.solve(input)
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
