import "test_input.txt" as test_input : Str
import "input.txt" as input : Str

frequencies = |str| {
	str
		|> Str.split_on("\n")
		|> List.drop_if(Str.is_empty)
		|> List.map(|line| Dec.from_str(line).catch(|_| crash "Invalid input", |x| x))
		|> List.fold(
			Dict.empty(),
			|state, line|
				Dict.update(
					state,
					line,
					|existing| match existing {
						Ok(count) => Ok(count + 1)
						Err(Missing) => Ok(1)
					},
				),
		)
		|> Dict.to_list
}

part1 = |str|
	frequencies(str)
		|> List.sort_by_reversed(|(_, val)| val)
		|> List.take_first(3)
		|> List.map(|(k, _)| k)
		|> List.fold(1, |result, val| result * val)

part2 = |str|
	str
		|> frequencies
		|> List.sort_by_reversed(|(_, val)| val)
		|> List.take_last(3)
		|> List.map(|(k, _)| k)
		|> List.fold(1, |result, val| result * val)

main! = |_| {
	part1(input) |> Dec.to_str |> echo!
	echo!("\n")
	part2(input) |> Dec.to_str |> echo!
	Ok({})
}

expect part1(test_input) == 186276
expect part2(test_input) == 193050
