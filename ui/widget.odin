package ui


import rl "vendor:raylib"
import "core:fmt"

Widget :: struct {
    data: union {
        Page,
        Text,
        Image,
        Layout,
        Container,
    },
    margin: u32,
}

RenderWidget :: proc(widget: Widget, rect: rl.Rectangle) {
    margin := f32(widget.margin)

    content_width := rect.width - 2 * margin
    content_height := rect.height - 2 * margin
    if content_width < 0 do content_width = 0
    if content_height < 0 do content_height = 0

    content_rect := rl.Rectangle{
        x = rect.x + margin,
        y = rect.y + margin,
        width = content_width,
        height = content_height,
    }

    switch value in widget.data {
    case Page:
        RenderPage(value, content_rect)
    case Text:
        RenderText(value, content_rect)
    case Image:
        RenderImage(value, content_rect)
    case Layout:
        RenderLayout(value, content_rect)
    case Container:
        RenderContainer(value, content_rect)
    }
}

CalculateWidgetMinWidth :: proc(widget: Widget) -> u32 {
    content_width: u32

    switch value in widget.data {
    case Page:
        content_width = u32(rl.GetScreenWidth())
    case Text:
        content_width = u32(rl.MeasureText(cstring(value.text), 22))
    case Image:
        content_width = u32(value.texture.width)
    case Layout:
        content_width = CalculateLayoutMinWidth(value)
    case Container:
        content_width = CalculateLayoutMinWidth(value.layout)
    }

    return content_width + 2 * widget.margin
}

CalculateWidgetMinHeight :: proc(widget: Widget) -> u32 {
    content_height: u32

    switch value in widget.data {
    case Page:
        content_height = u32(rl.GetScreenHeight())
    case Text:
        content_height = 22
    case Image:
        content_height = u32(value.texture.height)
    case Layout:
        content_height = CalculateLayoutMinHeight(value)
    case Container:
        content_height = CalculateLayoutMinHeight(value.layout)
    }

    return content_height + 2 * widget.margin
}

