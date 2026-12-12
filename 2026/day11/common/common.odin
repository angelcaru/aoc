package day11

import "core:odin/tokenizer"
import "core:math/big"
import "core:fmt"
import "core:os"

Instruction_Kind :: enum {
    Add,      // acc = acc + X
    Subtract, // acc = X - acc
}

Comparison_Kind :: enum {
    None,
    Less,
    Greater,
}

Instruction :: struct {
    kind: Instruction_Kind,
    operand: big.Int,
    comparison_kind: Comparison_Kind,
    comparison_operand: big.Int,
}

print_instruction :: proc(inst: Instruction) {
    inst := inst
    operand := big.itoa(&inst.operand) or_else panic("AAAAA")
    switch inst.kind {
        case .Add: fmt.printf("acc = acc + {}", operand)
        case .Subtract: fmt.printf("acc = {} - acc", operand)
    }
    comp_operand := big.itoa(&inst.comparison_operand) or_else panic("AAAAA")
    switch inst.comparison_kind {
        case .None: fmt.println()
        case .Less: fmt.printfln(" if acc < {}", comp_operand)
        case .Greater: fmt.printfln(" if acc > {}", comp_operand)
    }
}

parse_instructions :: proc(input: string, input_path: string) -> (program: [dynamic]Instruction) {
    t: tokenizer.Tokenizer
    tokenizer.init(&t, input, input_path)
    
    tmp: big.Int
    defer big.destroy(&tmp)
    for tok := tokenizer.scan(&t); tok.kind != .EOF; {
        inst: Instruction

        assert(tok.kind == .Ident && tok.text == "acc")
        tok = tokenizer.scan(&t)
        assert(tok.kind == .Eq)
        tok = tokenizer.scan(&t)

        negative := false
        #partial switch tok.kind {
            case .Ident: {
                assert(tok.text == "acc")
                inst.kind = .Add

                tok = tokenizer.scan(&t)
                assert(tok.kind == .Add)

                tok = tokenizer.scan(&t)
                negative = false
                if tok.kind == .Sub {
                    negative = true
                    tok = tokenizer.scan(&t)
                }
                assert(tok.kind == .Integer)
                big.atoi(&tmp, tok.text)
                if negative {
                    big.neg(&inst.operand, &tmp)
                } else {
                    big.copy(&inst.operand, &tmp)
                }

                tok = tokenizer.scan(&t)
            }
            case .Sub:
                negative = true
                tok = tokenizer.scan(&t)
                assert(tok.kind == .Integer)
                fallthrough
            case .Integer: {
                inst.kind = .Subtract
                big.atoi(&tmp, tok.text)
                if negative {
                    big.neg(&inst.operand, &tmp)
                } else {
                    big.copy(&inst.operand, &tmp)
                }

                tok = tokenizer.scan(&t)
                assert(tok.kind == .Sub)

                tok = tokenizer.scan(&t)
                assert(tok.kind == .Ident && tok.text == "acc")

                tok = tokenizer.scan(&t)
            }
            case: {
                tokenizer.error(&t, tok.pos.offset, "invalid assignment {}", tok.kind)
                os.exit(1)
            }
        }

        if tok.kind == .If {
            tok = tokenizer.scan(&t)
            assert(tok.kind == .Ident && tok.text == "acc")

            tok = tokenizer.scan(&t)
            #partial switch tok.kind {
                case .Lt: inst.comparison_kind = .Less
                case .Gt: inst.comparison_kind = .Greater
                case: {
                    tokenizer.error(&t, tok.pos.offset, "invalid comparison {}", tok.kind)
                    os.exit(1)
                }
            }

            tok = tokenizer.scan(&t)
            negative := false
            if tok.kind == .Sub {
                negative = true
                tok = tokenizer.scan(&t)
            }
            assert(tok.kind == .Integer)
            big.atoi(&tmp, tok.text)
            if negative {
                big.neg(&inst.comparison_operand, &tmp)
            } else {
                big.copy(&inst.comparison_operand, &tmp)
            }

            tok = tokenizer.scan(&t)
        }

        append(&program, inst)
    }
    return
}

