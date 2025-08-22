defmodule Day12 do
    def solve(input) do
        Regex.scan(~r/Button A\: X\+(\d+), Y\+(\d+)\s+Button B\: X\+(\d+), Y\+(\d+)\s+Prize\: X=(\d+), Y=(\d+)/, input)
        |> Enum.map(fn machine -> Enum.map(tl(machine), &String.to_integer(&1)) end)
        |> Enum.map(fn [x1,y1,x2,y2,c1,c2] -> {{x1,y1},{x2,y2},{c1,c2}} end)
        |> Enum.reduce(0, & get_prize(&1) + &2)
    end

    defp get_prize({{0,y1},{0,y2},{c1,c2}}) do
        c1 = 10000000000000 + c1
        c2 = 10000000000000 + c2
        if c1 == 0 do
            if y2 == 0 do
                if y1 == 0 do
                    0
                else
                    a = div(c2, y1)
                    if a*y1 == c2, do: 3*a, else: 0
                end
            else
                b = div(c2, y2)
                case b * y2 do
                    ^c2 -> b
                    num -> if y1 == 0 do
                            0
                        else
                            a = div(c2-num, y1)
                            if num + a*y1 == c2 do
                                b + 3*a
                            else
                                0
                            end
                        end
                end
            end
        else
            0
        end
    end

    defp get_prize({{x1,0},{x2,0},{c1,c2}}) do
        c1 = 10000000000000 + c1
        c2 = 10000000000000 + c2
        if c2 == 0 do
            if x2 == 0 do
                if x1 == 0 do
                    0
                else
                    a = div(c1, x1)
                    if a*x1 == c1, do: 3*a, else: 0
                end
            else
                b = div(c1, x2)
                case b * x2 do
                    ^c1 -> b
                    num ->
                        if x1 == 0 do
                            0
                        else
                            a = div(c1-num, x1)
                            if num + a*x1 == c1 do
                                b + 3*a
                            else
                                0
                            end
                        end
                end
            end
        else
            0
        end
    end

    defp get_prize({{x1,y1},{x2,y2},{c1,c2}}) when x1*y2 == x2*y1 do
        c1 = 10000000000000 + c1
        c2 = 10000000000000 + c2
        #check if c1,c2 is on same vector line as x1,y1
        if x1*c2 == y1*c1 do
            b = div(c1, x2) #x2 is 0 already handled in above cases
            a = div(c1-b*x2, x1)
            if b*y2 + a*y1 == c2 && b*x2 + a*x1 == c1 do
                3*a + b
            else
                0
            end
        else
            0
        end
    end

    defp get_prize({{x1,y1},{x2,y2},{c1,c2}}) do
        c1 = 10000000000000 + c1
        c2 = 10000000000000 + c2
        cond do
            x1 == 0 ->
                if y2 == 0 do
                    0
                else
                    b = div(c1, x2)
                    if b*x2 == c1, do: b, else: 0
                end
            y1 == 0 ->
                if x2 == 0 do
                    0
                else
                    b = div(c1, x2)
                    if b*x2 == c1, do: b, else: 0
                end
            x2 == 0 ->
                if y1 == 0 do
                    0
                else
                    a = div(c1, x1)
                    if a*x1 == c1, do: a*3, else: 0
                end
            y2 == 0 ->
                if x1 == 0 do
                    0
                else
                    a = div(c1, x1)
                    if a*x1 == c1, do: a*3, else: 0
                end
            true ->
                a = div(y2*c1-x2*c2, x1*y2-x2*y1)
                b = div(c1 - a*x1, x2)
                cond do
                    (a*y1+b*y2 == c2) && (a*x1+b*x2 == c1) -> 3*a + b
                    true -> 0
                end
        end
    end
end

IO.inspect(Path.join(__DIR__, "input") |> File.read! |> Day12.solve)
