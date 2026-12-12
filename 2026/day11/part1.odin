#!/usr/bin/env -S odin run -file
// Honorable mention: (echo "acc = 2026"; sed 's/if.*/& else acc/' real_input.txt; echo "print(acc)") | python3

package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:os"
import "core:math/big"

import "common"

main :: proc() {
    INPUT_PATH :: "real_input.txt"
    input := #load(INPUT_PATH, string)

    program := common.parse_instructions(input, INPUT_PATH)
    defer delete(program)

    tmp, acc: big.Int
    big.set(&acc, 2026)
    for &inst in program {
        common.print_instruction(inst)
        switch inst.comparison_kind {
            case .Less:    if !(big.lt(&acc, &inst.comparison_operand) or_else panic("AAAAA")) do continue
            case .Greater: if !(big.gt(&acc, &inst.comparison_operand) or_else panic("AAAAA")) do continue
            case .None:
        }
        switch inst.kind {
            // acc = acc + X
            case .Add: {
                // tmp = acc + X
                big.add(&tmp, &acc, &inst.operand)

                // acc = tmp
                big.copy(&acc, &tmp)
            }

            // acc = X - acc
            case .Subtract: {
                // tmp = -acc
                big.neg(&tmp, &acc)

                // acc = X + tmp
                big.add(&acc, &inst.operand, &tmp)
            }
        }
        //fmt.println(" ", big.itoa(&acc))
    }

    fmt.println("Answer:", big.itoa(&acc))
}

