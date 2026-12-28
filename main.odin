package main

import "core:fmt"
import "core:mem"

import rl "vendor:raylib"

import "ui"
import "gui"

main :: proc() {
    when ODIN_DEBUG {
        track: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track, context.allocator)
        context.allocator = mem.tracking_allocator(&track)

        defer {
            if len(track.allocation_map) > 0 {
                fmt.eprintf("=== %v allocations not freed ===\n",
                    len(track.allocation_map))

                for _, entry in track.allocation_map {
                    fmt.eprintf("- %v bytes @ %v\n",
                        entry.size, entry.location)
                }
            }

            mem.tracking_allocator_destroy(&track)
        }
    }

    rl.SetConfigFlags({ .WINDOW_RESIZABLE, .MSAA_4X_HINT })

    rl.InitWindow(800, 600, "Last Dream Keeper")
    rl.SetWindowMinSize(800, 550)
    defer rl.CloseWindow()

    rl.SetTargetFPS(60)

    pm := PageManager{
        page = nil,
        which = .BlankPage,
    }
    SwitchPage(&pm, .HomePage)

    for !rl.WindowShouldClose() {
        w := rl.GetScreenWidth()
        h := rl.GetScreenHeight()

        rl.BeginDrawing()
        rl.ClearBackground(rl.WHITE)

        RenderPage(&pm, {
            x = 0,
            y = 0,
            width = f32(w),
            height = f32(h),
        })

        rl.DrawFPS(10, 10)

        rl.EndDrawing()
    }
}

