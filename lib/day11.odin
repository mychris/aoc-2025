// SPDX-License-Identifier: MIT License
package lib

import "core:container/queue"
import "core:mem"
import "core:strings"
import "core:testing"

// For some reason, the given allocator fails for maps.
// So use the default context allocator.

@(private = "file")
Cache_Key :: struct {
	s: string,
	a: bool,
	b: bool,
}

@(private = "file")
cache: map[Cache_Key]i64

@(private = "file")
connections: map[string][dynamic]string

@(private = "file")
day_11_s2 :: proc(from: string) -> i64 {
	cache = make(map[Cache_Key]i64)
	defer delete(cache)
	dfs :: proc(cur: string, found_fft_in: bool, found_dac_in: bool) -> i64 {
		k := Cache_Key{ cur, found_dac_in, found_fft_in }
		total, cache_ok := cache[k]
		if cache_ok {
			return total
		}
		if cur == "out" {
			return (i64)(found_dac_in && found_fft_in)
		}
		found_fft := found_fft_in || cur == "fft"
		found_dac := found_dac_in || cur == "dac"
		total = 0
		list, ok := connections[cur]
		if ok {
			for d in list {
				total += dfs(d, found_fft, found_dac)
			}
		}
		cache[k] = total
		return total
	}
	return dfs(from, false, false)
}

@(private = "file")
day_11_s1 :: proc(from: string, to: string, allocator: mem.Allocator) -> i64 {
	using queue
	queue: Queue(string)
	init(&queue, 1024, allocator)
	enqueue(&queue, from)
	count_to: i64 = 0
	for len(queue) > 0 {
		cur := pop_back(&queue)
		count_to += (i64)(cur == to)
		list, ok := connections[cur]
		if ok {
			for dest in list {
				enqueue(&queue, dest)
			}
		}
	}
	return count_to
}

day11_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	for len(lines) > 0 && len(lines[len(lines) - 1]) == 0 {
		lines = lines[:len(lines) - 1]
	}
	if len(lines) == 0 {
		return 0, 0
	}
	connections = make(map[string][dynamic]string)
	defer delete(connections)
	for line in lines {
		s1 := strings.split(line, ": ", allocator)
		assert(len(s1) == 2)
		s2 := strings.split(s1[1], " ", allocator)
		arr := make([dynamic]string, 0, allocator)
		for s in s2 {
			if len(s) > 0 {
				append(&arr, s)
			}
		}
		connections[s1[0]] = arr
	}
	r1 := day_11_s1("you", "out", allocator)
	r2 := day_11_s2("svr")
	return r1, r2
}

@(test)
day11_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[11]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, _ := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 5)
		// testing.expect_value(t, r2, 24)
	}
}

@(test)
day11_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[11]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 724)
		testing.expect_value(t, r2, 473930047491888)
	}
}
