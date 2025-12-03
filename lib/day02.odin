// SPDX-License-Identifier: MIT License
package lib

import "core:mem"
import "core:strings"
import "core:testing"

@(private = "file")
day02_pow10 :: proc(i: uint) -> uint {
	switch i {
	case 0:
		return 1
	case 1:
		return 10
	case 2:
		return 100
	case 3:
		return 1_000
	case 4:
		return 10_000
	case 5:
		return 100_000
	case 6:
		return 1_000_000
	case 7:
		return 10_000_000
	case 8:
		return 100_000_000
	case 9:
		return 1_000_000_000
	case 10:
		return 10_000_000_000
	case 11:
		return 100_000_000_000
	}
	assert(false)
	return 0
}

@(private = "file")
day02_is_invalid :: proc(number: uint) -> bool {
	digits := count_digits_base_10(number)
	p := day02_pow10(digits / 2)
	return number / p == number % p
}

@(private = "file")
day02_is_invalid_extended :: proc(number: uint) -> bool {
	digits := count_digits_base_10(number)
	p: uint = 1
	for seq_digits in 1 ..= (digits / 2) {
		p *= 10
		if digits % seq_digits != 0 {
			continue
		}
		head := number % p
		tmp := number / p
		for tmp > 0 {
			if head != tmp % p {
				break
			}
			tmp /= p
		}
		if tmp == 0 {
			return true
		}
	}
	return false
}

day02_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	remaining_input := input[:]
	result: i64 = 0
	result_extended: i64 = 0
	for len(remaining_input) > 0 {
		comma_idx := strings.index(remaining_input, ",")
		pid_range := remaining_input
		if comma_idx >= 0 {
			pid_range = remaining_input[:comma_idx]
			remaining_input = remaining_input[comma_idx + 1:]
		} else {
			remaining_input = ""
		}
		pid_range = strings.trim(pid_range, " \t\r\n")
		dash_idx := strings.index(pid_range, "-")
		assert(dash_idx > 0)
		from_int := parse_uint_unsafe(pid_range[:dash_idx])
		to_int := parse_uint_unsafe(pid_range[dash_idx + 1:])
		for i := from_int; i <= to_int; i += 1 {
			if day02_is_invalid(i) {
				result += i64(i)
			} else if day02_is_invalid_extended(i) {
				result_extended += i64(i)
			}
		}
	}
	result_extended += result
	return result, result_extended
}

@(test)
day02_t1 :: proc(t: ^testing.T) {
	inputs := []uint{11, 22, 99, 1010, 1188511885, 222222, 446446, 38593859}
	for input in inputs {
		testing.expectf(t, day02_is_invalid(input), "%v should be invalid", input)
	}
}

@(test)
day02_t2 :: proc(t: ^testing.T) {
	inputs := []uint {
		11,
		22,
		99,
		111,
		999,
		1010,
		1188511885,
		222222,
		446446,
		38593859,
		565656,
		824824824,
		2121212121,
	}
	for input in inputs {
		testing.expectf(t, day02_is_invalid_extended(input), "%v should be invalid", input)
	}
}

@(test)
day02_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[2]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 1227775554)
		testing.expect_value(t, r2, 4174379265)
	}
}

@(test)
day02_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[2]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 21898734247)
		testing.expect_value(t, r2, 28915664389)
	}
}
