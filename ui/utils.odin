package ui


Largest :: proc(items: []$T) -> T {
    best := items[0]
    for x in items[1:] {
        if x > best do best = x
    }
    return best
}

