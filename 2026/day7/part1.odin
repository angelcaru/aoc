#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"

AbsLoc :: [2]int

RelLoc :: struct {
    offset: [2]int,
    from: string,
}

BetweenLoc :: struct {
    a: string,
    b: string,
}

Location :: union {
    AbsLoc,
    RelLoc,
    BetweenLoc,
}

Locs :: map[string]Location

resolve :: proc(locs: Locs, key: string) -> (abs_loc: AbsLoc, ok: bool) {
    fmt.println(key, "=", locs[key])
    switch loc in locs[key] {
        case AbsLoc: return loc, true
        case RelLoc:
            from := resolve(locs, loc.from) or_return
            return from + loc.offset, true
        case BetweenLoc:
            a := resolve(locs, loc.a) or_return
            b := resolve(locs, loc.b) or_return
            return (a + b) / 2, true
        case nil: return {}, false
        case: unreachable()
    }
    return {}, false
}

main :: proc() {
    input := string(#load("real_input.txt"))

    locs: Locs
    defer delete(locs)
    for line in strings.split_lines_iterator(&input) {
        line := line
        key := strings.split_by_byte_iterator(&line, ' ') or_else panic("eric whyyy")

        loc: Location
        switch {
            case strings.starts_with(line, "is at "):
                line = line[len("is at "):]
                x_s := strings.split_by_byte_iterator(&line, ',') or_else panic("eric whyyy")
                y_s := line
                x := strconv.parse_int(x_s) or_else panic("eric whyyy")
                y := strconv.parse_int(y_s) or_else panic("eric whyyy")
                locs[key] = AbsLoc{x, y}
            case strings.starts_with(line, "is between "):
                line = line[len("is between "):]
                a := strings.split_iterator(&line, " and ") or_else panic("eric whyyy")
                b := line
                locs[key] = BetweenLoc{a, b}
            case strings.starts_with(line, "is "):
                line = line[len("is "):]
                offset := strings.split_iterator(&line, " from ") or_else panic("eric whyyy")
                from := line
                ox_s := strings.split_by_byte_iterator(&offset, ',') or_else panic("eric whyyy")
                oy_s := offset
                ox := strconv.parse_int(ox_s) or_else panic("eric whyyy")
                oy := strconv.parse_int(oy_s) or_else panic("eric whyyy")
                if from == "X" {
                    locs["X"] = RelLoc{offset = {-ox, -oy}, from = key}
                } else {
                    locs[key] = RelLoc{offset = {ox, oy}, from = from}
                }
            case:
                fmt.eprintln("NOT IMPLEMENTED:", line)
                panic("not implemented")
        }
    }

    key := "SHOVEL"
    if len(os.args) > 1 {
        key = os.args[1]
    }
    thing, ok := resolve(locs, key)
    if !ok {
        fmt.eprintln("Could not resolve", key)
        os.exit(1)
    }
    fmt.printfln("{},{}", thing.x, thing.y)
}

