#load in input as map of coords to location contents
#load start point, marking it with an X
#keep count of number of Xs, current location of guard, and current direction
#once guard leaves bounds, return number of Xs


defmodule Day6 do
    def solve(start_loc, map) do
        move(start_loc, :up, map, 1, 0)
    end

    defp move(loc, facing, map, xs) do
        new_loc = move_coord(facing, loc)
        case Map.fetch(map, new_loc) do
            :error -> xs
            {_, {"X", ^facing}} ->
                :loops
            {_, {"X", _}} ->
                move(new_loc, facing, map, xs)
            {_, "."} ->
                move(new_loc, facing, Map.put(map, new_loc, {"X", facing}), xs+1)
            {_, "#"} ->
                move(loc, rotate(facing), map, xs)
        end
    end
    #also keeps track of potential spots to place loop-causing obstructions
    defp move(loc, facing, map, xs, loop_count) do
        new_loc = move_coord(facing, loc)
        case Map.fetch(map, new_loc) do
            :error -> {xs, loop_count}
            {_, {"X", ^facing}} ->
                :loops
            {_, {"X", _}} ->
                move(new_loc, facing, map, xs, loop_count)
            {_, "."} ->
                case move(loc, rotate(facing), Map.put(map, new_loc, "#"), xs) do
                    :loops -> move(new_loc, facing, Map.put(map, new_loc, {"X", facing}), xs+1, loop_count+1)
                    _ -> move(new_loc, facing, Map.put(map, new_loc, {"X", facing}), xs+1, loop_count)
                end
            {_, "#"} ->
                move(loc, rotate(facing), map, xs, loop_count)
        end
    end

    defp move_coord(:up, {x,y}), do: {x,y-1}
    defp move_coord(:down, {x,y}), do: {x, y+1}
    defp move_coord(:left, {x,y}), do: {x-1, y}
    defp move_coord(:right, {x,y}), do: {x+1, y}

    defp rotate(facing) do
        case facing do
            :up -> :right
            :right -> :down
            :down -> :left
            :left -> :up
        end
    end
end

input = Path.join(__DIR__, "input") |> File.read! |> String.split("", trim: true)

{start_point, patrol, col, row} = input |> Enum.reduce({:unknown, %{}, 0, 0}, fn
        "\n", {strt, acc, _, row} -> {strt, acc, 0, row + 1}
        "^", {_, acc, col, row} -> {{col,row}, Map.put(acc, {col,row}, {"X", :up}), col+1, row}
        char, {strt, acc, col, row} -> {strt, Map.put(acc, {col,row}, char), col+1, row}
    end)
patrol = Map.put(patrol, :bounds, {col, row})


{p1, p2} = Day6.solve(start_point, patrol)
IO.puts("Part one:\n#{p1}")


#part two involves add a # somewhere s.t. it causes the guard to get stuck in a loop
#want to find number of possible locations could place one obstruction to achieve this

#when encounter "#", retract steps until find previous "#" in row/column, or out of bounds
#if facing :up, any state {column of "#" - 1, range of rows from prev calc} while facing :left causes a loop}
IO.puts("\nPart two:\n#{p2}")
