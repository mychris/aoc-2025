// SPDX-License-Identifier: MIT License
package aoc2025

import "core:flags"
import "core:fmt"
import "core:mem"
import "core:os"
import "core:time"

import "lib"

Day_Req :: struct {
	day:   int,
	name:  string,
	fun:   lib.Day_Run,
	input: string,
}

run :: proc(days: []Day_Req) {
	arena: mem.Dynamic_Arena
	sw: time.Stopwatch
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	time.stopwatch_start(&sw)
	for &day in days {
		a1, a2 := day.fun(day.input, mem.dynamic_arena_allocator(&arena))
		fmt.printf("Day %d: %s [ %v, %v ]\n", day.day, day.name, a1, a2)
		mem.dynamic_arena_reset(&arena)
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
	args.day = make([dynamic]int, 0, 32)
	defer delete(args.day)

	style: flags.Parsing_Style = .Odin
	flags.parse_or_exit(&args, os.args, style)

	// In case no days are given, populate with all available days
	if len(args.day) == 0 {
		for &spec in lib.day_specs[1:] {
			append(&args.day, spec.day)
		}
	}

	// Create the request array to be processed
	request := make([dynamic]Day_Req, 0, len(args.day))
	defer delete(request)
	for d in args.day {
		if d <= 0 || d > len(lib.day_specs) {
			fmt.eprintf("%s: invalid day: %v\n", os.args[0], d)
			os.exit(1)
		}
		spec := &lib.day_specs[d]
		input_str: string = lib.input_for_day(spec.day, args.example)
		append(&request, Day_Req{spec.day, spec.name, spec.solve, input_str})
	}

	run(request[:])
}
