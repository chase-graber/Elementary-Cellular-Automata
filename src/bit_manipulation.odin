package main

import "core:math/rand"

// [SECTION] Num -> Bits

// Takes in an unsigned integer of ambiguous type, returns it's bits as a []u8 with length 8 * size_of(type)
get_uint_as_bits :: proc{
    get_u128_as_bits,
    get_u8_as_bits,
}

// Returns the binary digits of a 128-bit unsigned integer as an array
get_u128_as_bits :: proc(num: u128) -> (digits: [128]u8) {
    // Loop through each binary digit
    for shift in 0..<128 do digits[shift] = u8((num >> u8(shift)) % 2) // Get last binary digit of the shifted value
    return
}

// Same as get_u128_as_bits, but for u8
get_u8_as_bits :: proc(num: u8) -> (digits: [8]u8) {
    for shift in 0..<8 do digits[shift] = (num >> u8(shift)) % 2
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

NUM_BITS_TO_SHIFT_U32_TO_U8 :: 24

// Generates a random 8-bit unsigned integer
random_uint8 :: proc() -> (num: u8) {

    num = u8(rand.uint32() >> NUM_BITS_TO_SHIFT_U32_TO_U8)
    return
}
