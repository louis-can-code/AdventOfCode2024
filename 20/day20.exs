defmodule Day20 do
    def solve(input) do
        {race,startp,_endp,_,_} = input
        |> String.graphemes
        |> Enum.reduce({%{},nil,nil,0,0}, fn
                "\n", {map,pos1,pos2,_,row} -> {map,pos1,pos2,0,row+1}
                "S", {map,_,pos2,col,row} -> {Map.put(map,{col,row},"S"),{col,row},pos2,col+1,row}
                "E", {map,pos1,_,col,row} -> {Map.put(map,{col,row},"E"),pos1,{col,row},col+1,row}
                char, {map,pos1,pos2,col,row} -> {Map.put(map,{col,row},char),pos1,pos2,col+1,row}
            end)

        {route, _len} = base_route(race,startp)
        p1 = :timer.tc(fn -> cheat_finder(route, startp) end)
        p2 = :timer.tc(fn -> long_cheat_finder(race, startp, 2, 100) end)
        {p1,p2}
    end

    defp cheat_finder(route, startp) do
        route = Map.put(route, startp, 0)
        walls = walls(route, startp)
        if not MapSet.member?(walls, {12,8}), do: IO.inspect(Map.get(route, {12,8}))
        Enum.reduce(MapSet.to_list(walls), 0, fn coord, acc ->
            neighbours(coord)
            |> Enum.reduce([], fn cd, acc ->
                    case Map.get(route, cd) do
                        {:end, n} -> [n| acc]
                        n when is_integer(n) -> [n| acc]
                        _ -> acc
                    end
                end)
            |> Enum.sort
            |> then(&(for a <- &1, b <- &1, a < b, do: b - a - 2))
            |> Enum.filter(&(&1 >= 100))
            |> length
            |> then(&(acc + &1))
        end)
    end

    #could use info from one cheat to know if cheat to that square exists for nearby start points
    #or even skip checking distance between current and nearby points
    #bcs if point is 10 picoseconds away from another point, any point 10 higher or lower is also within 20 picoseconds
    defp long_cheat_finder(race, startp, time, min_time_save) do
        {costs, len} = route_map(race, startp)
        Enum.reduce(costs, {0,time+min_time_save}, fn
            {count,0} ->
            {count,skip} -> {count, skip-1}
        end)
    end

    defp walls(route, startp, walls \\ MapSet.new()) do
        {new_walls, rest} = neighbours(startp)
            |> Enum.split_with(&(Map.get(route,&1) == "#"))
        walls = MapSet.union(walls, MapSet.new(new_walls))
        next = Enum.reduce_while(rest, {0,nil}, fn coord, {max_val, max} ->
                case Map.get(route, coord) do
                    {:end, _} -> {:halt, :end}
                    n when n > max_val -> {:cont, {n, coord}}
                    _ -> {:cont,{max_val, max}}
                end
            end)
        case next do
            :end -> walls
            {_,coord} -> walls(route,coord, walls)
        end
    end

    defp base_route(race, startp, count \\ 1) do
        Enum.reduce_while(neighbours(startp), race, fn coord, _acc ->
            case Map.get(race, coord) do
                "E" -> {:halt, {Map.put(race, coord, {:end,count}), count}}
                "." -> {:halt, base_route(Map.put(race, coord, count), coord, count+1)}
                _ -> {:cont, :error}
            end
        end)
    end

    defp route(race,startp,route \\ %{}, count \\ 0) do
        route = [startp | route]
        Enum.reduce_while(neighbours(startp), route, fn coord, _acc ->
            case Map.get(race, coord) do
                "E" -> {:halt, {[coord | route], count+1}}
                "." -> {:halt, route_map(Map.put(race, coord, nil), coord, route, count+1)}
                _ -> {:cont, :error}
            end
        end)
    end

    defp neighbours({x,y}), do: [{x,y-1},{x+1,y},{x,y+1},{x-1,y}]
    defp dist({x,y},{u,v}), do: abs(x-u) + abs(y-v)
end

input = Path.join(__DIR__, "input") |> File.read!

{{t1,p1},{t2,p2}} = input |> Day20.solve
IO.puts("Part one:\n#{p1}\ntook #{t1/1000}ms\n\nPart two:\n#{p2}\ntook #{t2/1000}ms")
