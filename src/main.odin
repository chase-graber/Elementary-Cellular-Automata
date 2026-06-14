package main

import rl "vendor:raylib"
import "core:math/rand"

Vec2 :: rl.Vector2 // I don't like typing it all out

// General constants
CELL_SIZE :: 6
WORLD_DIMENSIONS :: 128
SCREEN_DIMENSIONS :: WORLD_DIMENSIONS * CELL_SIZE

World :: struct {
    grid: [WORLD_DIMENSIONS]u128, // Store each row as a 128-bit unsigned integer, each bit represents the state of a cell
    rule: u8, // The Elementary Cellular Automata (ECA) rule to follow (unsigned 8-bit integer, 0-255)
}

// Falls through each row, determining the states of all the cells based on the current ECA rule
determine_cell_states :: proc(world: ^World) {
    rule_bits := get_uint_as_bits(world.rule)

    for row_idx in 1..<WORLD_DIMENSIONS {
        last_row := get_uint_as_bits(world.grid[row_idx - 1])
        row := get_uint_as_bits(u128(0))

        for i in 0..<len(row) {
            pattern: u8 = 0

            // Theres definitely a better way of doing this but its too hot in my room for me to try to find it
            if i != 0 do pattern |= last_row[i - 1] << 2
            pattern |= last_row[i] << 1
            if i != len(row)-1 do pattern |= last_row[i + 1]

            // Set cell at row[i] to the correct state based on the ECA rule and the pattern
            row[i] = rule_bits[pattern]
        }
        world.grid[row_idx] = bits_to_u128(row)
    }
}

// Draws the world grid
draw :: proc(world: ^World) {
    @(static) CELL_DIMENSIONS := Vec2{CELL_SIZE, CELL_SIZE} // Constant size of cells

    // Loop through the world grid
    for num, row in world.grid {
        // Loop through the bits of the row
        for bit, col in get_uint_as_bits(num) {
            if bit == 1 { // Only draw live cells (less draw calls)
                pos := Vec2{f32(col), f32(row)} * CELL_SIZE
                rl.DrawRectangleV(pos, CELL_DIMENSIONS, rl.WHITE)
            } 
        }
    }
}

// Initialize a new world with a defined rule and random first row state
init_world :: proc(rule: u8) -> (world: World) {
    world.rule = rule
    world.grid[0] = rand.uint128()
    determine_cell_states(&world) // Fill in the rest of the rows accordingly

    rl.SetWindowTitle(rl.TextFormat("Elementary Cellular Automata | Rule = %d | Initial State = %d", rule, world.grid[0])) // Change title to properly reflect rule change

    return
}

main :: proc() {
    rl.SetTraceLogLevel(.DEBUG when ODIN_DEBUG else .WARNING)

    rl.InitWindow(SCREEN_DIMENSIONS, SCREEN_DIMENSIONS, "Elementary Cellular Automata | Rule = | Initial State = "); defer rl.CloseWindow() // Title gets changed immediately
    rl.SetTargetFPS(60)

    // World init
    world: World
    world = init_world(random_uint8())

    for !rl.WindowShouldClose() {
        if rl.IsKeyPressed(.R) do world = init_world(random_uint8()) // Reset world on key press

        rl.BeginDrawing(); defer rl.EndDrawing()

        rl.ClearBackground(rl.BLACK)
        draw(&world)
        
        when ODIN_DEBUG do rl.DrawFPS(10, 10)
    }
}
