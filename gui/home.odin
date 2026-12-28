package gui

import "../ui"

HomePage :: struct {
    page: ui.Widget,

    widget_arrays: [dynamic]^[]ui.Widget,
    images: [dynamic]^ui.Image,
}

CreateMusicPlayer :: proc(home: ^HomePage) -> ui.Widget {
    widgets := make([]ui.Widget, 2)

    widgets[0] = {
        data = ui.CreateImage("resources/coldplay-hymn-for-the-weekend-fixed.png", { 200, 200 })
    }

    widgets[1] = {
        data = ui.Text {
            text = "Hello world!",
        },
    }

    append(&home.widget_arrays, &widgets)

    return {
        data = ui.Layout {
            type = .Horizontal,
            widgets = widgets,
            justify = .Normal,
        },
        margin = 32,
    }
}

CreateHomePageLayout :: proc(home: ^HomePage) -> ui.Layout {
    widgets := make([]ui.Widget, 2)

    widgets[0] = {
        data = ui.Container {}
    }

    widgets[1] = CreateMusicPlayer(home)

    append(&home.widget_arrays, &widgets)

    return {
        type = .Vertical,
        widgets = widgets,
        justify = .SpaceBetween,
    }
}

CreateHomePage :: proc() -> ^HomePage {
    home := new(HomePage)

    home.page = {
        data = ui.Page {
            name = "home",
            title = "Last Dream Keeper",
            layout = CreateHomePageLayout(home),
        },
    }

    return home
}

DeleteHomePage :: proc(home: ^HomePage) {
    for arr in home.widget_arrays {
        delete(arr^)
    }

    delete(home.widget_arrays)

    for image in home.images {
        ui.CloseImage(image)
    }

    free(home)
}

