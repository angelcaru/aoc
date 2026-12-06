#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "common"

grid_find :: proc(grid: common.Grid, light: common.Light) -> (coords: [2]int, found: bool) {
    for y in 0..<grid.size {
        for x in 0..<grid.size {
            if common.grid_at(grid, x, y)^ == light {
                return {int(x), int(y)}, true
            }
        }
    }
    return {}, false
}

main :: proc() {
    //input := string(#load("example_input.txt"))
    input := string(#load("real_input.txt"))

    conns := common.parse_conns(input)
    defer delete(conns)

    grid := common.make_grid_from_conns(conns)
    common.populate_grid(grid, conns)

    want: map[common.Light][2]int
    want[1] = {47, 30}
    want[2] = {29, 59}
    want[3] = {56, 35}

    have: map[common.Light][2]int
    for light in 1..=3 {
        light := common.Light(light)
        have[light] = grid_find(grid, light) or_else panic("not found")
    }

    rotations: []matrix[2, 2]int = {
        { 1,  0,
          0,  1},
        { 0, -1,
          1,  0},
        {-1,  0,
          0, -1},
        { 0,  1,
         -1,  0}
    }
    flips: []matrix[2, 2]int = {
        { 1,  0,
          0,  1},
        {-1,  0,
          0,  1},
        { 1,  0,
          0, -1}
    }

    for flip in flips {
        rots: for rot, i in rotations {
            irot := rotations[(len(rotations) - i) % len(rotations)]
            assert(rot * irot == rotations[0])
            mat  := rot*flip
            imat := flip*irot
            assert(mat * imat == rotations[0])

            trans := want[1] - have[1]*mat
            for light in 1..=2 {
                light := common.Light(light)
                if imat*have[light] + trans != want[light] {
                    assert(light != 1)
                    continue rots
                }
            }
            fmt.println("Works:", trans, mat)

            v2026 := grid_find(grid, 2026) or_else panic("not found")
            ans := imat*v2026 + trans
            fmt.printfln("Answer: {},{}", ans.x, ans.y)
            return
        }
    }
    fmt.println("nothing works :(((")
}

