Cell : (U64, U64)

Square : (Cell, Cell, Cell, Cell)

TreeGrid := {
	tree_positions : Set(Cell),
	width : U64,
	height : U64,
}.{
	from_str : Str -> TreeGrid
	from_str = |input| {
		cells = input
			.split_on("\n")
			|> List.map_with_index(|row, y| (row, y))
			|> List.join_map(
				|(row, y)| {
					row.to_utf8()
						|> List.map_with_index(|char, x| (y, x, char))
				},
			)
		height = cells.fold(0.U64, |max_y, (y, _, _)| max_y.max(y)) + 1
		width = cells.fold(0.U64, |max_x, (_, x, _)| max_x.max(x)) + 1
		tree_positions = cells
			.keep_if(|(_, _, cell)| cell == '#')
			.map(|(y, x, _)| (y, x))
			|> Set.from_list

		TreeGrid.({ tree_positions, width, height })
	}

	square_for_cell : TreeGrid, Cell, U64 -> Try(Square, [NoSquarePossible, NotSquareInGrid])
	square_for_cell = |grid, (y, x), mod| {
		positions = [(y, x), (y + mod, x), (y, x + mod), (y + mod, x + mod)]
			|> List.keep_if(|(y2, x2)| y2 < grid.height and x2 < grid.width)

		match positions {
			[a, b, c, d]
			if positions.all(|position| grid.tree_positions.contains(position))
				=>
					Ok((a, b, c, d))
			[_, _, _, _] =>
				Err(NotSquareInGrid)
			_ =>
				Err(NoSquarePossible)
		}
	}

	squares_for_cell : TreeGrid, Cell -> List(Square)
	squares_for_cell = |grid, (y, x)| {
		max_dim = grid.width.max(grid.height)
		squares = List.from_iter((1..=max_dim).iter())
			.keep_oks(|mod| square_for_cell(grid, (y, x), mod))
		squares
	}

	count_squares : TreeGrid -> U64
	count_squares = |grid| {
		Set.to_list(grid.tree_positions)
			|> List.join_map(|tree_pos| squares_for_cell(grid, tree_pos))
			|> List.len
	}
}
