// SPDX-License-Identifier: MIT License
package lib

import "core:math"
import "core:mem"
import "core:sort"
import "core:strings"
import "core:testing"

@(private = "file")
Point :: struct {
	x: int,
	y: int,
}

@(private = "file")
Area :: struct {
	p1:   Point,
	p2:   Point,
	area: i64,
}

@(private = "file")
Edge :: struct {
	xy:  int,
	yx1: int,
	yx2: int,
}

@(private = "file")
fill_edges :: proc(points: []Point, ve: ^[dynamic]Edge, he: ^[dynamic]Edge) {
	for p1, idx in points {
		p2 := points[(idx + 1) % len(points)]
		if p1.x == p2.x {
			append(ve, Edge{p1.x, math.min(p1.y, p2.y), math.max(p1.y, p2.y)})
		} else {
			assert(p1.y == p2.y)
			append(he, Edge{p1.y, math.min(p1.x, p2.x), math.max(p1.x, p2.x)})
		}
	}
}

@(private = "file")
point_in_poly :: proc(p: Point, ve: []Edge) -> bool {
	cnt := 0
	for &e in ve {
		if e.yx1 <= p.y && p.y < e.yx2 && e.xy < p.x {
			cnt += 1
		}
	}
	return cnt % 2 == 1
}

@(private = "file")
check_rectangle :: proc(p1: Point, p2: Point, points: []Point, ve: []Edge, he: []Edge) -> bool {
	x_min := math.min(p1.x, p2.x)
	x_max := math.max(p1.x, p2.x)
	y_min := math.min(p1.y, p2.y)
	y_max := math.max(p1.y, p2.y)
	corners := [4]Point {
		Point{x_min, y_min},
		Point{x_min, y_max},
		Point{x_max, y_min},
		Point{x_max, y_max},
	}

	for corner in corners {
		if corner == p1 || corner == p2 {
			continue
		}
		test := false
		if !test {
			for p in points {
				if p.x == corner.x && p.y == corner.y {
					test = true
					break
				}
			}
		}
		if !test && !point_in_poly(corner, ve) {
			return false
		}
	}

	for e in he {
		if y_min < e.xy && e.xy < y_max {
			if e.yx2 > x_min && e.yx1 < x_max {
				return false
			}
		}
	}

	for e in ve {
		if x_min < e.xy && e.xy < x_max {
			if !(e.yx2 <= y_min || e.yx1 >= y_max) {
				return false
			}
		}
	}
	return true
}

day09_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	for len(lines) > 0 && len(lines[len(lines) - 1]) == 0 {
		lines = lines[:len(lines) - 1]
	}
	if len(lines) == 0 {
		return 0, 0
	}
	points := make([dynamic]Point, 0, len(lines), allocator)
	for line in lines {
		comma := strings.index(line, ",")
		assert(comma > 0)
		x := parse_int_unsafe(line[:comma])
		y := parse_int_unsafe(line[comma + 1:])
		append(&points, Point{x, y})
	}

	areas := make([dynamic]Area, 0, len(points) * len(points) / 2, allocator)
	for p1, p1_idx in points {
		for p2 in points[p1_idx + 1:] {
			area := Area{p1, p2, (i64)((math.abs(p1.x - p2.x) + 1) * (math.abs(p1.y - p2.y) + 1))}
			append(&areas, area)
		}
	}

	sort.heap_sort_proc(areas[:], proc(a1: Area, a2: Area) -> int {
		return (int)(a2.area - a1.area)
	})
	r1: i64 = areas[0].area

	ve := make([dynamic]Edge, 0, allocator)
	he := make([dynamic]Edge, 0, allocator)
	fill_edges(points[:], &ve, &he)

	r2: i64 = 0
	for a in areas {
		if check_rectangle(a.p1, a.p2, points[:], ve[:], he[:]) {
			r2 = a.area
			break
		}
	}
	return r1, r2
}

@(test)
day09_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[9]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 50)
		testing.expect_value(t, r2, 24)
	}
}

@(test)
day09_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[9]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 4755429952)
		testing.expect_value(t, r2, 1429596008)
	}
}
