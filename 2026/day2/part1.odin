#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"

Color :: enum {
    RED,
    ORANGE,
    YELLOW,
    GREEN,
    BLUE,
    VIOLET,
}

main :: proc() {
    INPUT :: string(#load("real_input.txt"))

    pos := 0
    for char in INPUT {
        color: Color
        switch char {
            case 'r': color = .RED
            case 'o': color = .ORANGE
            case 'y': color = .YELLOW
            case 'g': color = .GREEN
            case 'b': color = .BLUE
            case 'v': color = .VIOLET
            case: continue
        }
        pos += 1
        for pos % len(Color) != int(color) {
            pos += 1
        }
    }
    fmt.println(pos)
}

