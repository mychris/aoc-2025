// SPDX-License-Identifier: MIT License
package lib

import "core:mem"
import "core:strings"
import "core:testing"

day07_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	for len(lines) > 0 && len(lines[len(lines) - 1]) == 0 {
		lines = lines[:len(lines) - 1]
	}
	if len(lines) == 0 {
		return 0, 0
	}
	split_count: i64 = 0
	timeline: i64 = 0
	beams := make([][]uint, len(lines), allocator)
	for idx in 0 ..< len(lines) {
		beams[idx] = make([]uint, len(lines[idx]), allocator)
	}
	for idx in 0 ..< len(lines[0]) {
		if lines[0][idx] == 'S' {
			beams[0][idx] = 1
		}
	}
	for row in 1 ..< len(lines) {
		for col in 0 ..< len(lines[row]) {
			assert(lines[row][col] == '.' || lines[row][col] == '^')
			if lines[row][col] == '.' {
				beams[row][col] += uint(beams[row - 1][col])
			} else if lines[row][col] == '^' && beams[row - 1][col] > 0 {
				split_count += 1
				if col - 1 >= 0 {
					beams[row][col - 1] += beams[row - 1][col]
				}
				if col + 1 < len(lines[row]) {
					beams[row][col + 1] += beams[row - 1][col]
				}
			}
		}
	}
	for t in beams[len(beams) - 1] {
		timeline += i64(t)
	}
	return split_count, timeline
}

@(test)
day07_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[7]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 21)
		testing.expect_value(t, r2, 40)
	}
}

@(test)
day07_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[7]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 1562)
		testing.expect_value(t, r2, 24292631346665)
	}
}
