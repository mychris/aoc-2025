// SPDX-License-Identifier: MIT License
package lib

import "base:intrinsics"
import "core:mem"
import "core:strconv"
import "core:strings"
import "core:unicode"

Day_Run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64)

Day_Spec :: struct {
	day:   int,
	name:  string,
	solve: Day_Run,
}

/* Expects the files inputs/dayXX.txt and inpust/example_dayXX.txt
 * where XX is the number of the day with a leading zero.
 * E.g. inputs/day01.txt, inputs/example_day05.txt
 */
inputs := #load_directory("../inputs/")

day_specs := []Day_Spec {
	{0, "", nil},
	{1, "Secret Entrance", day01_run},
	{2, "Gift Shop", day02_run},
	{3, "Lobby", day03_run},
	{4, "Printing Department", day04_run},
	{5, "Cafeteria", day05_run},
	{6, "Trash Compactor", day06_run},
	{7, "Laboratories", day07_run},
	{8, "Playground", day08_run},
	{9, "Movie Theater", day09_run},
	{10, "Factory", day10_run},
	{11, "Reactor", day11_run},
	{12, "Christmas Tree Farm", day12_run},
}

input_for_day :: proc(day: int, example: bool) -> string {
	for &input in inputs {
		name := input.name
		// check the prefix and remove it
		if example && strings.has_prefix(name, "example_day") {
			name = name[len("example_day"):]
		} else if !example && strings.has_prefix(name, "day") {
			name = name[len("day"):]
		} else {
			continue
		}
		// check the suffix and remove it
		if strings.has_suffix(name, ".txt") {
			name = name[:len(name) - len(".txt")]
		} else {
			continue
		}
		// now, only the number with 0 prefix must be left
		if len(name) != 2 || !unicode.is_digit(rune(name[0])) || !unicode.is_digit(rune(name[1])) {
			continue
		}
		d1, _ := strconv.digit_to_int(rune(name[0]))
		d2, _ := strconv.digit_to_int(rune(name[1]))
		if day == d1 * 10 + d2 {
			return string(input.data)
		}
	}
	return ""
}

parse_int_unsafe :: proc(str: string) -> int {
	s := 0
	e := len(str)
	for s < e && str[s] == ' ' {
		s += 1
	}
	for e > s && str[e - 1] == ' ' {
		e -= 1
	}
	i, ok := strconv.parse_int(str)
	ensure(ok)
	return i
}

parse_uint_unsafe :: proc(str: string) -> uint {
	s := 0
	e := len(str)
	for s < e && str[s] == ' ' {
		s += 1
	}
	for e > s && str[e - 1] == ' ' {
		e -= 1
	}
	i, ok := strconv.parse_uint(str[s:e])
	ensure(ok)
	return i
}

count_digits_base_10 :: proc(i: $T) -> uint where intrinsics.type_is_integer(T),
	intrinsics.type_is_unsigned(T) {
	if i < 10 {return 1}
	if i < 100 {return 2}
	if i < 1_000 {return 3}
	if i < 10_000 {return 4}
	if i < 100_000 {return 5}
	if i < 1_000_000 {return 6}
	if i < 10_000_000 {return 7}
	if i < 100_000_000 {return 8}
	if i < 1_000_000_000 {return 9}
	if i < 10_000_000_000 {return 10}
	if i < 100_000_000_000 {return 11}
	if i < 1_000_000_000_000 {return 12}
	if i < 10_000_000_000_000 {return 13}
	if i < 100_000_000_000_000 {return 14}
	if i < 1_000_000_000_000_000 {return 15}
	if i < 10_000_000_000_000_000 {return 16}
	if i < 100_000_000_000_000_000 {return 17}
	if i < 1_000_000_000_000_000_000 {return 18}
	if i < 10_000_000_000_000_000_000 {return 19}
	return 20
}

string_to_int_arr :: proc(s: string, allocator := context.allocator) -> []int {
	end := len(s)
	res := make([]int, end, allocator)
	for i := 0; i < end; i += 1 {
		assert(s[i] >= '0' && s[i] <= '9')
		res[i] = int(s[i] - '0')
	}
	return res
}
