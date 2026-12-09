#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

VISUALIZE :: false
TRACING :: false && !VISUALIZE

import "core:fmt"
import "core:slice"
import "core:math"
import "core:time"

import "common"

fill_damaged_area :: proc(board: common.Board, area: ^[dynamic][2]int, pos: [2]int) {
    tile, ok := common.board_get(board, pos)
    if !ok || tile != .Damaged do return
    if slice.contains(area[:], pos) do return
    append(area, pos)
    for dir in common.Dir {
        fill_damaged_area(board, area, pos + common.dir_vecs[dir])
    }
}

is_valid :: proc(board: common.Board, expected_loop_len: int, area: [][2]int) -> bool {
    for pos in area {
        curr_pos := pos
        come_from := common.tile_dirs[common.board_at(board, curr_pos)^][0]
        loop_len := 0
        for {
            loop_len += 1
            // Follow the path
            dirs := common.tile_dirs[common.board_at(board, curr_pos)^] 
            if len(dirs) != 2 do return true
            chosen_dir := dirs[0]
            if chosen_dir == come_from do chosen_dir = dirs[1]
            curr_pos += common.dir_vecs[chosen_dir]
            come_from = common.dir_opposites[chosen_dir]

            // Path has entered another area, we can no longer know anything about it
            if common.board_at(board, curr_pos)^ == .Damaged do break

            // A closed loop is only valid if it spans the entire board
            if curr_pos == pos {
                return loop_len == expected_loop_len
            }
        }
    }
    return true
}

SLEEP_TIME :: 50 * time.Millisecond

bruteforce_area :: proc(board: common.Board, expected_loop_len: int, areas: [][][2]int, i := 0, j := 0) -> bool {
    if i >= len(areas) do return true
    area := areas[i]
    if j >= len(area) {
        found := bruteforce_area(board, expected_loop_len, areas, i + 1)
        when TRACING do if i + 1 < len(areas) {
            if found {
                fmt.printfln("Finished area of size {}", len(areas[i + 1]))
            } else {
                fmt.printfln("Backtracking out of area of size {}", len(areas[i + 1]))
            }
        }
        return found
    }
    pos := area[j]

    tile := common.board_at(board, pos)
    
    for t in common.get_candidates(board, pos) {
        when VISUALIZE {
            fmt.printf("\x1b[{};{}f{}\x1b[1D", pos.y + 1, pos.x + 1, common.unicode_print_table[t])
            time.sleep(SLEEP_TIME)
        }
        tile^ = t
        if is_valid(board, expected_loop_len, area) && bruteforce_area(board, expected_loop_len, areas, i, j+1) {
            if common.makes_sense(board, pos) && is_valid(board, expected_loop_len, area) do return true
            when VISUALIZE do time.sleep(SLEEP_TIME * 3)
        }
        when VISUALIZE {
            fmt.printf("\x1b[{};{}f{}\x1b[1D", pos.y + 1, pos.x + 1, common.unicode_print_table[.Damaged])
            time.sleep(SLEEP_TIME)
        }
        tile^ = .Damaged
    }
    
    return false
}

main :: proc() {
    board := common.board_from_input(#load("real_input.txt", string))
    //board := common.board_from_input(#load("test_input.txt", string), common.unicode_print_table)

    for common.solve_board(board) > 0 {}

    fmt.println("INPUT")
    common.board_print(board, common.unicode_print_table)
    fmt.println()

    expected_loop_len := 0
    damaged_areas: [dynamic][][2]int

    for y in 0..<board.size {
        next_pos: for x in 0..<board.size {
            pos := [2]int{x, y}
            tile := common.board_at(board, pos)^
            if tile != .Obstruction do expected_loop_len += 1
            if tile != .Damaged do continue next_pos

            for area in damaged_areas {
                if slice.contains(area, pos) do continue next_pos
            }

            new_area: [dynamic][2]int
            fill_damaged_area(board, &new_area, pos)
            append(&damaged_areas, new_area[:])
        }
    }

    // Do them from smallest to largest
    slice.sort_by_key(damaged_areas[:], proc(area: [][2]int) -> int { return -len(area) })

    when VISUALIZE {
        fmt.print("\x1b[2J\x1b[H")
        common.board_print(board, common.unicode_print_table)
    }

    ok := bruteforce_area(board, expected_loop_len, damaged_areas[:])

    fmt.println("OUTPUT")
    common.board_print(board, common.unicode_print_table)
    fmt.println("Answer:", common.board_print_time(board))
    fmt.println()
    if ok {
        fmt.println("OK")
    } else {
        panic("Failed")
    }
}

