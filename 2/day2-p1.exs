input = Path.join(__DIR__, "input") |> File.read!
reports = for line <- String.split(input, "\n", trim: true) do
        String.split(line, "\s") |> Enum.map(&String.to_integer/1)
    end
defmodule Day2 do
    def check([a,b | rest]) do
        cond do
            a-b > 0 and a-b < 4 ->
                check_increase([b | rest])
            a-b < 0 and a-b > -4 ->
                check_decrease([b | rest])
            true ->
                :unsafe
        end
    end

    defp check_increase([_]), do: :safe

    defp check_increase([a,b | rest]) when a-b > 0 and a-b < 4 do
        check_increase([b | rest])
    end

    defp check_increase(_), do: :unsafe

    defp check_decrease([_]), do: :safe

    defp check_decrease([a,b | rest]) when a-b < 0 and a-b > -4 do
        check_decrease([b | rest])
    end

    defp check_decrease(_), do: :unsafe
end

output = Enum.reduce(reports, 0,
    fn report, acc ->
        case Day2.check(report) do
          :safe -> acc + 1
          :unsafe -> acc
        end
    end)

IO.puts("Part one:\n#{output}")
