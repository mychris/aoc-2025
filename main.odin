package aoc2025

import "core:flags"
import "core:fmt"
import "core:mem"
import "core:os"
import "core:time"

import "lib"

DaySpec :: struct {
	name:    string,
	input:   string,
	solve:   lib.DayRun,
	example: lib.DayExample,
}

day_specs: []DaySpec = []DaySpec {
	{"Secret Entrance", string(#load("inputs/day01.txt")), lib.day01_run, lib.day01_example},
	{"Gift Shop", string(#load("inputs/day02.txt")), lib.day02_run, lib.day02_example},
}

runner :: proc(day: int, run_example: bool) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	allocator := mem.dynamic_arena_allocator(&arena)
	spec := day_specs[day - 1]
	fmt.printf("Day %d: %s ", day, spec.name)
	if run_example {
		spec.example(allocator)
	} else {
		spec.solve(spec.input, allocator)
	}
}

run :: proc(days: []int, run_examples: bool) {
	sw: time.Stopwatch
	time.stopwatch_start(&sw)
	for day in days {
		if (day <= 0 || day > len(day_specs)) {
			fmt.eprintln("ERROR, invalid day")
		} else {
			runner(day, run_examples)
		}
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

	if (len(args.day) == 0) {
		for idx := 0; idx < len(day_specs); idx += 1 {
			append(&args.day, idx + 1)
		}
	}

	run(args.day[:], args.example)
}
