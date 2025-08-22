input = Path.join(__DIR__, "input") |> File.read!
reports = for line <- String.split(input, "\n", trim: true) do
        String.split(line, "\s") |> Enum.map(&String.to_integer/1)
    end

defmodule Day2 do
    def check([a,b | rest]) do
        cond do
            a < b and a-b > -4 ->
                check_increase([b | rest])
            a > b and a-b < 4 ->
                check_decrease([b | rest])
            true ->
                :unsafe
        end
    end

    defp check_increase([_]), do: :safe

    defp check_increase([a,b | rest]) when a < b and a-b > -4 do
        check_increase([b | rest])
    end

    defp check_increase(_), do: :unsafe

    defp check_decrease([_]), do: :safe

    defp check_decrease([a,b | rest]) when a-b > 0 and a-b < 4 do
        check_decrease([b | rest])
    end

    defp check_decrease(_), do: :unsafe

    def check_dampener([a,b | rest]) do
        cond do
            check([a | rest]) == :safe -> :safe
            check([b | rest]) == :safe -> :safe
            a > b and a-b < 4 -> check_dampener_dec([b | rest])
            a < b and a-b > -4 -> check_dampener_inc([b | rest])
            true -> :unsafe
        end
    end

    defp check_dampener_inc(report) do
        intervals = report |> Enum.chunk_every(2, 1, :discard)
        Enum.reduce_while(intervals, {:unsafe, 0},
            fn [a,b], {_safety, count} ->
                cond do
                    a < b and a-b > -4 -> {:cont, {:safe, count + 1}}
                    check_increase(List.delete_at(report, count)) == :safe ->
                        {:halt, {:safe, count + 1}}
                    check_increase(List.delete_at(report, count + 1)) == :safe ->
                        {:halt, {:safe, count + 1}}
                    true ->
                        {:halt, {:unsafe, count + 1}}
                end
            end)
        |> elem(0)
    end

    defp check_dampener_dec(report) do
        intervals = report |> Enum.chunk_every(2, 1, :discard)
        Enum.reduce_while(intervals, {:unsafe, 0},
            fn [a,b], {_safety, count} ->
                cond do
                    a > b and a-b < 4 -> {:cont, {:safe, count + 1}}
                    check_decrease(List.delete_at(report, count)) == :safe ->
                        {:halt, {:safe, count + 1}}
                    check_decrease(List.delete_at(report, count + 1)) == :safe ->
                        {:halt, {:safe, count + 1}}
                    true -> {:halt, {:unsafe, count + 1}}
                end
            end)
        |> elem(0)
    end
end

output = Enum.reduce(reports, 0, fn report, acc ->
        case Day2.check(report) do
            :safe -> acc + 1
            :unsafe -> acc
        end
    end)

IO.puts("Part one:\n#{output}")

output = Enum.reduce(reports, 0, fn report, acc ->
    case Day2.check_dampener(report) do
        :safe -> acc + 1
        :unsafe -> acc
    end
end)



IO.puts("\nPart two:\n#{output}")
