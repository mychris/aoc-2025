// SPDX-License-Identifier: MIT License
package lib

import "base:intrinsics"
import "core:mem"
import "core:strconv"

DayRun :: proc(input: string, allocator: mem.Allocator) -> (i64, i64)

parse_int_unsafe :: proc(s: string) -> int {
	i, ok := strconv.parse_int(s)
	ensure(ok)
	return i
}

parse_uint_unsafe :: proc(s: string) -> uint {
	i, ok := strconv.parse_uint(s)
	ensure(ok)
	return i
}

count_digits_base_10 :: proc "contextless" (i: $T) -> uint where intrinsics.type_is_integer(T),
	intrinsics.type_is_unsigned(T) {
	if i < 10 {return 1}
	if i < 100 {return 2}
	if i < 1_000 {return 3}
	if i < 10_000 {return 4}
	if i < 100_000 {return 5}
	if i < 1_000_000 {return 6}
	if i < 10_000_000 {return 7}
	if i < 100_000_000 {return 8}
	if i < 1_000_000_000 {return 9}
	if i < 10_000_000_000 {return 10}
	if i < 100_000_000_000 {return 11}
	if i < 1_000_000_000_000 {return 12}
	if i < 10_000_000_000_000 {return 13}
	if i < 100_000_000_000_000 {return 14}
	if i < 1_000_000_000_000_000 {return 15}
	if i < 10_000_000_000_000_000 {return 16}
	if i < 100_000_000_000_000_000 {return 17}
	if i < 1_000_000_000_000_000_000 {return 18}
	if i < 10_000_000_000_000_000_000 {return 19}
	return 20
}
