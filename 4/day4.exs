input = Path.join(__DIR__, "input") |> File.read!

word_search = String.split(input, "\n", trim: true) |> Enum.map(&String.graphemes/1)

defmodule Day4 do
    def full_search(rows) do
        xmas_search(rows) + xmas_search(diagonal(rows)) + xmas_search(rows |> diagonal |> Enum.map(&Enum.reverse/1)) + xmas_search(rows |> Enum.map(&Enum.reverse/1))+ xmas_search(rows |> Enum.map(&Enum.reverse/1) |> diagonal) + xmas_search(rows |> Enum.map(&Enum.reverse/1) |> diagonal |> Enum.map(&Enum.reverse/1)) + xmas_search(rows |> transpose) + xmas_search(rows |> transpose |> Enum.map(&Enum.reverse/1))
    end

    def xmas_search(rows) do
        rows |> Enum.map(&Enum.reduce(&1, {0, :s}, fn
            "X", {acc, _} -> {acc, :x}
            "M", {acc, :x} -> {acc, :m}
            "A", {acc, :m} -> {acc, :a}
            "S", {acc, :a} -> {acc + 1, :s}
             _,  {acc, _}  -> {acc, :s}
            end)
        ) |> Enum.map(&elem(&1, 0)) |> Enum.sum
    end

    def cross_mas_search(rows) do
        #find "A", keep track of row and column
        #check col-1, col+1 in row above and below
        #with input finds correct answer + 1 (I am unsure as to why)
        rows |> Enum.slice(1..-2) |> Enum.reduce({0,1}, fn row, {count,row_idx} ->
            {elem(Enum.reduce(row, {0,0}, fn
                "A", {count2, col_idx} ->
                    if cross_mas?(rows,row_idx,col_idx), do: {count2 + 1, col_idx + 1}, else: {count2, col_idx + 1}
                _, {count2, col_idx} -> {count2, col_idx+1}
            end),0) + count, row_idx+1}
        end) |> elem(0)
    end

    def cross_mas?(rows, row, col) do
        above = Enum.at(rows, row+1)
        below = Enum.at(rows, row-1)
        check = MapSet.new(["M", "S"])
        set1 = MapSet.new([Enum.at(above, col-1), Enum.at(below, col+1)])
        set2 = MapSet.new([Enum.at(above, col+1), Enum.at(below, col-1)])
        if set1 == check and set2 == check do
            true
        else
            false
        end
    end

    def transpose(rows), do: rows |> List.zip |> Enum.map(&Tuple.to_list/1)

    def diagonal(rows), do: diagonal_calc(rows, 1)

    defp diagonal_calc([[]], _), do: []

    defp diagonal_calc([[]| rows], _) do
        [Enum.map(rows, &hd/1) | diagonal_calc(Enum.map(rows, &tl/1), 0)]
    end

    defp diagonal_calc(rows, count) do
        next = Enum.reduce(rows, {[], count}, fn
            x, {acc, 0} -> {[x | acc], 0}
            x, {acc, count} -> {[tl(x) | acc], count - 1}
            end)
            |> elem(0) |> Enum.reverse
        heads = Stream.map(rows, &hd/1)
        [Enum.take(heads, count) | diagonal_calc(next, count + 1)]
    end
end

IO.puts("Part one: #{Day4.full_search(word_search)}")
IO.puts("Part two: #{Day4.cross_mas_search(word_search)}")
