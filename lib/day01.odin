package lib

import "core:fmt"
import "core:math"
import "core:mem"
import "core:strconv"
import "core:strings"
import "core:testing"

DIAL_MAX :: 100
DIAL_INITIAL :: 50

Dial :: struct {
	position:    int,
	actual_zero: int,
	click_zero:  int,
}

dial_init :: proc(d: ^Dial) {
	d.position = DIAL_INITIAL
	d.actual_zero = 0
	d.click_zero = 0
}

dial_turn :: proc(d: ^Dial, amount: int) {
	neg := amount < 0
	amount := math.abs(amount)

	// Amount might be way bigger than the dial
	d.click_zero += amount / DIAL_MAX
	amount %= DIAL_MAX

	dial_was_zero := d.position == 0
	d.position += neg ? -amount : amount

	if ((d.position <= 0 && !dial_was_zero) || (d.position >= DIAL_MAX)) {
		d.click_zero += 1
	}
	d.position = ((d.position % DIAL_MAX) + DIAL_MAX) % DIAL_MAX

	if (d.position == 0) {
		d.actual_zero += 1
	}
	assert(d.position >= 0 && d.position < DIAL_MAX)
}

day01_run :: proc(input: string, allocator: mem.Allocator) {
	dial: Dial
	dial_init(&dial)
	for line in strings.split_lines(input, allocator) {
		if (len(line) == 0) {
			break
		}
		dir := line[0]
		assert(dir == 'L' || dir == 'R')
		amount := parse_int_unsafe(line[1:])
		assert(amount >= 0)
		dial_turn(&dial, (dir == 'L') ? -amount : amount)
	}
	fmt.printf("[ %d, %d ]\n", dial.actual_zero, dial.click_zero)
}

day01_example :: proc(allocator: mem.Allocator) {
	day01_run(string(#load("../inputs/example_day01.txt")), allocator)
}

@(test)
day01_t1 :: proc(t: ^testing.T) {
	dial: Dial
	dial_init(&dial)
	dial_turn(&dial, -68)
	testing.expect(t, dial.actual_zero == 0)
	dial_turn(&dial, -30)
	testing.expect(t, dial.actual_zero == 0)
	dial_turn(&dial, +48)
	testing.expect(t, dial.actual_zero == 1)
	dial_turn(&dial, -5)
	testing.expect(t, dial.actual_zero == 1)
	dial_turn(&dial, +60)
	testing.expect(t, dial.actual_zero == 1)
	dial_turn(&dial, -55)
	testing.expect(t, dial.actual_zero == 2)
	dial_turn(&dial, -1)
	testing.expect(t, dial.actual_zero == 2)
	dial_turn(&dial, -99)
	testing.expect(t, dial.actual_zero == 3)
	dial_turn(&dial, +14)
	testing.expect(t, dial.actual_zero == 3)
	dial_turn(&dial, -82)
	testing.expect(t, dial.actual_zero == 3)
}

@(test)
day01_t2 :: proc(t: ^testing.T) {
	dial: Dial
	dial_init(&dial)
	dial_turn(&dial, -68)
	testing.expect(t, dial.click_zero == 1)
	dial_turn(&dial, -30)
	testing.expect(t, dial.click_zero == 1)
	dial_turn(&dial, +48)
	testing.expect(t, dial.click_zero == 2)
	dial_turn(&dial, -5)
	testing.expect(t, dial.click_zero == 2)
	dial_turn(&dial, +60)
	testing.expect(t, dial.click_zero == 3)
	dial_turn(&dial, -55)
	testing.expect(t, dial.click_zero == 4)
	dial_turn(&dial, -1)
	testing.expect(t, dial.click_zero == 4)
	dial_turn(&dial, -99)
	testing.expect(t, dial.click_zero == 5)
	dial_turn(&dial, +14)
	testing.expect(t, dial.click_zero == 5)
	dial_turn(&dial, -82)
	testing.expect(t, dial.click_zero == 6)
}
