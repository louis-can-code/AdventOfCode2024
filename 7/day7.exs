check = fn
        _, x, [i] -> x == i
        g, x, [i | rest] when rem(x,i) == 0 ->
            task1 = Task.async(fn -> g.(g, x-i, rest) end)
            task2 = Task.async(fn -> g.(g, div(x,i), rest) end)
            Task.await(task1) or Task.await(task2)
        g, x, [i | rest] ->
            g.(g, x-i, rest)
    end

check2 = fn
        _, x, [i] -> x == i
        g, x, [i | rest] when rem(x,i) == 0 ->
            task1 = Task.async(fn -> g.(g, x-i, rest) end)
            task2 = Task.async(fn -> g.(g, div(x,i), rest) end)

            case Regex.run(~r/(\d+)#{Integer.to_string(i)}$/, Integer.to_string(x)) do
                [_, match] ->
                    task3 = Task.async(fn -> g.(g, String.to_integer(match), rest) end)
                    Task.await(task1) or Task.await(task2) or Task.await(task3)
                _ ->
                    Task.await(task1) or Task.await(task2)
            end
        g, x, [i | rest] ->
            task1 = Task.async(fn -> g.(g, x-i, rest) end)
            case Regex.run(~r/(\d+)#{Integer.to_string(i)}$/, Integer.to_string(x)) do
                [_, match] -> task2 = Task.async(fn ->
                    g.(g, String.to_integer(match), rest) end)
                    Task.await(task1) or Task.await(task2)
                _ ->
                    Task.await(task1)
            end
    end

{p1, p2} = Path.join(__DIR__, "input")
    |> File.stream!
    |> Stream.map(fn line -> Enum.reduce(String.graphemes(line), {{"",[]}, :left, ""}, fn
                ":",  {{acc,_},_, _}        -> {{String.to_integer(acc), []}, :wait, ""}
                char, {{acc,_},:left,_}     -> {{acc <> char, []}, :left, ""}
                _, {{acc,_},:wait,""}       -> {{acc,[]}, :right, ""}
                "\s", {{x,acc},:right,num}  -> {{x,[String.to_integer(num) | acc]}, :right, ""}
                "\n", {{x,acc},:right,num}  -> {{x,[String.to_integer(num) | acc]}, :right, ""}
                char, {{x, acc},:right,num} -> {{x,acc}, :right, num <> char}
            end)
            |> elem(0)
        end)
    |> Task.async_stream(fn {x, numbers} ->
            task1 = Task.async(fn -> check.(check, x, numbers) end)
            task2 = Task.async(fn -> check2.(check2, x, numbers) end)
            {(if Task.await(task1), do: x, else: 0), (if Task.await(task2), do: x, else: 0)}
        end)
    |> Enum.reduce({0,0}, fn {:ok, {x,y}}, {acc1, acc2} -> {acc1 + x, acc2 + y} end)

IO.puts("Part one:\n#{p1}")

#part 2 is too low
IO.puts("\nPart two:\n#{p2}")
