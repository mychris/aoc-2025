// SPDX-License-Identifier: MIT License
package aoc2025

import "core:flags"
import "core:fmt"
import "core:mem"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:time"
import "core:unicode"

import "lib"

DaySpec :: struct {
	day:   int,
	name:  string,
	solve: lib.DayRun,
}

DayReq :: struct {
	day:   int,
	name:  string,
	fun:   lib.DayRun,
	input: string,
}

/* Expects the files inputs/dayXX.txt and inpust/example_dayXX.txt
 * where XX is the number of the day with a leading zero.
 * E.g. inputs/day01.txt, inputs/example_day05.txt
 */
inputs := #load_directory("inputs/")

day_specs := []DaySpec{{1, "Secret Entrance", lib.day01_run}, {2, "Gift Shop", lib.day02_run}}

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

run :: proc(days: []DayReq) {
	sw: time.Stopwatch
	time.stopwatch_start(&sw)
	for &day in days {
		arena: mem.Dynamic_Arena
		mem.dynamic_arena_init(&arena)
		defer mem.dynamic_arena_destroy(&arena)
		a1, a2 := day.fun(day.input, mem.dynamic_arena_allocator(&arena))
		fmt.printf("Day %d: %s [ %v, %v ]\n", day.day, day.name, a1, a2)
	}
	time.stopwatch_stop(&sw)
	dur := time.stopwatch_duration(sw)
	fmt.printf("Execution time: %.6fs\n", time.duration_seconds(dur))
}

main :: proc() {
	Args :: struct {
		day:     [dynamic]int `usage:"Run the given day. Can be given multiple times"`,
		example: bool `usage:"Run the example instead of the input"`,
	}
	args := Args{}
	defer delete(args.day)

	style: flags.Parsing_Style = .Odin
	flags.parse_or_exit(&args, os.args, style)

	// In case no days are given, populate with all available days
	if len(args.day) == 0 {
		for &spec in day_specs {
			append(&args.day, spec.day)
		}
	}

	// Create the request array to be processed
	request := make([dynamic]DayReq, 0, len(args.day))
	defer delete(request)
	for d in args.day {
		if d <= 0 || d > len(day_specs) {
			fmt.eprintf("%s: invalid day: %v\n", os.args[0], d)
			os.exit(1)
		}
		spec := &day_specs[d - 1]
		input_str: string = input_for_day(spec.day, args.example)
		append(&request, DayReq{spec.day, spec.name, spec.solve, input_str})
	}

	run(request[:])
}
