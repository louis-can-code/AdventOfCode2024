disk = Path.join(__DIR__, "input")
    |> File.read!
    |> String.graphemes


defmodule Day9 do
    def solve(input) do
        {processes, last_pid, freespace, _} = Enum.reduce(input, {%{}, 0, [], :process}, fn
                "\n", {acc, pid, free, _} -> {acc, pid-1, free, :finished}
                num, {acc, pid, free, :process} -> {Map.put(acc, pid, String.to_integer(num)), pid+1, free, :free}
                num, {acc, pid, free, :free} -> {acc, pid, [String.to_integer(num) | free], :process}
            end)

        freespace = Enum.reverse(freespace)
        p1 = checksum(0, 0, last_pid, processes, freespace, :not_free)
        p2 = checksum_process(0, 0, last_pid, processes, freespace, MapSet.new)
        {p1,p2}
    end

    defp checksum(pid, count, pid, processes, _,_) do
        case Map.get(processes, pid) do
            1 -> count * pid
            _ ->
                count * pid + checksum(pid, count+1, pid, Map.update!(processes,pid,& &1-1), nil, nil)
        end
    end

    defp checksum(cur_pid, count, end_pid, processes, freespace, :not_free) do
            case Map.get(processes, cur_pid) do
                1 ->
                    count * cur_pid + checksum(cur_pid+1, count+1, end_pid, processes, freespace, :free)
                _ ->
                    count * cur_pid + checksum(cur_pid, count+1, end_pid, Map.update!(processes,cur_pid,& &1-1), freespace, :not_free)
            end
    end

    defp checksum(cur_pid, count, end_pid, processes, [0|rest], :free), do: checksum(cur_pid, count, end_pid, processes, rest, :not_free)

    defp checksum(cur_pid, count, end_pid, processes, [free|rest], :free) do
        case Map.get(processes, end_pid) do
            1 ->
                count * end_pid + checksum(cur_pid, count+1, end_pid-1, processes, [free-1|rest], :free)
            _ ->
                count * end_pid + checksum(cur_pid, count+1, end_pid, Map.update!(processes,end_pid,& &1-1), [free-1|rest], :free)
        end
    end

    defp checksum_process(pid, count, pid, processes, _, _) do
        n = count + Map.get(processes, pid)
        (div((n-1) * n, 2) - div((count-1)*count, 2)) * pid
    end

    defp checksum_process(cur_pid, _, end_pid, _,_,_) when cur_pid > end_pid, do: 0

    defp checksum_process(cur_pid, count, end_pid, processes, free, seen) do
        n = count + Map.get(processes, cur_pid)
        if MapSet.member?(seen, cur_pid) do
            checksum_free(cur_pid+1, n, end_pid, processes, free, seen)
        else
            rval = (div((n-1) * n, 2) - div((count-1)*count, 2)) * cur_pid
            rval + checksum_free(cur_pid+1, n, end_pid, processes, free, MapSet.put(seen, cur_pid))
        end
    end

    defp checksum_free(cur_pid, count, end_pid, processes, [0|rest], seen) do
        checksum_process(cur_pid, count, end_pid, processes, rest, seen)
    end

    defp checksum_free(cur_pid, count, end_pid, processes, [free|rest], seen) do
        move = Enum.reduce_while(end_pid..0//-1, nil, fn x, _ ->
                if MapSet.member?(seen, x) do
                    {:cont, nil}
                else
                    case Map.get(processes, x) do
                        n when n <= free -> {:halt, {x, n}}
                        _ -> {:cont, nil}
                    end
                end
            end)
        case move do
            nil -> checksum_process(cur_pid, count+free, end_pid, processes, rest, seen)
            {^end_pid, size} ->
                n = count + Map.get(processes, end_pid)
                rval = (div((n-1) * n, 2) - div((count-1)*count, 2)) * end_pid
                rval + checksum_free(cur_pid, n, new_end(end_pid-1, seen), processes, [free-size|rest], MapSet.put(seen, end_pid))
            {pid, size} ->
                n = count + Map.get(processes, pid)
                rval = (div((n-1) * n, 2) - div((count-1)*count, 2)) * pid
                rval + checksum_free(cur_pid, n, end_pid, processes, [free-size|rest], MapSet.put(seen, pid))
        end
    end

    defp new_end(new_end, set) do
        if MapSet.member?(set, new_end) do
            new_end(new_end-1, set)
        else
            new_end
        end
    end
end

{p1,p2} = disk |> Day9.solve
IO.puts("Part one:\n#{p1}\n\nPart two:\n#{p2}")
