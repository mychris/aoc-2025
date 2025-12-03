// SPDX-License-Identifier: MIT License
package lib

import "core:math"
import "core:mem"
import "core:strings"
import "core:testing"

DIAL_MAX :: 100
DIAL_INITIAL :: 50

@(private = "file")
Dial :: struct {
	position:    int,
	actual_zero: int,
	click_zero:  int,
}

@(private = "file")
dial_init :: proc(d: ^Dial) {
	d.position = DIAL_INITIAL
	d.actual_zero = 0
	d.click_zero = 0
}

@(private = "file")
dial_turn :: proc(d: ^Dial, amount_in: int) {
	neg := amount_in < 0
	amount := math.abs(amount_in)

	// Amount might be way bigger than the dial
	d.click_zero += amount / DIAL_MAX
	amount %= DIAL_MAX

	dial_was_zero := d.position == 0
	d.position += neg ? -amount : amount

	if (d.position <= 0 && !dial_was_zero) || (d.position >= DIAL_MAX) {
		d.click_zero += 1
	}
	d.position = ((d.position % DIAL_MAX) + DIAL_MAX) % DIAL_MAX

	if d.position == 0 {
		d.actual_zero += 1
	}
	assert(d.position >= 0 && d.position < DIAL_MAX)
}

day01_run :: proc(input: string, allocator: mem.Allocator) -> (i64, i64) {
	dial: Dial
	dial_init(&dial)
	for line in strings.split_lines(input, allocator) {
		if len(line) == 0 {
			break
		}
		dir := line[0]
		assert(dir == 'L' || dir == 'R')
		amount := parse_int_unsafe(line[1:])
		assert(amount >= 0)
		dial_turn(&dial, (dir == 'L') ? -amount : amount)
	}
	return i64(dial.actual_zero), i64(dial.click_zero)
}

@(test)
day01_t1 :: proc(t: ^testing.T) {
	dial: Dial
	dial_init(&dial)
	dial_turn(&dial, -68)
	testing.expect_value(t, dial.actual_zero, 0)
	dial_turn(&dial, -30)
	testing.expect_value(t, dial.actual_zero, 0)
	dial_turn(&dial, +48)
	testing.expect_value(t, dial.actual_zero, 1)
	dial_turn(&dial, -5)
	testing.expect_value(t, dial.actual_zero, 1)
	dial_turn(&dial, +60)
	testing.expect_value(t, dial.actual_zero, 1)
	dial_turn(&dial, -55)
	testing.expect_value(t, dial.actual_zero, 2)
	dial_turn(&dial, -1)
	testing.expect_value(t, dial.actual_zero, 2)
	dial_turn(&dial, -99)
	testing.expect_value(t, dial.actual_zero, 3)
	dial_turn(&dial, +14)
	testing.expect_value(t, dial.actual_zero, 3)
	dial_turn(&dial, -82)
	testing.expect_value(t, dial.actual_zero, 3)
}

@(test)
day01_t2 :: proc(t: ^testing.T) {
	dial: Dial
	dial_init(&dial)
	dial_turn(&dial, -68)
	testing.expect_value(t, dial.click_zero, 1)
	dial_turn(&dial, -30)
	testing.expect_value(t, dial.click_zero, 1)
	dial_turn(&dial, +48)
	testing.expect_value(t, dial.click_zero, 2)
	dial_turn(&dial, -5)
	testing.expect_value(t, dial.click_zero, 2)
	dial_turn(&dial, +60)
	testing.expect_value(t, dial.click_zero, 3)
	dial_turn(&dial, -55)
	testing.expect_value(t, dial.click_zero, 4)
	dial_turn(&dial, -1)
	testing.expect_value(t, dial.click_zero, 4)
	dial_turn(&dial, -99)
	testing.expect_value(t, dial.click_zero, 5)
	dial_turn(&dial, +14)
	testing.expect_value(t, dial.click_zero, 5)
	dial_turn(&dial, -82)
	testing.expect_value(t, dial.click_zero, 6)
}

@(test)
day01_example_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[1]

	input := input_for_day(spec.day, true)
	testing.expectf(t, len(input) > 0, "example_day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 3)
		testing.expect_value(t, r2, 6)
	}
}

@(test)
day01_my_personal_input :: proc(t: ^testing.T) {
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)
	spec := &day_specs[1]

	input := input_for_day(spec.day, false)
	testing.expectf(t, len(input) > 0, "personal day%02d.txt input file not found", spec.day)
	if !testing.failed(t) {
		r1, r2 := spec.solve(input, mem.dynamic_arena_allocator(&arena))
		testing.expect_value(t, r1, 1177)
		testing.expect_value(t, r2, 6768)
	}
}
