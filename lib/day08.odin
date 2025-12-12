// SPDX-License-Identifier: MIT License
package lib

import "core:math"
import "core:math/bits"
import "core:mem"
import "core:sort"
import "core:strings"
import "core:testing"

@(private = "file")
Junction_Box :: struct {
	x:       int,
	y:       int,
	z:       int,
	circuit: int,
}

@(private = "file")
Distance :: struct {
	b1:       ^Junction_Box,
	b2:       ^Junction_Box,
	distance: int,
}

@(private = "file")
reset_point_groups :: proc(positions: []Junction_Box) {
	c := 0
	for &p in positions {
		p.circuit = c
		c += 1
	}
}

@(private = "file")
junction_box_distance :: proc(b1: ^Junction_Box, b2: ^Junction_Box) -> int {
	dist := (b1.x - b2.x) * (b1.x - b2.x)
	dist += (b1.y - b2.y) * (b1.y - b2.y)
	return dist + (b1.z - b2.z) * (b1.z - b2.z)
}

@(private = "file")
connect :: proc(b1: ^Junction_Box, b2: ^Junction_Box, positions: []Junction_Box) -> bool {
	set_circuit := b1.circuit
	rm_circuit := b2.circuit
	if set_circuit != rm_circuit {
		for &p in positions {
			if p.circuit == rm_circuit {
				p.circuit = set_circuit
			}
		}
	}
	return set_circuit != rm_circuit
}

@(private = "file")
connect_junction_boxes :: proc(
	positions: []Junction_Box,
	distances: []Distance,
	n_connections: int,
) -> (
	^Junction_Box,
	^Junction_Box,
) {
	n_circuits := len(positions)
	n := math.min(n_connections, len(distances))
	b1: ^Junction_Box = nil
	b2: ^Junction_Box = nil
	for &d in distances[:n] {
		b1 = d.b1
		b2 = d.b2
		if connect(d.b1, d.b2, positions) {
			n_circuits -= 1
			if n_circuits == 1 {
				break
			}
		}
	}
	return b1, b2
}

day08_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	for len(lines) > 0 && len(lines[len(lines) - 1]) == 0 {
		lines = lines[:len(lines) - 1]
	}
	if len(lines) == 0 {
		return 0, 0
	}
	// parse the input
	positions := make([dynamic]Junction_Box, 0, allocator)
	for line in lines {
		c1 := strings.index(line, ",")
		c2 := strings.index(line[c1 + 1:], ",")
		assert(c2 > 0 && c1 > 0)
		c2 += c1 + 1
		x := parse_int_unsafe(line[:c1])
		y := parse_int_unsafe(line[c1 + 1:c2])
		z := parse_int_unsafe(line[c2 + 1:])
		append(&positions, Junction_Box{x, y, z, 0})
	}
	// calculate all distances and sort them
	distances := make([dynamic]Distance, 0, len(positions) * len(positions) / 2, allocator)
	for left_idx in 0 ..< len(positions) {
		for right_idx in (left_idx + 1) ..< len(positions) {
			b1 := &positions[left_idx]
			b2 := &positions[right_idx]
			dist := junction_box_distance(b1, b2)
			append(&distances, Distance{b1, b2, dist})
		}
	}
	sort.heap_sort_proc(distances[:], proc(left: Distance, right: Distance) -> int {
		return (int)(left.distance) - (int)(right.distance)
	})

	r1: i64 = 1
	r2: i64 = 1
	{
		// A bit hacky, but there are different constants for the
		// example and the actual input
		n_connections := 10
		if len(lines) > 20 {
			n_connections = 1000
		}
		reset_point_groups(positions[:])
		connect_junction_boxes(positions[:], distances[:], n_connections)
		// calculate the size of the circuits
		circuit_size := make([]i64, len(positions), allocator)
		for &p in positions {
			circuit_size[p.circuit] += 1
		}
		// sort the groups by size and calculate the solution
		sort.heap_sort_proc(circuit_size[:], proc(left: i64, right: i64) -> int {
			return (int)(right - left)
		})
		r1 = circuit_size[0] * circuit_size[1] * circuit_size[2]
	}
	{
		reset_point_groups(positions[:])
		b1, b2 := connect_junction_boxes(positions[:], distances[:], bits.INT_MAX)
		r2 = (i64)(b1.x) * (i64)(b2.x)
	}
	return r1, r2
}

@(test)
day08_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[8]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 40)
		testing.expect_value(t, r2, 25272)
	}
}

@(test)
day08_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[8]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 57970)
		testing.expect_value(t, r2, 8520040659)
	}
}
