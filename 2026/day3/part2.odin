#!/usr/bin/env -S odin run -o:speed -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"
import "core:slice"
import "core:os"

Field :: struct {
    chars: string,
    width, height, stride: uint,
}

load_field :: proc(input: string) -> Field {
    width := strings.index(input, "\n")
    stride := width + 1
    height := len(input) / stride
    return {
        chars  = input,
        width  = auto_cast width,
        stride = auto_cast stride,
        height = auto_cast height
    }
}

field_get_i2 :: proc(field: Field, x, y: uint) -> bool {
    if x < 0 || x >= field.width || y < 0 || y >= field.height do return false
    return field.chars[y * field.stride + x] == '#'
}

Point :: [2]uint

field_get_v :: proc(field: Field, pos: Point) -> bool {
    return field_get_i2(field, pos.x, pos.y)
}

field_get :: proc{field_get_i2, field_get_v}

print_points :: proc(field: Field, points: []Point) {
    for y in 0..<field.height {
        for x in 0..<field.width {
            if slice.contains(points, {x, y}) do fmt.print("\x1b[31m")
            fmt.print(field.chars[y * field.stride + x:][:1])
            if slice.contains(points, {x, y}) do fmt.print("\x1b[0m")
        }
        fmt.println()
    }
    fmt.println()
}

Square :: [4]Point

main :: proc() {
    //field := load_field(string(#load("real_input.txt")))
    input, err := os.read_entire_file("real_input.txt", context.allocator)
    if err != nil do return
    defer delete(input)

    field := load_field(string(input))

    squares: map[Square]struct{}
    defer delete(squares)

    for y in 0..<field.height {
        for x in 0..<field.width {
            rem_width := field.width - x
            rem_height := field.height - y
            for dx in 0..<rem_width {
                for dy in 0..<rem_height {
                    if dx == 0 && dy == 0 do continue

                    // we need to get {dx, dy} and rotate it 90, 180, 270 degrees to make a square
                    d0   := Point{ dx,  dy}
                    d90  := Point{ dy, -dx}
                    d180 := Point{-dx, -dy}
                    d270 := Point{-dy,  dx}
                    
                    // corners of the square
                    v0 := Point{x, y}
                    v1 := v0 + d0
                    v2 := v1 + d90
                    v3 := v2 + d180
                    if v3 + d270 != v0 do unreachable() // sanity check
                    if (
                        field_get(field, v0)
                     && field_get(field, v1)
                     && field_get(field, v2)
                     && field_get(field, v3)
                    ) {
                        square := Square{v0, v1, v2, v3}
                        // Normalize the squares so that the same 4 points are always the same Square
                        slice.sort_by_key(square[:], proc(p: Point) -> uint {
                            return (p.y << 32) | p.x
                        })
                        squares[square] = {}

                        //fmt.printfln("Found square starting at {} in direction {}", v0, d0)
                        //print_points(field, square[:])
                    }
                }
            }
        }
    }
    fmt.println(len(squares))
}

