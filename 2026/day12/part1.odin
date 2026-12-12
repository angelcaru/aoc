#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"
import "core:math"
import "core:container/queue"
import pq "core:container/priority_queue"

Cell :: enum u8 {
    Floor,
    Wall,
}

Room :: struct {
    recursive: [^]u8,
    mundane: [^]Cell,

    width: int,
    height: int,
}

room_make :: proc(width: int, height: int) -> Room {
    return {
        recursive = make([^]u8, width*height),
        mundane = make([^]Cell, width*height),

        width = width,
        height = height,
    }
}

room_inbounds :: proc(room: Room, pos: [2]int) -> bool {
    return pos.x >= 0 && pos.x < room.width && pos.y >= 0 && pos.y < room.height
}

room_at_rec :: proc(room: Room, pos: [2]int) -> ^u8 {
    assert(room_inbounds(room, pos))
    return &room.recursive[pos.y * room.width + pos.x]
}

room_at_mun :: proc(room: Room, pos: [2]int) -> ^Cell {
    assert(room_inbounds(room, pos))
    return &room.mundane[pos.y * room.width + pos.x]
}

Workshop :: struct {
    rooms: map[u8]Room,
    depth: int,
    top: u8,
}

workshop_at :: proc(workshop: Workshop, pos: [2]int) -> Cell {
    room := workshop.rooms[workshop.top]

    if workshop.depth == 0 do return room_at_mun(room, pos)^

    room_size   := [2]int{room.width, room.height}
    room_pos    := (pos / room_size) % room_size
    in_room_pos := pos % room_size
    next_top := room_at_rec(room, room_pos)^
    return workshop_at({rooms = workshop.rooms, depth = workshop.depth-1, top = next_top}, in_room_pos)
}

workshop_parse :: proc(input: string, depth: int) -> Workshop {
    input := input

    workshop := Workshop{depth = depth, top = 'T'}

    for room_input in strings.split_iterator(&input, "\n\n\n") {
        room_input := room_input

        header := strings.split_iterator(&room_input, "\n\n") or_else unreachable()

        assert(strings.starts_with(header, `Room "`) && strings.ends_with(header, `":`))
        room_name := header[len(`Room "`)]

        recursive := strings.split_iterator(&room_input, "\n\n") or_else unreachable()
        width  := strings.index(recursive, "\n")
        height := strings.count(recursive, "\n") + 1

        room := room_make(width, height)

        y := 0
        for line in strings.split_lines_iterator(&recursive) {
            for char, x in transmute([]byte)line {
                room_at_rec(room, {x, y})^ = char
            }
            y += 1
        }

        mundane := room_input

        y = 0
        for line in strings.split_lines_iterator(&mundane) {
            for char, x in line {
                switch char {
                    case '.': room_at_mun(room, {x, y})^ = .Floor
                    case '#': room_at_mun(room, {x, y})^ = .Wall
                    case: unreachable()
                }
            }
            y += 1
        }

        workshop.rooms[room_name] = room
    }
    return workshop
}

Dir :: enum {
    Up,
    Down,
    Left,
    Right,
}

dir_vecs: [Dir][2]int = {
    .Up    = { 0, -1},
    .Down  = { 0,  1},
    .Left  = {-1,  0},
    .Right = { 1,  0},
}

dir_opposites: [Dir]Dir = {
    .Up    = .Down,
    .Down  = .Up,
    .Left  = .Right,
    .Right = .Left,
}

bfs_mun :: proc(room: Room, start, goal: [2]int) -> int {
    q: queue.Queue(struct{pos: [2]int, path_len: int})
    defer queue.destroy(&q)

    visited: map[[2]int]struct{}
    defer delete(visited)

    queue.push(&q, {pos = start, path_len = 1})
    visited[start] = {}

    for queue.len(q) > 0 {
        curr := queue.pop_front(&q)
        if curr.pos == goal do return curr.path_len

        for dir in Dir {
            new_pos := curr.pos + dir_vecs[dir]
            if !room_inbounds(room, new_pos) do continue
            if new_pos in visited do continue
            switch room_at_mun(room, new_pos)^ {
                case .Floor:
                    queue.push(&q, {pos = new_pos, path_len = curr.path_len + 1})
                    visited[new_pos] = {}
                case .Wall: continue
            }
        }
    }

    return max(int)
}

find_cost_rec :: proc(room: Room, prev_costs: map[u8][Dir][Dir]int, enter_dir, exit_dir: Dir) -> int {
    Node :: struct {
        pos: [2]int,
        enter_dir: Dir,
    }

    Working_Path :: struct {
        using node: Node,
        path_len: int,
    }
    q: pq.Priority_Queue(Working_Path)
    pq.init(
        pq = &q,
        less = proc(a, b: Working_Path) -> bool {
            // Must sort in reverse order so we pull out shortest path first
            return b.path_len < a.path_len
        },
        swap = pq.default_swap_proc(Working_Path)
    )
    defer pq.destroy(&q)

    visited: map[Node]struct{}
    defer delete(visited)

    start := Node{room_edge(room, enter_dir), enter_dir}

    goal_pos := room_edge(room, exit_dir)

    pq.push(&q, {node = start, path_len = 1})
    visited[start] = {}

    for pq.len(q) > 0 {
        curr := pq.pop(&q)
        room_name := room_at_rec(room, curr.pos)^
        costs := prev_costs[room_name]
        if curr.pos == goal_pos {
            cost := costs[curr.enter_dir][exit_dir]
            if cost == max(int) do continue
            return curr.path_len + cost - 1 // no idea where the off-by-one comes from
        }

        for exit_dir in Dir {
            if exit_dir == curr.enter_dir do continue

            cost := prev_costs[room_name][curr.enter_dir][exit_dir]
            if cost == max(int) do continue

            new_pos := curr.pos + dir_vecs[exit_dir]
            if !room_inbounds(room, new_pos) do continue
            new_node := Node{pos = new_pos, enter_dir = dir_opposites[exit_dir]}
            if new_node in visited do continue
            visited[new_node] = {}
            pq.push(&q, {
                node = new_node,
                path_len = curr.path_len + cost,
            })
        }
    }

    return max(int)
}

room_edge :: proc(room: Room, dir: Dir) -> [2]int {
    switch dir {
        case .Up:    return {room.width/2, 0}
        case .Down:  return {room.width/2, room.height-1}
        case .Left:  return {0, room.height/2}
        case .Right: return {room.width-1, room.height/2}
    }
    unreachable()
}

main :: proc() {
    workshop := workshop_parse(#load("real_input.txt", string), depth=9)

    costs: [dynamic]map[u8][Dir][Dir]int
    {
        mun_costs: map[u8][Dir][Dir]int
        for room_name, room in workshop.rooms {
            new_costs: [Dir][Dir]int
            for enter_dir in Dir {
                enter_pos := room_edge(room, enter_dir)
                for exit_dir in Dir {
                    if enter_dir == exit_dir do continue
                    exit_pos := room_edge(room, exit_dir)
                    assert(room_at_mun(room, enter_pos)^ == .Floor)
                    new_costs[enter_dir][exit_dir] = bfs_mun(room, enter_pos, exit_pos)
                }
            }
            mun_costs[room_name] = new_costs
        }
        append(&costs, mun_costs)
    }

    for i in 0..<workshop.depth {
        rec_costs: map[u8][Dir][Dir]int
        for room_name, room in workshop.rooms {
            new_costs: [Dir][Dir]int
            for enter_dir in Dir {
                for exit_dir in Dir {
                    if enter_dir == exit_dir do continue
                    new_costs[enter_dir][exit_dir] = find_cost_rec(room, costs[i], enter_dir, exit_dir)
                }
            }
            rec_costs[room_name] = new_costs
        }
        append(&costs, rec_costs)
    }

    for room_name, costs in costs[len(costs) - 1] {
        fmt.printfln(`Room "%c":`, room_name)
        for enter_dir in Dir {
            for exit_dir in Dir {
                if enter_dir == exit_dir do continue
                cost := costs[enter_dir][exit_dir]
                if cost == max(int) do continue
                fmt.printfln("  {} => {}: {}", enter_dir, exit_dir, cost)
            }
        }
    }
    fmt.println()

    fmt.printfln("Top: %c, depth: {}", workshop.top, workshop.depth)
    //top_room := workshop.rooms[workshop.top]
    //for y in 0..<int(math.pow(f64(top_room.height), f64(workshop.depth+1))) {
    //    for x in 0..<int(math.pow(f64(top_room.width), f64(workshop.depth+1))) {
    //        cell := workshop_at(workshop, {x, y})
    //        //switch cell {
    //        //    case .Floor: fmt.print('.')
    //        //    case .Wall: fmt.print('#')
    //        //}
    //        switch cell {
    //            case .Floor: fmt.print("  ")
    //            case .Wall: fmt.print("\x1b[41m  \x1b[0m")
    //        }
    //    }
    //    fmt.println()
    //}

    fmt.println("Answer:", costs[len(costs)-1][workshop.top][.Left][.Right] - 1)
}

