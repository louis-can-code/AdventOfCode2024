#robot with input keypad
#2 robots with directional keypads
#you with a directional keypad

#bfs problem for each robot
#each button press has a cost in our button presses, bfs where each edge between keys is cost in button presses
#can memo costs to save processing time
#seems tedious, but concept is not too difficult to grasp

defmodule InputPad do
    defstruct [
        keys: %{
            "0" => %{left: nil, up: "2", right: "A", down: nil},
            "A" => %{left: "0", up: "3", right: nil, down: nil},
            "1" => %{left: nil, up: "4", right: "2", down: nil},
            "2" => %{left: "1", up: "5", right: "3", down: "0"},
            "3" => %{left: "2", up: "6", right: nil, down: "A"},
            "4" => %{left: nil, up: "7", right: "5", down: "1"},
            "5" => %{left: "4", up: "8", right: "6", down: "2"},
            "6" => %{left: "5", up: "9", right: nil, down: "3"},
            "7" => %{left: nil, up: nil, right: "8", down: "4"},
            "8" => %{left: "7", up: nil, right: "9", down: "5"},
            "9" => %{left: "8", up: nil, right: nil, down: "6"}
        },
        cur_pos: "A",
        controller: nil
    ]

    @type key :: String.t()
    @type direction :: :left | :up | :right | :down
    @type adjacency :: %{direction => key() | nil}
    @type t :: %__MODULE__{
        keys: %{key => adjacency},
        cur_pos: key,
        controller: DirectionPad.t()
    }
end

defmodule DirectionPad do
    defstruct [
        keys: %{
            :< => %{left: nil, up: nil, right: :v, down: nil},
            :v => %{left: :<, up: :^, right: :>, down: nil},
            :> => %{left: :v, up: :A, right: nil, down: nil},
            :^ => %{left: nil, up: nil, right: :A, down: :v},
            :A => %{left: :^, up: nil, right: nil, down: :>}
        },
        cur_pos: :A,
        controller: nil
    ]

    @type key :: :< | :v | :> | :^ | :A
    @type direction :: :left | :up | :right | :down
    @type adjacency :: %{direction => key | nil}
    @type t :: %__MODULE__{
        keys: %{key => adjacency},
        cur_pos: key,
        controller: nil | DirectionPad.t()
    }
end


defmodule Day21 do
    def solve(input) do
        codes = String.split(input, "\n", trim: true) |> Enum.map(&String.graphemes/1)
        solve1(codes)
        {{1,1},{1,1}}
    end

    defp solve1(codes) do
        dir_pad2 = %DirectionPad{}
        dir_pad1 = %DirectionPad{controller: dir_pad2}
        input_pad = %InputPad{controller: dir_pad1}
        #there are 30 adjacencies, figure out the cost of each in outermost directionpad presses
        #middle direction pad
    end
end


input = Path.join(__DIR__, "input") |> File.read!

{{t1,p1},{t2,p2}} = Day21.solve(input)
IO.puts("Part one:\n#{p1}\ntook #{t1/1000}ms\n\nPart two:\n#{p2}\ntook #{t2/1000}ms")
