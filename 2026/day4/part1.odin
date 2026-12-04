#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"

main :: proc() {
    input := string(#load("real_input.txt"))
    
    answer := 0

    instrs: strings.Builder
    defer strings.builder_destroy(&instrs)
    for line in strings.split_lines_iterator(&input) {
        line := strings.trim(line, cutset="\n")
        fmt.println("---", line, "---")

        instr_counts: for n in 1..=len(line) {
            strings.builder_reset(&instrs)
            strings.write_string(&instrs, line[:n])
            for i in 0..<len(line) {
                char := &instrs.buf[i % len(instrs.buf)]
                if char^ == '?' do char^ = line[i]
                if char^ != line[i] && line[i] != '?' do continue instr_counts
            }
            break
        }

        fmt.printfln("Instructions: {}", strings.to_string(instrs))
        answer += len(instrs.buf)
    }

    fmt.println("Answer:", answer)
}

