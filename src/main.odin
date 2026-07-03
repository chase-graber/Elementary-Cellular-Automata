package main

import "core:math/rand"
import rl "vendor:raylib"

Vec2 :: rl.Vector2 // I don't like typing it all out

// General constants
CELL_SIZE :: 6
WORLD_DIMENSIONS :: 128
SCREEN_DIMENSIONS :: WORLD_DIMENSIONS * CELL_SIZE

World :: struct {
	grid:     [WORLD_DIMENSIONS]u128, // Store each row as a 128-bit unsigned integer, each bit represents the state of a cell
	eca_rule: u8, // The Elementary Cellular Automata (ECA) rule to follow (unsigned 8-bit integer, 0-255)
}

// Falls through each row, determining the states of all the cells based on the current ECA rule
determine_cell_states :: proc(world: ^World) {
	for row_idx in 1 ..< WORLD_DIMENSIONS {
		last_row := world.grid[row_idx - 1]
		row: u128

		for i in 0 ..< i16(WORLD_DIMENSIONS) {
			pattern: u8

			#unroll for j in -1 ..= i16(1) do pattern |= get_bit(last_row, i + j) << u16(j + 1)

			row |= u128(get_bit(world.eca_rule, i16(pattern))) << u16(i)
		}

		world.grid[row_idx] = row
	}
}

// Draws the world grid
draw :: proc(world: ^World) {
	@(static) CELL_DIMENSIONS := Vec2{CELL_SIZE, CELL_SIZE} // Constant size of cells

	// Loop through the world grid
	for num, row in world.grid {
		// Loop through the bits of the row
		for col in 0 ..< i16(WORLD_DIMENSIONS) {
			if get_bit(num, col) == 1 { 	// Only draw live cells (less draw calls)
				pos := Vec2{f32(col), f32(row)} * CELL_SIZE
				rl.DrawRectangleV(pos, CELL_DIMENSIONS, rl.WHITE)
			}
		}
	}
}

// Initialize a new world with a defined rule and random first row state
init_world :: proc(rule: u8) -> World {
	using world: World

	eca_rule = rule
	grid[0] = rand.uint128()
	determine_cell_states(&world) // Fill in the rest of the rows accordingly

	rl.SetWindowTitle(
		rl.TextFormat(
			"Elementary Cellular Automata | Rule = %d | Initial State = %d",
			rule,
			grid[0],
		),
	) // Change title to properly reflect rule change

	return world
}

main :: proc() {
	rl.SetTraceLogLevel(.DEBUG when ODIN_DEBUG else .WARNING)

	rl.InitWindow(
		SCREEN_DIMENSIONS,
		SCREEN_DIMENSIONS,
		"Elementary Cellular Automata | Rule = | Initial State = ",
	); defer rl.CloseWindow() // Title gets changed immediately
	rl.SetTargetFPS(60)

	// World init
	world := init_world(22)

	for !rl.WindowShouldClose() {
		if rl.IsKeyPressed(.R) do world = init_world(random_uint8()) // Reset world on key press

		rl.BeginDrawing(); defer rl.EndDrawing()

		rl.ClearBackground(rl.BLACK)
		draw(&world)

		when ODIN_DEBUG do rl.DrawFPS(10, 10)
	}
}
