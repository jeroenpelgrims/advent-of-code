import "input.txt" as input_file : Str

Instruction : [Left(U8), Right(U8)]

Coord : (I64, I64)

Orientation : [North, East, South, West]

Position : { location : Coord, orientation : Orientation }

parse_instruction : Str -> Try(Instruction, [BadNumStr])
parse_instruction = |instruction| {
	parsed = match instruction {
		"L${amount}" => U8.from_str(amount)? |> Left
		"R${amount}" => U8.from_str(amount)? |> Right
		_ => crash "Invalid instruction ${instruction}"
	}
	Ok(parsed)
}

parse_input : Str -> List(Instruction)
parse_input = |input| {
	parsed = input
		|> Str.split_on(", ")
		|> List.drop_if(Str.is_empty)
		|> List.map_try(parse_instruction)
	parsed.catch(|_| crash ("invalid input"), |x| x)
}

turn : Orientation, Instruction -> Orientation
turn = |orientation, instruction| match (orientation, instruction) {
	(North, Left(_)) => West
	(North, Right(_)) => East
	(East, Left(_)) => North
	(East, Right(_)) => South
	(South, Left(_)) => East
	(South, Right(_)) => West
	(West, Left(_)) => South
	(West, Right(_)) => North
}

walk_step : Position, Instruction -> Position
walk_step = |{ location, orientation }, instruction| {
	(x, y) = location
	next_orientation = turn(orientation, instruction)
	amount = match instruction {
		Left(amount2) => amount2
		Right(amount2) => amount2
	}
		|> U8.to_i64

	next_location = match next_orientation {
		North => (x, y + amount)
		East => (x + amount, y)
		South => (x, y - amount)
		West => (x - amount, y)
	}

	{ orientation: next_orientation, location: next_location }
}

walk : List(Instruction) -> Coord
walk = |instructions| {
	{ location, .. } = instructions
		|> List.fold({ location: (0, 0), orientation: North }, |state, instruction|
			walk_step(state, instruction))
	location
}

distance = |instructions| {
	(x, y) = walk(instructions)
	x.abs() + y.abs()
}

main! = |_| {
	instructions = parse_input(input_file)
	echo!(distance(instructions) |> Str.inspect)
	Ok({})
}

expect {
	parse_instruction("R8") == Ok(Right(8)) and
		parse_instruction("L8") == Ok(Left(8))
}

expect parse_input("R2, L3") == [Right(2), Left(3)]
expect parse_input("R2, R2, R2") == [Right(2), Right(2), Right(2)]
expect parse_input("R5, L5, R5, R3") == [Right(5), Left(5), Right(5), Right(3)]

expect turn(North, Left(5)) == West
expect turn(North, Right(5)) == East

expect walk_step({ location: (0, 0), orientation: North }, Right(1))
	== { location: (1, 0), orientation: East }
expect walk_step({ location: (0, 0), orientation: North }, Left(1))
	== { location: (-1, 0), orientation: West }

expect distance(parse_input("R2, L3")) == 5
expect distance(parse_input("R2, R2, R2")) == 2
expect distance(parse_input("R5, L5, R5, R3")) == 12
