package main

import "ui"
import "gui"
import rl "vendor:raylib"


PageManagerPages :: enum {
    BlankPage,
    HomePage,
}

PageManager :: struct {
    page: rawptr,
    which: PageManagerPages,
}

SwitchPage :: proc(pm: ^PageManager, page: PageManagerPages) {
    ClosePages(pm)

    pm.which = page

    switch pm.which {
        case .BlankPage:
            break
        case .HomePage:
            pm.page = gui.CreateHomePage()
    }
}

RenderPage :: proc(pm: ^PageManager, rect: rl.Rectangle) {
    switch pm.which {
        case .BlankPage:
            break
        case .HomePage:
            page := (^gui.HomePage)(pm.page)
            ui.RenderWidget(page.page, rect)
    }
}

ClosePages :: proc(pm: ^PageManager) {
    switch pm.which {
        case .BlankPage:
            break
        case .HomePage:
            page := (^gui.HomePage)(pm.page)
            gui.DeleteHomePage(page)
    }
}

