package day9

import "core:fmt"
import "core:slice"
import "core:strings"

Tile :: enum {
    Damaged = 0,
    Obstruction,
    Vertical,
    Horizontal,
    DownRight,
    DownLeft,
    UpRight,
    UpLeft,
}

base_print_times: [Tile]int = {
    .Damaged = 0,
    .Obstruction = 0,
    .Vertical = 2,
    .Horizontal = 3,
    .DownRight = 5,
    .DownLeft = 7,
    .UpRight = 11,
    .UpLeft = 13,
}

pos_factor :: proc(pos: [2]int) -> int {
    return 1 + pos.y + 1000*pos.x
}

Board :: struct {
    data: [^]Tile,
    size: int,
}

board_at_ints :: proc(board: Board, x, y: int) -> ^Tile {
    assert(x >= 0 && x < board.size && y >= 0 && y < board.size)
    return &board.data[y * board.size + x]
}

board_at_vec :: proc(board: Board, pos: [2]int) -> ^Tile {
    return board_at_ints(board, pos.x, pos.y)
}

board_at :: proc{board_at_ints, board_at_vec}

board_get :: proc(board: Board, pos: [2]int) -> (t: Tile, ok: bool) {
    x, y := pos.x, pos.y
    if x >= 0 && x < board.size && y >= 0 && y < board.size {
        return board.data[y * board.size + x], true
    } else {
        return {}, false
    }
}

orig_print_table: [Tile]rune = {
    .Damaged = '.',
    .Obstruction = '#',
    .Vertical = '|',
    .Horizontal = '-',
    .DownRight = 'F',
    .DownLeft = '7',
    .UpRight = 'L',
    .UpLeft = 'J',
}

unicode_print_table: [Tile]rune = {
    .Damaged = '.',
    .Obstruction = '#',
    .Vertical = '│',
    .Horizontal = '─',
    .DownRight = '┌',
    .DownLeft = '┐',
    .UpRight = '└',
    .UpLeft = '┘',
}

board_from_input :: proc(input: string, print_table := orig_print_table) -> Board {
    input := input

    // Can't use `strings.index` because it breaks on unicode
    size := 0
    for char in input {
        if char == '\n' do break
        size += 1
    }
    assert(size > 0)

    board := Board{
        data = make([^]Tile, size*size),
        size = size
    }
    y := 0
    for line in strings.split_lines_iterator(&input) {
        // Can't use `for char, x in line` because it breaks on unicode (x becomes byte index)
        x := 0
        for char in line {
            tile := board_at(board, x, y)
            for t in Tile {
                if char == print_table[t] {
                    tile^ = t
                    break
                }
            }
            x += 1
        }
        y += 1
    }

    return board
}

board_print :: proc(board: Board, table := orig_print_table) {
    for y in 0..<board.size {
        for x in 0..<board.size {
            fmt.print(table[board_at(board, x, y)^])
        }
        fmt.println()
    }
}

board_print_time :: proc(board: Board) -> (print_time: int) {
    for y in 0..<board.size {
        for x in 0..<board.size {
            print_time += base_print_times[board_at(board, x, y)^] * pos_factor({x, y})
        }
    }
    return
}

Dir :: enum {
    Up,
    Down,
    Left,
    Right
}

dir_vecs: [Dir][2]int = {
    .Up = {0, -1},
    .Down = {0, 1},
    .Left = {-1, 0},
    .Right = {1, 0},
}

dir_opposites: [Dir]Dir = {
    .Up = .Down,
    .Down = .Up,
    .Left = .Right,
    .Right = .Left,
}

tile_dirs: [Tile][]Dir = {
    .Damaged = {.Up, .Down, .Left, .Right},
    .Obstruction = {},
    .Vertical = {.Up, .Down},
    .Horizontal = {.Left, .Right},
    .DownRight = {.Down, .Right},
    .DownLeft = {.Down, .Left},
    .UpRight = {.Up, .Right},
    .UpLeft = {.Up, .Left},
}

makes_sense :: proc(board: Board, pos: [2]int) -> bool {
    t := board_get(board, pos) or_else .Obstruction
    if t == .Damaged do return true
    for dir in tile_dirs[t] {
        nbor := board_get(board, pos + dir_vecs[dir]) or_else .Obstruction
        if !slice.contains(tile_dirs[nbor], dir_opposites[dir]) {
            return false
        }
    }
    return true
}

get_candidates :: proc(board: Board, pos: [2]int) -> (candidates: [dynamic; len(Tile)]Tile) {
    tile := board_at(board, pos)
    for t in Tile {
        if t == .Obstruction || t == .Damaged {
            continue
        }
        tile^ = t
        fits := makes_sense(board, pos)
        for dir in Dir {
            if !fits do break
            fits &&= makes_sense(board, pos + dir_vecs[dir])
        }
        tile^ = .Damaged

        if fits do append(&candidates, t)
    }
    return
}

solve_board :: proc(board: Board) -> (solved_tiles: uint) {
    for y in 0..<board.size {
        for x in 0..<board.size {
            pos := [2]int{x, y}
            tile := board_at(board, pos)
            if tile^ != .Damaged do continue

            candidates := get_candidates(board, pos)
            if len(candidates) == 1 {
                tile^ = candidates[0]
                solved_tiles += 1
            }
        }
    }
    return
}

