package main

import "base:intrinsics"
import "core:math/rand"

// Gets the bit of a number at whatever index
get_bit :: #force_inline proc(num: $T, idx: i16) -> u8 where intrinsics.type_is_numeric(T) {
	return u8(num >> u16(idx)) & 1 if idx < 8 * size_of(T) else 0
}

// Generates a random 8-bit unsigned integer
random_uint8 :: proc() -> (num: u8) {
	NUM_BITS_TO_SHIFT_U32_TO_U8 :: 24

	num = u8(rand.uint32() >> NUM_BITS_TO_SHIFT_U32_TO_U8)
	return
}
