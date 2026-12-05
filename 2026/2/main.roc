import "input.txt" as input : Str

rainbow = "roygbv"

distance = |a, b| {
	{ before: _, after } = rainbow
		.repeat(2)
		.to_utf8()
		.split_first(a)?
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

find_max_distance : U8, List(U8) -> Try((U8, U64), _)
find_max_distance = |from, available| {
	# Which of the characters in `available` has the largest distance to `from`?

	distances_to_available = available
		|> Set.from_list
		|> Set.to_list
		|> List.map_try(|char|
			distance(from, char).map_ok(|d| (char, d)))?
	available_max_distance = distances_to_available
		.fold(
			('_', U64.lowest),
			|(char_r, dist_r), (char_next, dist_next)| {
				if dist_next > dist_r {
					(char_next, dist_next)
				} else {
					(char_r, dist_r)
				}
			},
		)
	Ok(available_max_distance)
}

max_distance : Str -> Try(List((U8, U64)), _)
max_distance = |program| {
	match program.to_utf8() {
		[_] => Ok([])
		[head, .. as xs] => {
			(max_c, max_d) = find_max_distance(head, xs)?
			max_c_index = xs.find_first_index(|x| x == max_c)?
			program_rest = Str.from_utf8(xs.drop_at(max_c_index).prepend(max_c))?

			rest_l = max_distance(program_rest)?
			Ok(rest_l.prepend((max_c, max_d)))
		}
		_ => Ok([])
	}
}

run_program_max = |program|
	Str.concat("r", program)
		|> max_distance
		|> Try.map_ok(|distances| distances.map(|(_, d)| d).sum())

main! = |_| {
	run_program(input)? |> Str.inspect |> echo!
	echo!("\n")
	run_program_max(input)? |> Str.inspect |> echo!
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

expect find_max_distance('r', "rybryb".to_utf8())? == ('r', 6)
expect find_max_distance('r', "ybryb".to_utf8())? == ('r', 6)
expect find_max_distance('r', "ybyb".to_utf8())? == ('b', 4)
expect find_max_distance('b', "yyb".to_utf8())? == ('b', 6)
expect find_max_distance('b', "yy".to_utf8())? == ('y', 4)
expect find_max_distance('y', "y".to_utf8())? == ('y', 6)

expect run_program_max("rybryb")? == 32
expect run_program_max("vrvbvg")? == 33
expect run_program_max("groovyyoyo")? == 55
expect run_program_max("roygbvroygbvroygbv")? == 103
