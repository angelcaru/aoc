#!/usr/bin/env -S odin run -file
package d5p2

import "core:fmt"
import "common"

find_reachable_nums :: proc(buttons: []common.Button, nums: ^map[uint]struct{}, curr_num: uint) {
    for b in buttons {
        new_num := curr_num
        common.eval(&new_num, b)
        if new_num in nums || new_num >= 10000 do continue
        nums[new_num] = {}
        find_reachable_nums(buttons, nums, new_num)
    }
}

main :: proc() {
    input := string(#load("real_input.txt"))

    buttons := common.parse_buttons(input)
    defer delete(buttons)

    nums: map[uint]struct{}
    defer delete(nums)
    find_reachable_nums(buttons[:], &nums, 0)

    answer: uint = 0
    for num in nums {
        answer += num
    }
    fmt.println("Answer:", answer)
}

