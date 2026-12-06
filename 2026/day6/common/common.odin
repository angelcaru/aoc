package day6

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:math"
import "core:slice"
import "core:os"

Light :: u16

Grid :: struct {
    data: [^]Light,
    size: uint,
}

grid_make :: proc(size: uint) -> Grid {
    return {
        data = make([^]Light, size*size),
        size = size
    }
}

grid_at :: proc(grid: Grid, x, y: uint) -> ^Light {
    assert(x < grid.size && y < grid.size)
    return &grid.data[y * grid.size + x]
}

grid_print :: proc(grid: Grid) {
    for y in 0..<grid.size {
        if y != 0 {
            for x in 0..<grid.size {
                fmt.print("|  ")
            }
            fmt.println()
        }

        for x in 0..<grid.size {
            if x != 0 do fmt.print("--")
            fmt.print(grid_at(grid, x, y)^)
        }
        fmt.println()
    }
}

grid_nbors :: proc(grid: Grid, x, y: uint) -> (nbors: [dynamic; 4][2]uint) {
    if x > 0 do append(&nbors, {x-1, y})
    if y > 0 do append(&nbors, {x, y-1})
    if x < grid.size - 1 do append(&nbors, {x+1, y})
    if y < grid.size - 1 do append(&nbors, {x, y+1})
    return
}

Conns :: map[Light][dynamic; 4]Light

dump_html :: proc(grid: Grid, conns: Conns, hlx, hly: uint) {
    html: strings.Builder
    defer strings.builder_destroy(&html)

    fmt.sbprintf(&html, "<h1>Conns</h1>")
    fmt.sbprintf(&html, "<table>")
    fmt.sbprintf(&html, "  <tr>")
    fmt.sbprintf(&html, "    <th>Light</th>")
    fmt.sbprintf(&html, "    <th>Connections</th>")
    fmt.sbprintf(&html, "  </tr>")
    for light in 1..=grid.size*grid.size {
        light := Light(light)
        if grid_at(grid, hlx, hly)^ == light {
            fmt.sbprintf(&html, "<tr style='background: red'>")
        } else {
            fmt.sbprintf(&html, "<tr>")
        }
        fmt.sbprintf(&html, "<td>{}</td>", light)
        fmt.sbprintf(&html, "<td>{}</td>", conns[light])
        fmt.sbprintf(&html, "</tr>")
    }
    fmt.sbprintf(&html, "</table>")

    fmt.sbprintf(&html, "<h1>Grid</h1>")
    fmt.sbprintf(&html, "<table>")
    for y in 0..<grid.size {
        fmt.sbprintf(&html, "<tr>")
        for x in 0..<grid.size {
            if x == hlx && y == hly {
                fmt.sbprintf(&html, "<td style='background: red'>{}</td>", grid_at(grid, x, y)^)
            } else {
                fmt.sbprintf(&html, "<td>{}</td>", grid_at(grid, x, y)^)
            }
        }
        fmt.sbprintf(&html, "</tr>")
    }
    fmt.sbprintf(&html, "</table>")

    err := os.write_entire_file("grid.html", html.buf[:]);
    if err != nil {
        fmt.eprintln("WARNING: could not save grid.html")
    } else {
        fmt.println("Saved grid to grid.html")
    }
}

grid_place :: proc(grid: Grid, conns: Conns, x, y: uint, light: Light) -> (ok: bool) {
    if len(grid_nbors(grid, x, y)) != len(conns[light]) do return false
    grid_at(grid, x, y)^ = light

    my_conns := conns[light]
    // First pass: Get rid of conns we already have
    for nbor in grid_nbors(grid, x, y) {
        nx := nbor.x
        ny := nbor.y
        actual_nbor := grid_at(grid, nx, ny)
        if actual_nbor^ != 0 {
            idx := slice.linear_search(my_conns[:], actual_nbor^) or_return
            unordered_remove(&my_conns, idx)
        }
    }

    // Second pass: Place new conns
    for nbor in grid_nbors(grid, x, y) {
        nx := nbor.x
        ny := nbor.y
        actual_nbor := grid_at(grid, nx, ny)
        if actual_nbor^ == 0 {
            if len(my_conns) == 0 {
                fmt.eprintln("Got stuck at", x, y)
                dump_html(grid, conns, x, y)
                panic("")
            }
            for choice, idx in my_conns {
                if !grid_place(grid, conns, nx, ny, choice) {
                    grid_at(grid, nx, ny)^ = 0
                    continue
                } else {
                    break
                }
            }
        }
    }
    return true
}

parse_conns :: proc(input: string) -> (conns: Conns) {
    input := input
    for line in strings.split_lines_iterator(&input) {
        line := strings.trim(line, cutset="\n")
        light_id_s := strings.split_by_byte_iterator(&line, '-') or_else panic("eric whyyy")
        light_id   := Light(strconv.parse_uint(light_id_s)       or_else panic("eric whyyy"))

        //fmt.println(light_id)
        for conn in strings.split_by_byte_iterator(&line, ',') {
            conn := Light(strconv.parse_uint(conn) or_else panic("eric whyyy"))
            //fmt.println(" ", conn)

            if !(light_id in conns) do conns[light_id] = {}
            if append(&conns[light_id], conn) == 0 do panic("too many connections")

            if !(conn in conns) do conns[conn] = {}
            if append(&conns[conn], light_id) == 0 do panic("too many connections")
        }
    }
    //fmt.println(conns)
    return
}

make_grid_from_conns :: proc(conns: Conns) -> Grid {
    grid_size_f := math.sqrt(f64(len(conns)))
    assert(grid_size_f == math.floor(grid_size_f))
    grid_size := uint(grid_size_f)
    assert(grid_size % 2 == 1) // problem asks for the middle, which doesn't make sense on an even grid

    fmt.printfln("{}x{} grid", grid_size, grid_size)
    return grid_make(grid_size)
}


populate_grid :: proc(grid: Grid, conns: Conns) {
    corners: [dynamic; 4]Light
    for light in conns {
        if len(conns[light]) == 2 {
            if append(&corners, light) == 0 do panic("too many corners")
        }
    }
    assert(len(corners) == 4)
    slice.sort(corners[:]) // preemptively preventing an issue where i change the code slightly and a bug appears/disappears because the order of the corners changed
    fmt.println("Corners:", corners)

    grid_place(grid, conns, 0, 0, corners[0])
}

