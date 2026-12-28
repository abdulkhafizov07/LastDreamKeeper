package ui

import "core:strings"

import rl "vendor:raylib"

Image :: struct {
    texture: rl.Texture,
}

CreateImage :: proc(filepath: string, size: rl.Vector2) -> Image {
    filepath_c := strings.clone_to_cstring(filepath)
    defer delete(filepath_c)

    image := rl.LoadImage(filepath_c)
    defer rl.UnloadImage(image)

    rl.ImageResize(&image, i32(size.x), i32(size.y));

    return {
        texture = rl.LoadTextureFromImage(image),
    }
}

RenderImage :: proc(image: Image, rect: rl.Rectangle) {
    rl.DrawTexture(image.texture, i32(rect.x), i32(rect.y), rl.WHITE)
}

CloseImage :: proc(image: ^Image) {
    rl.UnloadTexture(image.texture)
}

