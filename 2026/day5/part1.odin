#!/usr/bin/env -S odin run -file
package d5p1

import "core:fmt"
import "common"

main :: proc() {
    input := string(#load("real_input.txt"))

    buttons := common.parse_buttons(input)

    nums: map[uint]struct{}
    for b1 in buttons {
        for b2 in buttons {
            for b3 in buttons {
                num: uint = 0
                common.eval(&num, b1)
                common.eval(&num, b2)
                common.eval(&num, b3)
                nums[num] = {}
            }
        }
    }

    answer: uint = 0
    for num in nums {
        answer += num
    }
    fmt.println("Answer:", answer)
}

