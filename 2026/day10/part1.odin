#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"
import "core:container/queue"

Cell :: enum {
    Path,
    Wall,
    Shelter,
}

Region :: struct {
    data: [^]Cell,
    width: int,
    height: int,
    robots: [dynamic][2]int,
}

region_make :: proc(width, height: int) -> Region {
    return {
        data = make([^]Cell, width * height),
        width = width,
        height = height,
    }
}

region_at :: proc(region: Region, pos: [2]int) -> ^Cell {
    assert(pos.x >= 0 && pos.x < region.width && pos.y >= 0 && pos.y < region.height)
    return &region.data[pos.y * region.width + pos.x]
}

region_parse :: proc(input: string) -> Region {
    width := strings.index(input, "\n")
    height := strings.count(input, "\n") + 1

    region := region_make(width, height)
    for y in 0..<region.height {
        for x in 0..<region.width {
            pos := [2]int{x, y}
            char := input[y * (width + 1) + x]
            cell := region_at(region, pos)
            switch char {
                case '.': cell^ = .Path
                case '#': cell^ = .Wall
                case 'S': cell^ = .Shelter
                case '@':
                    append(&region.robots, pos)
                    cell^ = .Path
            }
        }
    }
    return region
}

dirs: [][2]int : {
    {1, 0},
    {-1, 0},
    {0, 1},
    {0, -1},
}

find_path :: proc(region: Region, robot: [2]int) -> int {
    q: queue.Queue(struct{pos: [2]int, path_len: int})
    defer queue.destroy(&q)

    visited: map[[2]int]struct{}
    defer delete(visited)

    queue.push(&q, {pos = robot, path_len = 0})
    visited[robot] = {}

    for queue.len(q) > 0 {
        curr := queue.pop_front(&q)

        for dir in dirs {
            new_pos := curr.pos + dir
            if new_pos in visited do continue
            switch region_at(region, new_pos)^ {
                case .Path:
                    queue.push(&q, {pos = new_pos, path_len = curr.path_len + 1})
                    visited[new_pos] = {}
                case .Wall: continue
                case .Shelter: return curr.path_len + 1
            }
        }
    }
    // Workaround for https://github.com/odin-lang/Odin/issues/8819
    if true do unreachable()
    return 0
}

main :: proc() {
    input := #load("real_input.txt", string)

    answer := 1
    for region in strings.split_iterator(&input, "\n\n") {
        region := region_parse(region)

        region_total := 0
        for robot in region.robots {
            region_total += find_path(region, robot)
        }
        answer *= region_total
    }
    fmt.println("Answer:", answer)
}

