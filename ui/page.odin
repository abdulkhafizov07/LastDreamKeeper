package ui

import rl "vendor:raylib"

Page :: struct {
    name: string,
    title: string,

    layout: Layout,
}

RenderPage :: proc(page: Page, rect: rl.Rectangle) {
    RenderLayout(page.layout, rect)
}

