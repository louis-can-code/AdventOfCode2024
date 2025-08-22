defmodule Day14 do
    def solve(input) do
        robots = input |> Enum.map(fn line ->
                [px,py,vx,vy] = Regex.scan(~r/p=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)/, line)
                    |> hd
                    |> tl
                    |> Enum.map(&String.to_integer(&1))
                {{px,py},{vx,vy}}
            end)
        p1 = robots
            |> Enum.reduce({0,0,0,0}, fn rob, {q1,q2,q3,q4} ->
                    case future_pos(rob, 100) do
                        {50,_} -> {q1,q2,q3,q4}
                        {_,51} -> {q1,q2,q3,q4}
                        {x,y} when x < 50 ->
                            if y < 51, do: {q1+1,q2,q3,q4}, else: {q1,q2+1,q3,q4}
                        {_,y} ->
                            if y < 51, do: {q1,q2,q3+1,q4}, else: {q1,q2,q3,q4+1}
                    end
                end)
            |> then(fn {q1,q2,q3,q4} -> q1*q2*q3*q4 end)

        p2 = Stream.iterate({0, false}, fn {i, _} -> {i+1, get_robot_positions(robots, i+1) |> robots_form_region?} end)
            |> Stream.filter(fn {_, x} -> x end)
            |> Enum.at(0)
            |> elem(0)

        display_state(get_robot_positions(robots, p2))

        {p1, p2}
    end

    defp display_state(robot_positions) do
        grid = for row <- 0..102, col <- 0..100, into: %{} do
            {{col, row}, "."}
        end
        grid = Enum.reduce(robot_positions, grid, fn {x,y}, acc -> Map.put(acc, {x,y}, "█") end)
        for row <- 0..102 do
            for col <- 0..100, do: IO.write(Map.get(grid,{col,row}))
            IO.write("\n")
        end
    end

    defp robots_form_region?(robot_positions) do
        grid = for row <- 0..102, col <- 0..100, into: %{} do
                {{col, row}, "."}
            end
        grid = Enum.reduce(robot_positions, grid, fn {x,y}, acc -> Map.put(acc, {x,y}, "█") end)
        start_pos = hd(robot_positions)
        MapSet.difference(MapSet.new(robot_positions), find_region(start_pos, grid, MapSet.new))
        |>then( & MapSet.size(&1) < 300)
    end

    defp find_region({x,y}, map, checked) do
        Enum.reduce([{x,y-1},{x+1,y},{x,y+1},{x-1,y}], checked, fn coord, region ->
            if MapSet.member?(region, coord) do
                region
            else
                case Map.get(map, coord) do
                    "█" -> find_region(coord, map, MapSet.put(region, coord))
                    _ -> region
                end
            end
        end)
    end

    defp get_robot_positions(robots, seconds) do
        Enum.map(robots, & future_pos(&1, seconds))
    end

    defp future_pos({{posx, posy}, {velx, vely}}, iter) do
        newx = case Integer.mod(posx + velx*iter, xbound()) do
                val when val < 0 -> xbound() + val
                val -> val
            end
        newy = case Integer.mod(posy + vely*iter, ybound()) do
                val when val < 0 -> ybound() + val
                val -> val
            end
        {newx, newy}
    end

    defp xbound(), do: 101
    defp ybound(), do: 103
end

input = Path.join(__DIR__, "input") |> File.stream!

{p1, p2} = input
    |> Day14.solve

IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
