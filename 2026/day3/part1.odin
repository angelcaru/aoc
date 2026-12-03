#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"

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

field_get :: proc(field: Field, x, y: uint) -> bool {
    return field.chars[y * field.stride + x] == '#'
}

main :: proc() {
    field := load_field(string(#load("real_input.txt")))

    squares := 0
    for y in 0..<field.height {
        for x in 0..<field.width {
            rem_width := field.width - x
            rem_height := field.height - y
            rem_dim := min(rem_width, rem_height)
            for square_size in 1..<rem_dim {
                if (field_get(field, x,               y)
                 && field_get(field, x + square_size, y)
                 && field_get(field, x,               y + square_size)
                 && field_get(field, x + square_size, y + square_size))
                {
                    squares += 1
                }
            }
        }
    }
    fmt.println(squares)
}

