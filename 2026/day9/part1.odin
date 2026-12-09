#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "common"

main :: proc() {
    board := common.board_from_input(#load("real_input.txt", string))

    fmt.println("INPUT")
    common.board_print(board, common.unicode_print_table)

    iterations := 0
    for common.solve_board(board) > 0 do iterations += 1

    fmt.println()
    fmt.printfln("OUTPUT (after {} iterations)", iterations)
    common.board_print(board, common.orig_print_table)
    fmt.println("Answer:", common.board_print_time(board))
}

