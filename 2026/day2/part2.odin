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

to_freqs :: proc(input: string) -> (freqs: [Color]uint) {
    for char in input {
        switch char {
            case 'r': freqs[.RED] += 1
            case 'o': freqs[.ORANGE] += 1
            case 'y': freqs[.YELLOW] += 1
            case 'g': freqs[.GREEN] += 1
            case 'b': freqs[.BLUE] += 1
            case 'v': freqs[.VIOLET] += 1
            case: continue
        }
    }
    return
}

is_empty :: proc(freqs: [Color]uint) -> bool {
    for freq in freqs {
        if freq != 0 do return false
    }
    return true
}

main :: proc() {
    freqs := to_freqs(string(#load("real_input.txt")))

    pos := 0
    for !is_empty(freqs) {
        curr := Color(pos % len(Color))
        for best_next := curr; true; best_next = Color((int(best_next) - 1 + len(Color)) % len(Color)) {
            if freqs[Color(best_next)] == 0 do continue

            freqs[best_next] -= 1
            pos += 1
            for pos % len(Color) != int(best_next) {
                pos += 1
            }
            break
        }
    }
    fmt.println(pos)
}

