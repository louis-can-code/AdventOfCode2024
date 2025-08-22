input = Path.join(__DIR__, "input") |> File.read!

output = Regex.scan(~r/mul\((-?\d+,-?\d+)\)/, input)
|> Enum.map(fn [_, match] -> String.split(match, ",") |> Enum.map(&String.to_integer/1) |> then(fn [a,b] -> a*b end) end)
|> Enum.sum()

IO.puts("Part one:\n#{output}")

output = Regex.scan(~r/(do\(\))|(don't\(\))|mul\((-?\d+,-?\d+)\)/, input)
|> Enum.map(fn matches -> List.last(matches) end)
|> Enum.reduce({[], :do}, fn
    "don't()", {acc, _} -> {acc, :dont}
    "do()", {acc, _} -> {acc, :do}
    _, {acc, :dont} -> {acc, :dont}
    elem, {acc, :do} ->
        { [String.split(elem, ",") |> Enum.map(&String.to_integer/1) |> then(fn [a,b] -> a*b end) | acc], :do }
    end)
|> elem(0)
|> Enum.sum()

IO.puts("\nPart two:\n#{output}")
