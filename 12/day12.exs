defmodule Day12 do
    def solve(input) do
        {map, _, _} = input
            |> String.graphemes
            |> Enum.reduce({%{}, 0, 0}, fn
                    "\n", {map, _, row} -> {map, 0, row+1}
                    plant, {map, col, row} -> {Map.put(map, {col, row}, plant), col+1, row}
                end)
        Enum.reduce(map, {0,0,MapSet.new}, fn {coord, plant}, {acc1, acc2, checked} ->
            if MapSet.member?(checked, coord) do
                {acc1, acc2, checked}
            else
                {perimeter, region} = find_region(coord, plant, map, MapSet.new([coord]))
                {perimeter * MapSet.size(region) + acc1, get_sides(region)*MapSet.size(region) + acc2, MapSet.union(checked, region)}
            end
        end)
    end

    defp find_region({x,y}, plant, map, checked) do
        Enum.reduce([{x,y-1},{x+1,y},{x,y+1},{x-1,y}], {0, checked}, fn coord, {acc, region} ->
            if MapSet.member?(region, coord) do
                {acc, region}
            else
                case Map.get(map, coord) do
                    ^plant ->
                        {per, reg} = find_region(coord, plant, map, MapSet.put(region, coord))
                        {acc+per, reg}
                    _ -> {acc+1, region}
                end
            end
        end)
    end

    defp get_sides(region_set) do
        edges = MapSet.to_list(region_set)
        |> Enum.reduce(%{up: [], right: [], down: [], left: []}, fn {x,y}, acc ->
                acc
                |> add_boundary(:up, {x,y}, {x,y-1}, region_set)
                |> add_boundary(:right, {x,y}, {x+1,y}, region_set)
                |> add_boundary(:down, {x,y}, {x,y+1}, region_set)
                |> add_boundary(:left, {x,y}, {x-1,y}, region_set)
            end)
        right = Enum.reduce(Map.get(edges, :right) |> Enum.sort, {0,nil,nil}, fn
                {x,y}, {acc, x, y_prev} when y == y_prev+1 -> {acc, x,y}
                {x,y}, {acc, _, _} -> {acc+1, x, y}
            end) |> elem(0)
        left = Enum.reduce(Map.get(edges, :left) |> Enum.sort, {0,nil,nil}, fn
                {x,y}, {acc, x, y_prev} when y == y_prev+1 -> {acc, x,y}
                {x,y}, {acc, _, _} -> {acc+1, x, y}
            end) |> elem(0)
        up = Map.get(edges, :up)
            |> Enum.sort(fn {x1, y1}, {x2, y2} -> if y1 != y2, do: y1 <= y2, else: x1 <= x2 end)
            |> Enum.reduce({0,nil,nil}, fn
                    {x,y}, {acc, x_prev, y} when x == x_prev+1 -> {acc, x, y}
                    {x,y}, {acc, _, _} -> {acc+1, x, y}
                end) |> elem(0)
        down = Map.get(edges, :down)
            |> Enum.sort(fn {x1, y1}, {x2, y2} -> if y1 != y2, do: y1 <= y2, else: x1 <= x2 end)
            |> Enum.reduce({0,nil,nil}, fn
                    {x,y}, {acc, x_prev, y} when x == x_prev+1 -> {acc, x, y}
                    {x,y}, {acc, _, _} -> {acc+1, x, y}
                end) |> elem(0)
        up+down+left+right
    end

    defp add_boundary(map, direction, coord, neighbour, region_set) do
        if MapSet.member?(region_set, neighbour) do
            map
        else
            Map.update!(map, direction, & [coord | &1])
        end
    end
end

input = Path.join(__DIR__, "input") |> File.read!

{p1,p2,_} = Day12.solve(input)
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
