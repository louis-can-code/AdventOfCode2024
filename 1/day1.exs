input = File.read!(Path.join(__DIR__, "input"))

{list1, list2} = for line <- String.split(input, "\n", trim: true),
    reduce: {[],[]} do
    {acc1, acc2} ->
        [num1, num2] = String.split(line, ~r/\s+/) |> Enum.map(&String.to_integer/1)
        {[num1 | acc1], [num2 | acc2]}
end

{sorted1, sorted2} = {Enum.sort(list1), Enum.sort(list2)}

#every comprehension from this point on would be more efficient as an Enum.reduce
output = for {i,j} <- Enum.zip(sorted1, sorted2), reduce: 0 do
        acc -> acc + abs(i-j)
    end

IO.puts("Part One:\n#{output}")

IO.puts("\nPart Two:")

counts = for x <- list2, reduce: %{} do
        acc -> Map.update(acc, x, 1, & &1 + 1)
    end

output = for x <- list1, reduce: 0 do
    acc -> acc +
        case Map.fetch(counts, x) do
            :error -> 0
            {:ok, val} -> val * x
        end
    end
IO.inspect(output)
