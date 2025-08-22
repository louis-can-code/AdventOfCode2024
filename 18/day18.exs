defmodule Day18 do
    def solve(input) do
        p1 = shortest_path(input,1024)
        p2 = bin_search(input)
        {p1,p2}
    end

    defp bin_search(input, lower \\ 0, upper \\ 3450)
    defp bin_search(input, lower, upper) when upper - lower <= 1, do: Enum.at(input,upper-1)
    defp bin_search(input, lower, upper) do
        nanoseconds = div(lower + upper, 2)
        case (shortest_path(input, nanoseconds)) do
            nil -> bin_search(input, lower, nanoseconds)
            _ -> bin_search(input, nanoseconds, upper)
        end
    end

    defp shortest_path(input,nanoseconds) do
        grid = for i <- 0..70, j <- 0..70, into: %{}, do: {{i,j}, :free}

        Enum.reduce(Enum.take(input,nanoseconds), grid, fn line, acc ->
            [x,y] = String.trim(line)
                |> String.split(",")
                |> Enum.map(&String.to_integer(&1))
            %{acc | {x,y} => :corrupt}
        end)
        |> bfs({0,0})
        |> Map.get({70,70})
    end

    defp bfs(maze, pos, dist \\ 0, queue \\ :queue.new(), visited \\ %{}) do
        case Map.get(visited, pos) do
            val when val != nil and val <= dist ->
                case :queue.out(queue) do
                    {:empty, _} -> visited
                    {{:value, {next_pos, next_dist}}, queue} ->
                        bfs(maze, next_pos, next_dist, queue, visited)
                end
            _ ->
                visited = Map.put(visited, pos, dist)
                queue = neighbours(pos)
                    |> Enum.filter(fn coord -> Map.get(maze,coord) != :corrupt && Map.get(maze,coord) != nil end)
                    |> Enum.reduce(queue, fn coord, acc ->
                            :queue.in({coord, dist+1}, acc)
                        end)
                case :queue.out(queue) do
                    {:empty, _} -> visited
                    {{:value, {next_pos, next_dist}}, new_queue} ->
                        bfs(maze, next_pos, next_dist, new_queue, visited)
                end
        end
    end
    defp neighbours({x,y}), do: [{x,y-1},{x+1,y},{x,y+1},{x-1,y}]
end

input = Path.join(__DIR__,"input") |> File.stream!
{p1,p2} = input |> Day18.solve
IO.write("Part one:\n#{p1}\n\nPart two:\n#{p2}")
