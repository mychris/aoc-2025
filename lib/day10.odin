// SPDX-License-Identifier: MIT License
package lib

import "core:math"
import "core:mem"
import "core:strings"
import "core:testing"

@(private = "file")
configure_indicator_lights :: proc(t: u64, s: []u64) -> i64 {
	rec :: proc(t: u64, n: u64, s: []u64, c: i64) -> i64 {
		if t == n {
			return c
		}
		if len(s) == 0 {
			return 10000
		}
		c1 := rec(t, n ~ s[0], s[1:], c + 1)
		c2 := rec(t, n, s[1:], c)
		return math.min(c1, c2)
	}
	return rec(t, 0, s, 0)
}

@(private = "file")
parse_joltage_req :: proc(line: string, req: ^[dynamic]int) {
	start := strings.index(line, "{")
	end := strings.index(line, "}")
	assert(start > 0 && end > 0)
	s := line[start + 1:end]
	comma := strings.index(s, ",")
	for comma > 0 {
		n := parse_int_unsafe(s[:comma])
		append(req, n)
		s = s[comma + 1:]
		comma = strings.index(s, ",")
	}
	n := parse_int_unsafe(s)
	append(req, n)
}

@(private = "file")
parse_button_conf :: proc(line: string, n_lights: int, conf: ^[dynamic]u64) {
	s := line
	start := strings.index(s, "(")
	end := strings.index(s, ")")
	for start > 0 && end > 0 {
		cfg_str := s[start + 1:end]
		cfg: u64 = 0
		for {
			comma := strings.index(cfg_str, ",")
			if comma < 0 {
				comma = len(cfg_str)
			}
			n := parse_int_unsafe(cfg_str[:comma])
			assert(n <= n_lights)
			cfg |= 1 << (uint)(n_lights - n)
			if comma >= len(cfg_str) {
				break
			}
			cfg_str = cfg_str[comma + 1:]

		}
		append(conf, cfg)
		s = s[end + 1:]
		start = strings.index(s, "(")
		end = strings.index(s, ")")
	}
}

@(private = "file")
parse_light_diag :: proc(line: string) -> (u64, int) {
	light_diag: u64 = 0
	start := strings.index(line, "[") + 1
	assert(start > 0)
	end := strings.index(line[start:], "]") + start
	assert(end > start)
	for ch in line[start:end] {
		assert(ch == '#' || ch == '.')
		light_diag = (light_diag << 1) | (u64)(ch == '#')
	}
	return light_diag, end - start - 1
}

day10_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	for len(lines) > 0 && len(lines[len(lines) - 1]) == 0 {
		lines = lines[:len(lines) - 1]
	}
	if len(lines) == 0 {
		return 0, 0
	}
	r1: i64 = 0
	for line in lines {
		light_diag: u64 = 0
		n_lights: int = 0
		button_conf := make([dynamic]u64, 0, allocator)
		joltage_req := make([dynamic]int, 0, allocator)
		light_diag, n_lights = parse_light_diag(line)
		parse_button_conf(line, n_lights, &button_conf)
		parse_joltage_req(line, &joltage_req)
		r1 += configure_indicator_lights(light_diag, button_conf[:])
	}
	return r1, 0
}

@(test)
day10_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[10]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, _ := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 7)
		// testing.expect_value(t, r2, 24)
	}
}

@(test)
day10_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[10]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, _ := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 547)
		// testing.expect_value(t, r2, 1429596008)
	}
}
