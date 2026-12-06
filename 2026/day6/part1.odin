#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:math"
import "core:slice"
import "core:os"
import "common"

main :: proc() {
    //input := string(#load("example_input.txt"))
    input := string(#load("real_input.txt"))

    conns := common.parse_conns(input)
    defer delete(conns)

    grid := common.make_grid_from_conns(conns)
    common.populate_grid(grid, conns)

    //common.grid_print(grid)
    center := grid.size / 2
    common.dump_html(grid, conns, center, center)
    fmt.println("Answer:", common.grid_at(grid, center, center)^)
}

