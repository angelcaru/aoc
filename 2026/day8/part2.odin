#!/usr/bin/env -S odin run -file
package it_literally_doesnt_matter_what_i_put_here_if_its_a_single_file_lol

import "core:fmt"
import "core:strings"

breakpoint :: asm() { int3 }

EXAMPLE :: false

when EXAMPLE {
    seed := "abcde"
    pw_start :: 60
    pw_len :: 8
} else {
    seed := "cdnbhrvq"
    pw_start :: 1290
    pw_len :: 16
}

bring_down_index :: proc "preserve/none" (/* 1-indexed */idx: int) -> int {
    if idx <= len(seed) do return idx
    i := idx - len(seed)

    // 1|3 2|5 4 3|7 6 5 4
    // length of seq after step n: T(n)
    
    // need to find step n which creates i, aka lowest n s.t. i <= T(n)

    tn := 1
    n := 1
    for tn < i {
        n += 1
        tn += n
    }

    // we now know that letter at index i is created at step n
    // step n creates indices n..n+n at spots tn..tn-n+1
    //   f(tn-n + k) = n+n - k
    //  e.g. f(3 + 1) = 3+3 - 1 = 5

    // i = tn-n + k => k = i - (tn-n)

    k := i - (tn-n)
    new_idx := n+n - k

    return #must_tail bring_down_index(new_idx)
}

main :: proc() {
    true_start := pw_start+100000000000000
    for i in true_start..<true_start+pw_len {
        true_i := bring_down_index(i) - 1
        fmt.printf("%c", seed[true_i])
    }
    fmt.println()
}

test :: proc(idx: int, expected: int) {
    fmt.printf("testing {} => {}... ", idx, expected)
    actual := bring_down_index(idx)
    if actual == expected {
        fmt.println("ok")
    } else {
        fmt.printfln("got {} instead", actual)
    }
}

main1 :: proc() {
    test(6, 1)
    test(7, 3)
    test(8, 2)
    test(9, 5)
    test(10, 4)
    test(11, 3)
    test(12, 3)
}

