package ui

import rl "vendor:raylib"

Text :: struct {
    text: cstring,
}


RenderText :: proc(text: Text, rect: rl.Rectangle) {
    rl.DrawText(text.text, i32(rect.x), i32(rect.y), 22, rl.DARKBLUE)
}

