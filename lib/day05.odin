// SPDX-License-Identifier: MIT License
package lib

import "core:mem"
import "core:sort"
import "core:strings"
import "core:testing"

@(private = "file")
Range :: struct {
	from: int,
	to:   int,
}

@(private = "file")
merge_fresh_ranges :: proc(db: ^[dynamic]Range) {
	if len(db) <= 1 {
		return
	}
	changed := true
	for changed {
		changed = false
		sort.heap_sort_proc(db[:], proc(r1: Range, r2: Range) -> int {
			return r2.from - r1.from
		})
		for len(db) > 0 && db[len(db) - 1].from > db[len(db) - 1].to {
			pop(db)
		}
		for i := len(db) - 2; i >= 0; i -= 1 {
			if db[i + 1].to >= db[i].from {
				db[i + 1].to = max(db[i + 1].to, db[i].to)
				db[i].from = 1
				db[i].to = 0
				changed = true
			}
		}
	}
	sort.heap_sort_proc(db[:], proc(r1: Range, r2: Range) -> int {
		return r1.from - r2.from
	})
}

@(private = "file")
is_ingredient_fresh :: proc(db: []Range, ingr: int) -> bool {
	for &entry in db {
		if ingr >= entry.from && ingr <= entry.to {
			return true
		}
	}
	return false
}

day05_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	lines := strings.split_lines(input, allocator)
	if len(lines) == 0 {
		return 0, 0
	}
	cnt_fresh: i64 = 0
	cnt_fresh_ids: i64 = 0
	fresh_ranges := make([dynamic]Range, 0, allocator)
	ingredient_list := make([dynamic]int, 0, allocator)
	parse_db := true
	for line in lines {
		if parse_db {
			if len(line) == 0 {
				parse_db = false
				continue
			}
			dash_idx := strings.index(line, "-")
			assert(dash_idx > 0)
			from := parse_int_unsafe(line[:dash_idx])
			to := parse_int_unsafe(line[dash_idx + 1:])
			if from > to {
				from, to = to, from
			}
			append(&fresh_ranges, Range{from, to})
		} else {
			if len(line) == 0 {
				break
			}
			ingr := parse_int_unsafe(line)
			append(&ingredient_list, ingr)
		}
	}
	merge_fresh_ranges(&fresh_ranges)
	for ingr in ingredient_list {
		if is_ingredient_fresh(fresh_ranges[:], ingr) {
			cnt_fresh += 1
		}
	}
	for &entry in fresh_ranges {
		cnt_fresh_ids += i64(entry.to - entry.from + 1)
	}
	return cnt_fresh, cnt_fresh_ids
}

@(test)
day05_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[5]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 3)
		testing.expect_value(t, r2, 14)
	}
}

@(test)
day05_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[5]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 739)
		testing.expect_value(t, r2, 344486348901788)
	}
}
