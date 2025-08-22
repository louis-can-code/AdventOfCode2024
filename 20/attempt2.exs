defmodule Day20 do
    def solve(input) do
        {race,startp,endp,_,_} = input
            |> String.graphemes
            |> Enum.reduce({%{},nil,nil,0,0}, fn
                "\n", {map,pos1,pos2,_,row} -> {map,pos1,pos2,0,row+1}
                "S", {map,_,pos2,col,row} -> {Map.put(map,{col,row},"S"),{col,row},pos2,col+1,row}
                "E", {map,pos1,_,col,row} -> {Map.put(map,{col,row},"E"),pos1,{col,row},col+1,row}
                char, {map,pos1,pos2,col,row} -> {Map.put(map,{col,row},char),pos1,pos2,col+1,row}
            end)
        fp = first_pass(race, startp, endp)
        p1 = :timer.tc(fn -> cheat_finder(fp, 2, 100) end)
        p2 = :timer.tc(fn -> cheat_finder(fp, 20, 100) end)
        {p1,p2}
    end

    defp first_pass(race, startp, endp), do: first_pass(race, startp, endp, 0)

    defp first_pass(_race, endp, endp, count), do: %{count => endp}

    #get the position at each picosecond of a cheatless race
    defp first_pass(race, startp, endp, count) do
        race = Map.put(race, startp, "A")
        nextp = Enum.reduce_while(adjacency(startp), nil, fn point, acc ->
            case Map.get(race, point) do
                "." -> {:halt, point}
                "E" -> {:halt, point}
                _ -> {:cont, acc}
            end
        end)
        first_pass(race, nextp, endp, count+1)
           |> Map.put(count, startp)
    end

    defp adjacency({x,y}), do: [{x+1,y},{x-1,y},{x,y+1},{x,y-1}]

    defp l1_norm({x1,y1},{x2,y2}), do: abs(x1-x2) + abs(y1-y2)

    def cheat_finder(race_map, cheat_time, min_time_save) do
        #get picoseconds needed for cheatless race
        length = Enum.count(race_map) - 1

        #for each possible start and end point of a cheat (reduce checks by removing trivially invalid cheats)
        #check that the cheat is of a valid time length, and that enough time is saved
        Enum.reduce(0..length-min_time_save, 0, fn x, acc ->
            acc + Enum.reduce(x+min_time_save..length, 0, fn y, acc ->
                dist = l1_norm(Map.get(race_map,x), Map.get(race_map,y))
                if dist <= cheat_time and y - x - dist >= min_time_save do
                    acc + 1
                else
                    acc
                end
            end)
        end)
    end
end



input = Path.join(__DIR__, "input") |> File.read!

{{t1,p1},{t2,p2}} = input |> Day20.solve
IO.puts("Part one:\n#{p1}\ntook #{t1/1000}ms\n\nPart two:\n#{p2}\ntook #{t2/1000}ms")
