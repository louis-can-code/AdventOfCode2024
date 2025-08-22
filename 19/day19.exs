defmodule Day19 do
    def solve(input) do
        input = input |> Stream.map(&String.trim(&1))
        designs = Stream.drop(input,2)
        patterns = Enum.reduce(input |> Enum.take(1) |> hd |> String.split(", ", trim: true), "", fn x,acc ->
                if acc == "" do
                    x
                else
                    acc <> "|" <> x
                end
            end)
            |> (&("^((?:#{&1})+)$")).()
            |> Regex.compile!
            |> tap(&IO.inspect(&1))
        matches = Enum.filter(designs, &Regex.match?(patterns,&1))
        p1 = length(matches)
        patterns = input
            |> Enum.take(1)
            |> hd
            |> String.split(", ", trim: true)
            |> Enum.map(&String.graphemes(&1))
            |> Enum.sort(&(length(&1) <= length(&2)))
            |> Enum.reduce(%{}, fn word, acc -> insert_word(acc, word) end)
        p2 = Task.async_stream(matches, fn line ->
                count_possible_constructions(String.graphemes(line), patterns)
                |> Map.get(length(String.graphemes(line)))
            end)
            |> Enum.map(fn {_,num} -> num end)
            |> Enum.sum
        {p1,p2}
    end

    defp count_possible_constructions([char], patterns) do
        case Map.get(patterns, char) do
            {:stop, _} -> %{1 => 1}
            _ -> %{1 => 0}
        end
    end

    defp count_possible_constructions(string, patterns) do
        memo = count_possible_constructions(tl(string), patterns)
        Enum.reduce_while(string, {0,patterns, 1}, fn char, {acc, map, count} ->
            case Map.get(map, char) do
                {:stop, map} ->
                    x = case Map.get(memo, length(string) - count) do
                            nil -> 1
                            n -> n
                        end
                    if map == %{} do
                        {:halt, {acc + x}}
                    else
                        {:cont, {acc + x, map, count+1}}
                    end
                {:cont, map} -> {:cont, {acc, map, count+1}}
                _ -> {:halt, {acc}}
            end
        end)
        |> then(&Map.put(memo, length(string), elem(&1, 0)))

    end

    defp insert_word(acc, [char]) do
        case Map.get(acc, char) do
            nil -> Map.put(acc, char, {:stop, %{}})
            _ -> :already_inserted
        end
    end

    defp insert_word(acc, [char|rest]) do
        case Map.get(acc, char) do
            nil -> Map.put(acc, char, {:cont, insert_word(%{}, rest)})
            {state, map} -> Map.put(acc, char, {state, insert_word(map, rest)})
        end
    end
end

input = Path.join(__DIR__, "input") |> File.stream!

{p1,p2} = input |> Day19.solve
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
