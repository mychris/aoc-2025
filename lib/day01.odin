package lib

import "core:fmt"
import "core:mem"
import "core:strconv"
import "core:strings"

day01_run :: proc(input: string, allocator: mem.Allocator) {
	MAX :: 100
	dial := 50
	count_actual_zero := 0
	count_click_zero := 0
	for line in strings.split_lines(input, allocator) {
		if (len(line) == 0) {
			break
		}
		dir := line[0]
		assert(dir == 'L' || dir == 'R')
		amount, ok := strconv.parse_int(line[1:])
		assert(ok && amount >= 0)

		// Amount might be way bigger than the dial
		count_click_zero += amount / MAX
		amount %= MAX

		dial_was_zero := dial == 0
		dial += (dir == 'L') ? -amount : amount

		if (dial <= 0 && !dial_was_zero) {
			count_click_zero += 1
		} else if (dial >= MAX) {
			count_click_zero += 1
		}
		dial = ((dial % MAX) + MAX) % MAX

		if (dial == 0) {
			count_actual_zero += 1
		}
		assert(dial >= 0 && dial < MAX)
	}
	fmt.printf("[ %d, %d ]\n", count_actual_zero, count_click_zero)
}

day01_example :: proc(allocator: mem.Allocator) {
	day01_run(`L68
L30
R48
L5
R60
L55
L1
L99
R14
L82
`, allocator)
}
