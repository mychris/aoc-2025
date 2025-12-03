// SPDX-License-Identifier: MIT License
package lib

import "core:mem"
import "core:strconv"
import "core:strings"
import "core:testing"

// Used in testing
_ :: strconv

@(private = "file")
find_max_with_index :: proc(b: []int) -> (res: int, idx: int) {
	for i := 0; i < len(b); i += 1 {
		if b[i] > res {
			res = b[i]
			idx = i
		}
	}
	return
}

@(private = "file")
find_largest_possible_joltage :: proc(b: []int, n_digits: int) -> i64 {
	res: i64 = 0
	start := 0
	for i := 0; i < n_digits; i += 1 {
		// Find the battery with the highest joltage, while
		// not considering the tail, to keep enough batteries
		// in the bank
		end := len(b) - (n_digits - i - 1)
		num, idx := find_max_with_index(b[start:end])
		start = start + idx + 1
		res = res * 10 + i64(num)
	}
	return res
}

day03_run :: proc(input: string, allocator: mem.Allocator) -> (r1: i64, r2: i64) {
	for line in strings.split_lines(input, allocator) {
		if len(line) == 0 {
			break
		}
		arr := string_to_int_arr(line, allocator)
		r1 += find_largest_possible_joltage(arr, 2)
		r2 += find_largest_possible_joltage(arr, 12)
	}
	return
}

@(test)
day03_t1 :: proc(t: ^testing.T) {
	cases := [][]string {
		{"987654321111111", "98"},
		{"811111111111119", "89"},
		{"234234234234278", "78"},
		{"818181911112111", "92"},
	}

	for c in cases {
		arr := string_to_int_arr(c[0])
		defer delete(arr)
		actual := find_largest_possible_joltage(arr, 2)
		expected, _ := strconv.parse_int(c[1])
		testing.expectf(
			t,
			actual == i64(expected),
			"input: %v, actual: %v, expected: %v",
			c[0],
			actual,
			expected,
		)
	}
}

@(test)
day03_t2 :: proc(t: ^testing.T) {
	cases := [][]string {
		{"987654321111111", "987654321111"},
		{"811111111111119", "811111111119"},
		{"234234234234278", "434234234278"},
		{"818181911112111", "888911112111"},
	}

	for c in cases {
		arr := string_to_int_arr(c[0])
		defer delete(arr)
		actual := find_largest_possible_joltage(arr, 12)
		expected, _ := strconv.parse_int(c[1])
		testing.expectf(
			t,
			actual == i64(expected),
			"input: %v, actual: %v, expected: %v",
			c[0],
			actual,
			expected,
		)
	}
}

@(test)
day03_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[3]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 357)
		testing.expect_value(t, r2, 3121910778619)
	}
}

@(test)
day03_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[3]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 17074)
		testing.expect_value(t, r2, 169512729575727)
	}
}
