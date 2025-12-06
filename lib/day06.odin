// SPDX-License-Identifier: MIT License
package lib

import "core:mem"
import "core:slice"
import "core:strings"
import "core:testing"

@(private = "file")
Reader :: proc(input: string, allocator: mem.Allocator) -> ([dynamic][dynamic]i64, [dynamic]u8)

@(private = "file")
read_operators :: proc(lines: []string, allocator: mem.Allocator) -> ([dynamic]u8, [dynamic]int) {
	op_col := len(lines) - 1
	operations := make([dynamic]u8, 0, allocator)
	positions := make([dynamic]int, 0, allocator)
	for len(lines[op_col]) == 0 {
		op_col -= 1
	}
	for i in 0 ..< len(lines[op_col]) {
		if lines[op_col][i] != ' ' {
			assert(lines[op_col][i] == '*' || lines[op_col][i] == '+')
			append(&operations, lines[op_col][i])
			append(&positions, i)
		}
	}
	return operations, positions
}

@(private = "file")
read_input :: proc(
	input: string,
	allocator: mem.Allocator,
) -> (
	[dynamic][dynamic]i64,
	[dynamic][dynamic]i64,
	[dynamic]u8,
) {
	problems_normal := make([dynamic][dynamic]i64, 0, allocator)
	problems_cephal := make([dynamic][dynamic]i64, 0, allocator)
	lines := strings.split_lines(input, allocator)
	for len(lines[len(lines) - 1]) == 0 {
		lines = lines[:len(lines) - 1]
	}
	operations, positions := read_operators(lines, allocator)
	slice.reverse(positions[:])
	slice.reverse(operations[:])
	end := len(lines[0])
	for start in positions {
		numbers_normal := make([dynamic]i64, 0, len(lines) - 1, allocator)
		numbers_cephal := make([dynamic]i64, end - start, allocator)
		for line in lines[:len(lines) - 1] {
			this_col := line[start:end]
			for i in 0 ..< len(this_col) {
				if this_col[i] == ' ' {
					continue
				}
				numbers_cephal[i] = numbers_cephal[i] * 10 + i64(this_col[i] - '0')
			}
			append(&numbers_normal, i64(parse_uint_unsafe(this_col)))
		}
		append(&problems_normal, numbers_normal)
		append(&problems_cephal, numbers_cephal)
		end = start - 1
	}
	return problems_normal, problems_cephal, operations
}

day06_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	if len(input) == 0 {
		return 0, 0
	}
	problems_normal, problems_cephal, operations := read_input(input, allocator)
	solutions := [2]i64{0, 0}
	for col in 0 ..< len(operations) {
		r1: i64 = (operations[col] == '*') ? 1 : 0
		r2: i64 = r1
		for n in problems_normal[col] {
			switch operations[col] {
			case '*':
				r1 *= n
			case '+':
				r1 += n
			}
		}
		for n in problems_cephal[col] {
			switch operations[col] {
			case '*':
				r2 *= n
			case '+':
				r2 += n
			}
		}
		solutions[0] += r1
		solutions[1] += r2
	}
	return solutions[0], solutions[1]
}

@(test)
day06_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[6]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 4277556)
		testing.expect_value(t, r2, 3263827)
	}
}

@(test)
day06_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[6]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 6299564383938)
		testing.expect_value(t, r2, 11950004808442)
	}
}
