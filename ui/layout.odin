package ui

import "core:math"
import rl "vendor:raylib"


Layout :: struct {
    type: enum {
        Horizontal,
        Vertical,
    },
    widgets: []Widget,
    gap: f32,
    justify: enum {
        Normal,
        SpaceBetween,
    }
}

RenderLayout :: proc(layout: Layout, rect: rl.Rectangle) {
    n := len(layout.widgets)
    if n == 0 do return

    gap := layout.gap

    switch layout.type {
    case .Horizontal:
        if layout.justify == .SpaceBetween {
            total_width: f32
            for widget in layout.widgets {
                total_width += f32(CalculateWidgetMinWidth(widget))
            }

            if n > 1 {
                gap = (rect.width - total_width) / f32(n - 1)
                if gap < 0 do gap = 0
            }

            x := rect.x
            for widget in layout.widgets {
                item_width := f32(CalculateWidgetMinWidth(widget))

                RenderWidget(widget, {
                    x = x,
                    y = rect.y,
                    width = item_width,
                    height = rect.height,
                })

                x += item_width + gap
            }
        } else {
            gap_count := n - 1
            item_width := (rect.width - gap * f32(gap_count)) / f32(n)

            for widget, index in layout.widgets {
                RenderWidget(widget, {
                    x = rect.x + f32(index) * (item_width + gap),
                    y = rect.y,
                    width = item_width,
                    height = rect.height,
                })
            }
        }

    case .Vertical:
        if layout.justify == .SpaceBetween {
            total_height: f32
            for widget in layout.widgets {
                total_height += f32(CalculateWidgetMinHeight(widget))
            }

            if n > 1 {
                gap = (rect.height - total_height) / f32(n - 1)
                if gap < 0 do gap = 0
            }

            y := rect.y
            for widget in layout.widgets {
                item_height := f32(CalculateWidgetMinHeight(widget))

                RenderWidget(widget, {
                    x = rect.x,
                    y = y,
                    width = rect.width,
                    height = item_height,
                })

                y += item_height + gap
            }
        } else {
            gap_count := n - 1
            item_height := (rect.height - gap * f32(gap_count)) / f32(n)

            for widget, index in layout.widgets {
                RenderWidget(widget, {
                    x = rect.x,
                    y = rect.y + f32(index) * (item_height + gap),
                    width = rect.width,
                    height = item_height,
                })
            }
        }
    }
}

CalculateLayoutMinWidth :: proc(layout: Layout) -> u32 {
    result: u32

    switch layout.type {
    case .Horizontal:
        for widget in layout.widgets {
            result += CalculateWidgetMinWidth(widget)
        }

        if len(layout.widgets) > 1 {
            result += u32(layout.gap * f32(len(layout.widgets) - 1))
        }

    case .Vertical:
        for widget in layout.widgets {
            width := CalculateWidgetMinWidth(widget)
            if width > result do result = width
        }
    }

    return result
}

CalculateLayoutMinHeight :: proc(layout: Layout) -> u32 {
    result: u32

    switch layout.type {
    case .Horizontal:
        for widget in layout.widgets {
            height := CalculateWidgetMinHeight(widget)
            if height > result do result = height
        }

    case .Vertical:
        for widget in layout.widgets {
            result += CalculateWidgetMinHeight(widget)
        }

        if len(layout.widgets) > 1 {
            result += u32(layout.gap * f32(len(layout.widgets) - 1))
        }
    }

    return result
}

