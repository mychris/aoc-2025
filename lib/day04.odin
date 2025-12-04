// SPDX-License-Identifier: MIT License
package lib

import "core:mem"
import "core:strings"
import "core:testing"

@(private = "file")
MAX_PAPER_ROLLS :: 4

@(private = "file")
Grid :: struct {
	rolls:                       [][]bool,
	count_rolls:                 [][]int,
	rolls_accessible:            i64,
	rolls_accessible_after_move: i64,
}

@(private = "file")
Grid_Callback :: proc(grid: ^Grid, row: int, col: int)

@(private = "file")
foreach_paper_roll :: proc(grid: ^Grid, cb: Grid_Callback) {
	for row in 1 ..< len(grid.rolls) - 1 {
		for col in 1 ..< len(grid.rolls[row]) - 1 {
			if grid.rolls[row][col] {
				cb(grid, row, col)
			}
		}
	}
}

@(private = "file")
foreach_paper_roll_neighbor :: proc(grid: ^Grid, row: int, col: int, cb: Grid_Callback) {
	#unroll for r in -1 ..= 1 {
		#unroll for c in -1 ..= 1 {
			if grid.rolls[row + r][col + c] {
				cb(grid, row + r, col + c)
			}
		}
	}
}

@(private = "file")
count_and_remove_paper_rolls :: proc(grid: ^Grid, row: int, col: int) {
	if grid.count_rolls[row][col] >= MAX_PAPER_ROLLS {
		return
	}
	grid.rolls_accessible_after_move += 1
	grid.rolls[row][col] = false
	grid.count_rolls[row][col] = 0
	foreach_paper_roll_neighbor(grid, row, col, proc(grid: ^Grid, row: int, col: int) {
		grid.count_rolls[row][col] -= 1
	})
	foreach_paper_roll_neighbor(grid, row, col, proc(grid: ^Grid, row: int, col: int) {
		count_and_remove_paper_rolls(grid, row, col)
	})
}

day04_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	if len(lines) == 0 {
		return 0, 0
	}
	len_lines := len(lines)
	len_first_line := len(lines[0])
	for line in lines {
		if len(line) == 0 {
			// might skipped in between
			len_lines -= 1
			continue
		}
		assert(len(line) == len_first_line)
	}
	grid: Grid
	// allocate the border as well
	grid.rolls = make([][]bool, len_lines + 2, allocator)
	grid.count_rolls = make([][]int, len_lines + 2, allocator)
	for i in 0 ..< len(grid.rolls) {
		grid.rolls[i] = make([]bool, len_first_line + 2, allocator)
		grid.count_rolls[i] = make([]int, len_first_line + 2, allocator)
	}
	// create the bool grid marking the paper rolls
	for row in 1 ..= len_lines {
		for col in 1 ..= len_first_line {
			grid.rolls[row][col] = lines[row - 1][col - 1] == '@'
		}
	}
	// create the count grid holding the number of paper rolls
	// around a paper roll
	foreach_paper_roll(&grid, proc(grid: ^Grid, row: int, col: int) {
		foreach_paper_roll_neighbor(grid, row, col, proc(grid: ^Grid, row: int, col: int) {
			grid.count_rolls[row][col] += 1
		})
		grid.count_rolls[row][col] -= 1
	})
	// compute first
	foreach_paper_roll(&grid, proc(grid: ^Grid, row: int, col: int) {
		if grid.count_rolls[row][col] < MAX_PAPER_ROLLS {
			grid.rolls_accessible += 1
		}
	})
	// compute second recursively
	foreach_paper_roll(&grid, count_and_remove_paper_rolls)
	return grid.rolls_accessible, grid.rolls_accessible_after_move
}

@(test)
day04_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[4]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 13)
		testing.expect_value(t, r2, 43)
	}
}

@(test)
day04_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[4]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 1502)
		testing.expect_value(t, r2, 9083)
	}
}
