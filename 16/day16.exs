defmodule Day16 do
    def solve(input) do
        #don't actually need to store the walls ('#'), but will so is clear when printing the maze
        {maze,{start,dir},endp,_,_} = input
            |> String.graphemes
            |> Enum.reduce({%{},nil,nil,0,0}, fn
                    "\n", {map,pos1,pos2,_,row} -> {map,pos1,pos2,0,row+1}
                    "S", {map,_,pos2,col,row} -> {Map.put(map,{col,row},"S"),{{col,row},:>},pos2,col+1,row}
                    "E", {map,pos1,_,col,row} -> {Map.put(map,{col,row},"E"),pos1,{col,row},col+1,row}
                    char, {map,pos1,pos2,col,row} -> {Map.put(map,{col,row},char),pos1,pos2,col+1,row}
                end)
        best_maze = bfs_for_score(maze,start,dir)
        p1 = best_maze |> Map.get(endp)
        p2 = find_good_seats(best_maze, endp)
        {p1,p2}
    end

    defp find_good_seats(scores, endp) do
        #starting at end point, follow all adjacent squares that are lower
        #score than the current one until reach start point (score 0)
        #keep track of visited points, pass onto other paths when path splits
            visited = MapSet.new([endp])
        case Map.get(scores, endp) do
            0 -> 1
            val ->
                neighbours(endp)
                |> Enum.filter(fn {coord, _dir} ->
                        s = Map.get(scores, coord)
                        s != nil && s < val
                    end)
                |> Enum.reduce(visited, fn {coord, dir}, acc ->
                        if MapSet.member?(acc, coord) do
                            acc
                        else
                            new_visited = find_good_seats_loop(scores, coord, dir, acc)
                            MapSet.union(visited,new_visited)
                        end
                    end)
                |> MapSet.size
        end
    end

    defp find_good_seats_loop(scores, pos, dir, visited) do
        case Map.get(scores, pos) do
            0 -> MapSet.new([pos])
            val ->
                visited = MapSet.put(visited, pos)
                coords(pos,dir)
                |> Enum.filter(fn
                        {coord, ^dir} ->
                            s = Map.get(scores, coord)
                            s != nil && (s < val || s == val + 999)
                        {coord, _} ->
                            s = Map.get(scores, coord)
                            s != nil && s < val
                    end)
                |> Enum.reduce(visited, fn {coord, d}, acc ->
                        if MapSet.member?(acc, coord) do
                            acc
                        else
                            new_visited = find_good_seats_loop(scores,coord,d,acc)
                            MapSet.union(new_visited,acc)
                        end
                    end)
        end
    end

    defp bfs_for_score(maze, pos, dir, score \\ 0, queue \\ {[],[]}, visited \\ %{}) do
        case Map.get(visited, pos) do
            val when val != nil and val <= score ->
                case pop(queue) do
                    nil -> visited
                    {queue,{next_pos, next_dir, next_score}} ->
                        bfs_for_score(maze, next_pos, next_dir, next_score, queue, visited)
                end
            _ ->
                visited = Map.put(visited, pos, score)
                queue = coords(pos,dir)
                    |> Enum.filter(fn {coord,_} -> Map.get(maze,coord) != "#" end)
                    |> Enum.reduce(queue, fn
                        {coord, ^dir}, acc -> put(acc, {coord, dir, score+1})
                        {coord, d}, acc -> put(acc, {coord, d, score+1001})
                    end)

                case pop(queue) do
                    nil -> visited
                    {queue,{next_pos, next_dir, next_score}} ->
                        bfs_for_score(maze, next_pos, next_dir, next_score, queue, visited)
                end
        end
    end

    #{ahead, left, right}
    defp coords({x,y},:^), do: [{{x,y-1},:^},{{x-1,y},:<},{{x+1,y},:>}]
    defp coords({x,y},:>), do: [{{x+1,y},:>},{{x,y-1},:^},{{x,y+1},:v}]
    defp coords({x,y},:v), do: [{{x,y+1},:v},{{x+1,y},:>},{{x-1,y},:<}]
    defp coords({x,y},:<), do: [{{x-1,y},:<},{{x,y+1},:v},{{x,y-1},:^}]

    defp neighbours({x,y}), do: [{{x,y-1},:^},{{x+1,y},:>},{{x,y+1},:v},{{x-1,y},:<}]


    #https://vfoley.xyz/functional-queues/
    defp put({enqueue,dequeue}, val) do
        {[val | enqueue], dequeue}
    end

    defp pop({[],[]}), do: nil
    defp pop({queue, []}) do
        dequeue = Enum.reverse(queue)
        {{[],tl(dequeue)}, hd(dequeue)}
    end
    defp pop({enqueue, dequeue}), do: {{enqueue, tl(dequeue)}, hd(dequeue)}
end

input = Path.join(__DIR__, "input") |> File.read!

{p1,p2} = input |> Day16.solve
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
