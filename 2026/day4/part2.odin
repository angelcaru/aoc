#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"

main :: proc() {
    input := string(#load("real_input.txt"))

    barcode_sb: strings.Builder
    defer strings.builder_destroy(&barcode_sb)

    for line in strings.split_lines_iterator(&input) {
        line := strings.trim(line, cutset="\n")
        strings.write_string(&barcode_sb, line)
    }
    barcode := strings.to_string(barcode_sb)
    
    instrs: strings.Builder
    defer strings.builder_destroy(&instrs)

    instr_counts: for n in 1..=len(barcode) {
        strings.builder_reset(&instrs)
        strings.write_string(&instrs, barcode[:n])
        for i in 0..<len(barcode) {
            char := &instrs.buf[i % len(instrs.buf)]
            if char^ == '?' do char^ = barcode[i]
            if char^ != barcode[i] && barcode[i] != '?' do continue instr_counts
        }
        break
    }

    fmt.printfln("Instructions: {}", strings.to_string(instrs))
    fmt.println("Answer:", len(instrs.buf))
}

