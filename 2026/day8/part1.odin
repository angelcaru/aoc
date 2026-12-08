#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"

main :: proc() {
    EXAMPLE :: false

    when EXAMPLE {
        seed := "abcde"
        pw_start := 60
        pw_len := 8
    } else {
        seed := "cdnbhrvq"
        pw_start := 1290
        pw_len := 16
    }

    pw_start -= 1 // problem is 1-indexed, odin is 0-indexed

    sb: strings.Builder
    strings.write_string(&sb, seed)

    for n := 1; len(sb.buf) < pw_start + pw_len; n += 1 {
        for i := n + n - 2; i >= n - 1; i -= 1 {
            strings.write_byte(&sb, sb.buf[i])
        }
        fmt.printfln("Step {}: {}", n, strings.to_string(sb))
    }
    fmt.println("Pass password word:", strings.to_string(sb)[pw_start:][:pw_len])
}

