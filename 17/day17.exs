defmodule Day17 do
    import Bitwise
    def solve(input) do
        [[_,a,b,c,prog]] =
            Regex.scan(~r/Register A\: (\d+)\nRegister B\: (\d+)\nRegister C\: (\d+)\n\nProgram\: (\d(?:,\d)*)/, input)
        program = prog
            |> String.split(",")
            |> Enum.map(&String.to_integer(&1))
            |> Enum.reduce({%{},0}, fn op, {acc,count} ->
                    {Map.put(acc, count, op), count+1}
                end)
            |> elem(0)
        config = {String.to_integer(a), String.to_integer(b), String.to_integer(c), 0, program}
        p1 = compute(config)
        p2 = find_quine(config)
        {p1,p2}
    end

    defp find_quine({_a,b,c,i,program}) do
        rev_prog_list = Enum.reduce(program,[],fn {_,num},acc -> [num|acc] end)
        #made for my specific input
        #i reckon could create a function representing loop body, and use that to calc
        loop_body(rev_prog_list)
    end

    defp loop_body(rev_output,acc \\ 0, a \\ 0)
    defp loop_body([],ans,_), do: ans
    defp loop_body(_,_,8), do: :error
    defp loop_body([num|rest], acc, a) do
        b1 = bxor(a,5)
        if b1 > 2 do
            c = acc >>> (b1-3)
            b2 = bxor(b1,6)
            b3 = bxor(b2,c)
            out = b3 &&& 7
            if out == num do
                case loop_body(rest, (acc <<< 3) ||| a) do
                    :error -> loop_body([num|rest], acc, a+1)
                    answer -> answer
                end
            else
                loop_body([num|rest], acc, a+1)
            end
        else
            c = ((acc <<< (3-b1)) ||| (a >>> b1))
            b2 = bxor(b1,6)
            b3 = bxor(b2,c)
            out = b3 &&& 7
            if out == num do
                case loop_body(rest, (acc <<< 3) ||| a) do
                    :error -> loop_body([num|rest], acc, a+1)
                    answer -> answer
                end
            else
                loop_body([num|rest], acc, a+1)
            end
        end
    end

    #assumes ends in 3 0
    defp get_loop_body(program, count \\ 0) do
    end

    defp compute({a,b,c,i,program}, out \\ []) do
        case Map.get(program, i) do
            0 -> adv({a,b,c,i,program}) |> compute(out)
            1 -> bxl({a,b,c,i,program}) |> compute(out)
            2 -> bst({a,b,c,i,program}) |> compute(out)
            3 -> jnz({a,b,c,i,program}) |> compute(out)
            4 -> bxc({a,b,c,i,program}) |> compute(out)
            5 ->
                {config,output} = out({a,b,c,i,program})
                compute(config, [output | out])
            6 -> bdv({a,b,c,i,program}) |> compute(out)
            7 -> cdv({a,b,c,i,program}) |> compute(out)
            nil -> out
                |> Enum.reverse
                |> Enum.map(&Integer.to_string(&1))
                |> Enum.intersperse(",")
                |> List.to_string()
        end
    end

    defp adv({a,b,c,i,program}) do
        case Map.get(program,i+1) do
            4 -> {0,b,c,i+2,program}
            5 -> {a >>> b,b,c,i+2,program}
            6 -> {a >>> c,b,c,i+2,program}
            7 -> :error
            n -> {a >>> n,b,c,i+2,program}
        end
    end
    defp bxl({a,b,c,i,program}), do: {a, bxor(b, Map.get(program,i+1)),c,i+2,program}
    defp bst({a,b,c,i,program}) do
        case Map.get(program,i+1) do
            4 -> {a,a &&& 7,c,i+2,program}
            5 -> {a,b &&& 7,c,i+2,program}
            6 -> {a,c &&& 7,c,i+2,program}
            7 -> :error
            n -> {a,n,c,i+2,program}
        end
    end
    defp jnz({0,b,c,i,program}), do: {0,b,c,i+2,program}
    defp jnz({a,b,c,i,program}), do: {a,b,c,Map.get(program,i+1),program}
    defp bxc({a,b,c,i,program}), do: {a,bxor(b,c),c,i+2,program}
    defp out({a,b,c,i,program}) do
        case Map.get(program,i+1) do
            4 -> {{a,b,c,i+2,program}, a &&& 7}
            5 -> {{a,b,c,i+2,program}, b &&& 7}
            6 -> {{a,b,c,i+2,program}, c &&& 7}
            7 -> :error
            n -> {{a,b,c,i+2,program}, n}
        end
    end
    defp bdv({a,b,c,i,program}) do
        case Map.get(program,i+1) do
            4 -> {a,0,c,i+2,program}
            5 -> {a,a >>> b,c,i+2,program}
            6 -> {a,a >>> c,c,i+2,program}
            7 -> :error
            n -> {a,a >>> n,c,i+2,program}
        end
    end
    defp cdv({a,b,c,i,program}) do
        case Map.get(program,i+1) do
            4 -> {a,b,0,i+2,program}
            5 -> {a,b,a >>> b,i+2,program}
            6 -> {a,b,a >>> c,i+2,program}
            7 -> :error
            n -> {a,b,a >>> n,i+2,program}
        end
    end

    defp combo(a,b,c,x) do
        case x do
            4 -> a
            5 -> b
            6 -> c
            7 -> :error
            n -> n
        end
    end
end

input = Path.join(__DIR__, "input") |> File.read!
{p1,p2} = input |> Day17.solve
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
