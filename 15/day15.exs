defmodule Day15 do
    def solve1(input) do
        {map,start_pos,directions_rev,_,_} = input
            |> String.graphemes
            |> Enum.reduce({%{},{0,0},[],0,0}, fn
                    "\n", {grid,pos,moves,_,row} -> {grid,pos,moves,0,row+1}
                    "@", {grid,_,_,col,row} -> {Map.put(grid,{col,row},"@"),{col,row},[],col+1,row}
                    ".", {grid,pos,_,col,row} -> {Map.put(grid,{col,row},"."),pos,[],col+1,row}
                    "O", {grid,pos,_,col,row} -> {Map.put(grid,{col,row},"O"),pos,[],col+1,row}
                    "#", {grid,pos,_,col,row} -> {Map.put(grid,{col,row},"#"),pos,[],col+1,row}
                    dir, {grid,pos,list,_,_} -> {grid,pos,[dir | list],0,0}
                end)
        directions = directions_rev |> Enum.reverse

        {_,moved} = Enum.reduce(directions, {start_pos, map}, fn dir, {pos, acc} -> move(pos, dir, acc) end)
        Enum.reduce(moved, 0, fn {{x,y}, char}, acc -> if char == "O", do: acc + (100*y) + x, else: acc end)
    end

    def solve2(input) do
        {map,start_pos,directions_rev,_,_} = input
            |> String.graphemes
            |> Enum.reduce({%{},{0,0},[],0,0}, fn
                    "\n", {grid,pos,moves,_,row} -> {grid,pos,moves,0,row+1}
                    "@", {grid,_,_,col,row} -> {Map.put(grid,{col,row},"@") |> Map.put({col+1,row},"."),{col,row},[],col+2,row}
                    ".", {grid,pos,_,col,row} -> {Map.put(grid,{col,row},".") |> Map.put({col+1,row},"."),pos,[],col+2,row}
                    "O", {grid,pos,_,col,row} -> {Map.put(grid,{col,row},"[") |> Map.put({col+1,row},"]"),pos,[],col+2,row}
                    "#", {grid,pos,_,col,row} -> {Map.put(grid,{col,row},"#") |> Map.put({col+1, row},"#"),pos,[],col+2,row}
                    dir, {grid,pos,list,_,_} -> {grid,pos,[dir | list],0,0}
                end)
        directions = directions_rev |> Enum.reverse

        {_,moved} = Enum.reduce(directions, {start_pos, map}, fn dir, {pos, acc} -> move(pos, dir, acc) end)
        for row <- 0..50 do
            for col <- 0..100, do: IO.write(Map.get(moved,{col,row}))
            IO.write("\n")
        end
        Enum.reduce(moved, 0, fn {{x,y}, char}, acc -> if char == "[", do: acc + (100*y) + x, else: acc end)
    end

    defp move(pos, dir, map, char \\ "@") do
        next = coord(pos, dir)
        case Map.get(map, next) do
            "#" -> {pos, map}
            "." -> {next,
                Map.put(map, pos, ".")
                |> Map.put(next, char)}
            "O" ->
                {_, new_map} = move(next, dir, map, "O")
                if Map.get(new_map, next) == "." do
                    {next,
                    Map.put(new_map, pos, ".")
                    |> Map.put(next, char) }
                else
                    {pos, map}
                end
            box -> new_map = move_box(next, dir, map, box)
                if Map.get(new_map, next) == "." do
                    {next,
                    Map.put(new_map, pos, ".")
                    |> Map.put(next, "@") }
                else
                    {pos, map}
                end
        end
    end

    defp move_box(pos, "<", map, box) do
        next = coord(pos, "<")
        case Map.get(map, next) do
            "#" -> map
            "." ->
                Map.put(map, pos, ".")
                |> Map.put(next, box)
            brack ->
                new_map = move_box(next, "<", map, brack)
                if Map.get(new_map, next) == "." do
                    Map.put(new_map, pos, ".")
                    |> Map.put(next, box)
                else
                    map
                end
        end
    end

    defp move_box(pos, ">", map, box) do
        next = coord(pos, ">")
        case Map.get(map, next) do
            "#" -> map
            "." ->
                Map.put(map, pos, ".")
                |> Map.put(next, box)
            brack ->
                new_map = move_box(next, ">", map, brack)
                if Map.get(new_map, next) == "." do
                    Map.put(new_map, pos, ".")
                    |> Map.put(next, box)
                else
                    map
                end
        end
    end

    defp move_box({x,y}, dir, map, "[") do
        right = {x+1,y}
        {nextl,nextr} = {coord({x,y}, dir), coord(right, dir)}
        case {Map.get(map, nextl), Map.get(map, nextr)} do
            {"#", _} -> map
            {_, "#"} -> map
            {"]","["} ->
                new_map = move_box(nextl, dir, map, "]")
                if Map.get(new_map, nextl) == "." do
                    newer_map = move_box(nextr, dir, new_map, "[")
                    if Map.get(newer_map, nextr) == "." do
                        Map.put(newer_map, nextl, "[")
                        |> Map.put(nextr, "]")
                        |> Map.put(right, ".")
                        |> Map.put({x,y}, ".")
                    else
                        map
                    end
                else
                    map
                end
            {"]", _} ->
                new_map = move_box(nextl, dir, map, "]")
                if Map.get(new_map, nextl) == "." do
                    Map.put(new_map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(right, ".")
                    |> Map.put({x,y}, ".")
                else
                    map
                end
            {_, "["} ->
                new_map = move_box(nextr, dir, map, "[")
                if Map.get(new_map, nextr) == "." do
                    Map.put(new_map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(right, ".")
                    |> Map.put({x,y}, ".")
                else
                    map
                end
            {"[","]"} ->
                new_map = move_box(nextl, dir, map, "[")
                if Map.get(new_map, nextr) == "." do
                    Map.put(new_map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(right, ".")
                    |> Map.put({x,y}, ".")
                else
                    map
                end
            _ -> Map.put(map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(right, ".")
                    |> Map.put({x,y}, ".")
        end
    end

    defp move_box({x,y}, dir, map, "]") do
        left = {x-1,y}
        {nextl,nextr} = {coord(left, dir), coord({x,y}, dir)}
        case {Map.get(map, nextl), Map.get(map, nextr)} do
            {"#", _} -> map
            {_, "#"} -> map
            {"]","["} ->
                new_map = move_box(nextl, dir, map, "]")
                if Map.get(new_map, nextl) == "." do
                    newer_map = move_box(nextr, dir, new_map, "[")
                    if Map.get(newer_map, nextr) == "." do
                        Map.put(newer_map, nextl, "[")
                        |> Map.put(nextr, "]")
                        |> Map.put(left, ".")
                        |> Map.put({x,y}, ".")
                    else
                        map
                    end
                else
                    map
                end
            {"]", _} ->
                new_map = move_box(nextl, dir, map, "]")
                if Map.get(new_map, nextl) == "." do
                    Map.put(new_map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(left, ".")
                    |> Map.put({x,y}, ".")
                else
                    map
                end
            {_, "["} ->
                new_map = move_box(nextr, dir, map, "[")
                if Map.get(new_map, nextr) == "." do
                    Map.put(new_map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(left, ".")
                    |> Map.put({x,y}, ".")
                else
                    map
                end
            {"[","]"} ->
                new_map = move_box(nextl, dir, map, "[")
                if Map.get(new_map, nextr) == "." do
                    Map.put(new_map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(left, ".")
                    |> Map.put({x,y}, ".")
                else
                    map
                end
            _ -> Map.put(map, nextl, "[")
                    |> Map.put(nextr, "]")
                    |> Map.put(left, ".")
                    |> Map.put({x,y}, ".")
        end
    end

    defp coord({x,y}, "^"), do: {x,y-1}
    defp coord({x,y}, ">"), do: {x+1,y}
    defp coord({x,y}, "<"), do: {x-1,y}
    defp coord({x,y}, "v"), do: {x,y+1}
end

input = Path.join(__DIR__, "input") |> File.read!
p1 = input |> Day15.solve1
p2 = input |> Day15.solve2
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
