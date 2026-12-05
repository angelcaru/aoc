package day5

import "core:fmt"
import "core:strings"
import "core:strconv"

Append :: struct{
    num: uint,
    len: uint
}

Mult :: struct {
    mult: uint
}
Div :: struct {
    div: uint
}
Replace :: struct{
    from: uint,
    to: uint
}

Octal :: struct{}
Backspace :: struct{}

Button :: union{
    Append,
    Mult,
    Div,
    Replace,
    Octal,
    Backspace,
}

eval :: proc(num: ^uint, button: Button) {
    buf: [20]u8
    switch b in button {
        case Append:
            for _ in 0..<b.len do num^ *= 10
            num^ += b.num
        case Mult:
            num^ *= b.mult
        case Div:
            num^ /= b.div
        case Replace:
            num_as_str := strconv.write_uint(buf[:], u64(num^), base=10)
            num_len := len(num_as_str)

            assert(0 <= b.from && b.from <= 9)
            assert(0 <= b.to && b.to <= 9)
            for i in 0..<num_len {
                if buf[i] == u8('0' + b.from) {
                    buf[i] = u8('0' + b.to)
                }
            }
            new_num, ok := strconv.parse_uint(num_as_str)
            assert(ok)
            num^ = new_num
        case Octal:
            num_as_str := strconv.write_uint(buf[:], u64(num^), base=8)
            new_num, ok := strconv.parse_uint(num_as_str)
            assert(ok)
            num^ = new_num
        case Backspace:
            num^ /= 10
    }
}

parse_buttons :: proc(input: string) -> (buttons: [dynamic]Button) {
    input := input
    for button_str in strings.split_multi_iterate(&input, {" ", "\n"}) {
        assert(button_str[0] == '[' && button_str[len(button_str)-1] == ']') // sanity check
        button_str := button_str[1:len(button_str)-1]

        button: Button
        switch {
            case button_str[0] == '*':
                button = Mult{strconv.parse_uint(button_str[1:]) or_else panic("eric whyyy")}
            case button_str[0] == '/':
                button = Div{strconv.parse_uint(button_str[1:]) or_else panic("eric whyyy")}
            case strings.contains(button_str, "->"):
                replace_str := button_str
                from, ok := strings.split_iterator(&replace_str, "->")
                assert(ok)
                button = Replace{
                    from = strconv.parse_uint(from) or_else panic("eric whyyy"),
                    to = strconv.parse_uint(replace_str) or_else panic("eric whyyy")
                }
            case button_str == "oct":
                button = Octal{}
            case button_str == "bksp":
                button = Backspace{}
            case:
                num, ok := strconv.parse_uint(button_str)
                if !ok {
                    fmt.eprintfln("INVALID BUTTON [{}] eric whyyyyy", button_str)
                    panic("invalid button")
                }
                button = Append{num, len(button_str)}
        }
        append(&buttons, button)
    }
    return
}

