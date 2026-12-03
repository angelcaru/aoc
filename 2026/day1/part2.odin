#!/usr/bin/env -S odin run -file
package hello

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"
import "core:slice"

main :: proc() {
	data, err := os.read_entire_file("real_input.txt", context.allocator)
	if err != nil {
        fmt.eprintfln("ERROR: could not read file: {}", err)
		return
	}
	defer delete(data, context.allocator)

    MAX_ID :: 1000
    freqs := [MAX_ID]u16{}

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
        id, ok := strconv.parse_int(line)
        assert(ok)

        freqs[id] += 1
	}

    Top :: struct {
        id: u16,
        freq: u16
    }
    // [0] should be the 3rd least frequent
    top3 := [3]Top{
        Top{ id = 0, freq = 65535 },
        Top{ id = 0, freq = 65535 },
        Top{ id = 0, freq = 65535 },
    }
    for id in 0..<MAX_ID {
        if freqs[id] != 0 && freqs[id] < top3[0].freq {
            top3[0] = top3[1]
            top3[1] = top3[2]
            top3[2] = Top{ id = auto_cast id, freq = freqs[id] }

            // Sort top3 array
            slice.sort_by(top3[:], proc(lhs, rhs: Top) -> bool {
                return lhs.freq > rhs.freq
            })
        }
    }

    fmt.println(top3)
    fmt.println("Answer:", uint(top3[0].id) * uint(top3[1].id) * uint(top3[2].id))
}

