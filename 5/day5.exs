stream = Path.join(__DIR__, "input") |> File.stream!
rules = Enum.take_while(stream, fn x -> x != "\n" end)
    |> Enum.map(fn x -> x
        |> String.trim
        |> String.split("|")
        |> Enum.map(&String.to_integer/1)
    end)

rules_map = Enum.reduce(rules, %{}, fn [l,r], acc ->
        Map.update(acc, l, MapSet.new([r]), fn current -> MapSet.put(current, r) end)
    end)

updates = Enum.drop_while(stream, fn x -> x != "\n" end)
    |> Enum.drop(1)
    |> Enum.map(fn x -> x
        |> String.trim
        |> String.split(",")
        |> Enum.map(&String.to_integer/1)
    end)
output = updates |> Enum.filter(fn update ->
    Enum.reduce_while(update, MapSet.new(), fn x, acc ->
            case Map.fetch(rules_map, x) do
                :error -> {:cont, MapSet.put(acc, x)}
                {_, set} ->
                    if MapSet.disjoint?(set, acc), do: {:cont, MapSet.put(acc, x)}, else: {:halt, :invalid}
            end
        end) != :invalid end)
    |> Enum.reduce(0, fn
        list, acc -> Enum.at(list, div(Enum.count(list), 2)) + acc
    end)


IO.puts("Part one:\n#{output}")


invalids = updates |> Enum.filter(fn update ->
  Enum.reduce_while(update, MapSet.new(), fn x, acc ->
          case Map.fetch(rules_map, x) do
              :error -> {:cont, MapSet.put(acc, x)}
              {_, set} ->
                  if MapSet.disjoint?(set, acc), do: {:cont, MapSet.put(acc, x)}, else: {:halt, :invalid}
          end
      end) == :invalid end)

reorder = fn update ->
    Enum.reduce(update, [], fn x, acc ->
            case Map.fetch(rules_map, x) do
                :error -> [x] ++ acc
                {:ok, set} ->
                    {post, pre} = Enum.split_with(acc, &MapSet.member?(set, &1))
                    pre ++ [x] ++ post
            end
        end)
    end

output = invalids |> Enum.map(reorder)
    |> Enum.reduce(0, fn
        list, acc -> Enum.at(list, div(Enum.count(list), 2)) + acc
    end)

IO.puts("\nPart two:\n#{output}")
