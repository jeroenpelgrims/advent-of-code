import "input.txt" as input : Str
import TreeGrid

main! = |_| {
	grid = TreeGrid.from_str(input)
	count = TreeGrid.count_squares(grid)
	echo!(count |> Str.inspect)
	Ok({})
}

expect {
	grid_str =
		\\#...#
		\\.....
		\\.....
		\\.....
		\\#...#
	grid = TreeGrid.from_str(grid_str)
	positions_correct = grid.tree_positions == [(0, 0), (0, 4), (4, 0), (4, 4)] |> Set.from_list
	positions_correct and grid.height == 5 and grid.width == 5
}
expect {
	grid_str =
		\\.#..#
		\\.....
		\\.....
		\\.#..#
		\\.....
	grid = TreeGrid.from_str(grid_str)
	positions_correct = grid.tree_positions == [(0, 1), (0, 4), (3, 1), (3, 4)] |> Set.from_list
	positions_correct and grid.height == 5 and grid.width == 5
}

expect {
	grid_str =
		\\#...#
		\\.....
		\\.....
		\\.....
		\\#...#
	grid = TreeGrid.from_str(grid_str)
	dbg TreeGrid.count_squares(grid)
	TreeGrid.count_squares(grid) == 1
}

expect {
	grid_str =
		\\.#..#
		\\.....
		\\.....
		\\.#..#
		\\.....
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 1
}

expect {
	grid_str =
		\\#.###
		\\.##.#
		\\##.##
		\\.#.#.
		\\.##.#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 1
}

expect {
	grid_str =
		\\#.###
		\\.##.#
		\\##.##
		\\.#.#.
		\\.##.#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 1
}

expect {
	grid_str =
		\\#..#
		\\.##.
		\\.##.
		\\#..#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 2
}

expect {
	grid_str =
		\\#...#
		\\.....
		\\..#.#
		\\.....
		\\#.#.#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 2
}

expect {
	grid_str =
		\\#...#..
		\\.......
		\\..#...#
		\\.......
		\\#...#..
		\\.......
		\\..#...#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 2
}

expect {
	grid_str =
		\\.##..
		\\.##.#
		\\.....
		\\#.##.
		\\..##.
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 2
}

expect {
	grid_str =
		\\#.#.#
		\\.....
		\\#.#.#
		\\.....
		\\#.#.#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 5
}

expect {
	grid_str =
		\\#####
		\\#####
		\\#####
		\\#####
		\\#####
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.count_squares(grid) == 30
}

# 4x4 square from (0, 0), mod 4
expect {
	grid_str =
		\\#...#
		\\.....
		\\.....
		\\.....
		\\#...#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.square_for_cell(grid, (0, 0), 4) == Ok(((0, 0), (4, 0), (0, 4), (4, 4)))
}

# 3x3 square from (0, 1), mod 3
expect {
	grid_str =
		\\.#..#
		\\.....
		\\.....
		\\.#..#
		\\.....
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.square_for_cell(grid, (0, 1), 3) == Ok(((0, 1), (3, 1), (0, 4), (3, 4)))
}

# outer square from (0, 0), inner square from (1, 1)
expect {
	grid_str =
		\\#..#
		\\.##.
		\\.##.
		\\#..#
	grid = TreeGrid.from_str(grid_str)
	TreeGrid.squares_for_cell(grid, (0, 0)) == [((0, 0), (3, 0), (0, 3), (3, 3))] and
		TreeGrid.squares_for_cell(grid, (1, 1)) == [((1, 1), (2, 1), (1, 2), (2, 2))]
}
