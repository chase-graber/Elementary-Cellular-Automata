package main

import "base:intrinsics"
import "core:math/rand"

// [SECTION] Num -> Bits

// Takes in an unsigned integer of ambiguous type, returns it's bits as a []u8 with length 8 * size_of(type)
get_num_as_bits :: proc(
	num: $T,
) -> (
	digits: [8 * size_of(num)]u8,
) where intrinsics.type_is_numeric(T) {
	for shift in 0 ..< u8(8 * size_of(num)) do digits[shift] = u8((num >> shift) % 2)
	return
}

// [SECTION] Bits -> Num

// Converts a [128]u8 into a u128
bits_to_u128 :: proc(digits: [128]u8) -> (num: u128 = 0) {
	for bit, shift in digits {
		num |= u128(bit) << u8(127 - shift)
	}
	return
}

// [SECTION] Not really bit manipulation, but it kind of is if you believe

// Generates a random 8-bit unsigned integer
random_uint8 :: proc() -> (num: u8) {
	NUM_BITS_TO_SHIFT_U32_TO_U8 :: 24

	num = u8(rand.uint32() >> NUM_BITS_TO_SHIFT_U32_TO_U8)
	return
}
