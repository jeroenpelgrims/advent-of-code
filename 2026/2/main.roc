import "input.txt" as input : Str

distance = |a, b| {
	rainbow = "roygbv".repeat(2) |> Str.to_utf8
	{ before: _, after } = rainbow.split_first(a)?
	index = after.find_first_index(|x| x == b)?
	Ok(index + 1)
}

total_distance : Str -> Try(U64, _)
total_distance = |program|
	match program.to_utf8() {
		[a, b, .. as rest] => {
			rest_str = Str.from_utf8(rest.prepend(b))?
			(distance(a, b)? + total_distance(rest_str)?) |> Ok
		}
		_ => Ok(0)
	}

run_program = |program|
	"r" |> Str.concat(program) |> total_distance

main! = |_| {
	run_program(input)? |> Str.inspect |> echo!
	Ok({})
}

expect distance('r', 'o')? == 1
expect distance('o', 'b')? == 3
expect distance('b', 'b')? == 6
expect distance('b', 'v')? == 1
expect distance('v', 'b')? == 5

expect run_program("obbvb")? == 16
expect run_program("roygbv")? == 11
expect run_program("vbgyor")? == 30
expect run_program("vvvvvv")? == 35
