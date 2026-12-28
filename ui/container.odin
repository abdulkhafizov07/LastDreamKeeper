package ui

import rl "vendor:raylib"

Container :: struct {
    layout: Layout,
}

RenderContainer :: proc(container: Container, rect: rl.Rectangle) {
    RenderLayout(container.layout, rect)
}

