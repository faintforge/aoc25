package aoc25

import "core:fmt"
import "core:log"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

is_digit :: proc(c: byte) -> bool {
    return c >= '0' && c <= '9'
}

to_digit :: proc(c: byte) -> int {
    if is_digit(c) {
        return int(c - '0')
    }
    return -1
}

is_whitespace :: proc(c: byte) -> bool {
    return c == ' ' || c == '\n' || c == '\r' || c == '\v' || c == '\t'
}

Cell :: union {
    byte,
    int,
}

parse_table_hori :: proc(input: string) -> (t: []Cell, width: int) {
    table := make([dynamic]Cell)

    start := 0
    width = -1
    for i := 0; i < len(input)-1; i += 1 {
        curr := input[i]
        next := input[i+1]

        if is_whitespace(curr) && is_digit(next) {
            start = i+1
        } else if (is_digit(curr) && is_whitespace(next)) {
            num_str, _ := strings.substring(input, start, i+1)
            num, ok := strconv.parse_int(num_str)
            fmt.assertf(ok, "'%v' isn't a parsable number", num_str)
            append(&table, num)
        }

        if curr == '*' || curr == '+' {
            append(&table, curr)
        }

        if input[i] == '\n' {
            if width == -1 {
                width = len(table)
            } else {
                assert(len(table) % width == 0)
            }
        }
    }

    return table[:], width
}

parse_table_vert :: proc(input: string) -> (t: []Cell) {
    table := make([dynamic]Cell)
    input_width := strings.index_byte(input, '\n') + 1
    input_height := strings.count(input, "\n")
    log.debug(input_width * input_height, len(input))

    for col := input_width-2; col >= 0; col -= 1 {
        num := 0
        contains_number := false
        for row in 0..<input_height {
            c := input[col + row*input_width]

            if c == '*' || c == '+' {
                contains_number = false
                append(&table, num)
                append(&table, c)
            } else if is_digit(c) {
                contains_number = true
                num *= 10
                num += to_digit(c)
            }
        }
        if contains_number {
            append(&table, num)
        }
    }

    return table[:]
}

process_table :: proc(table: []Cell, width: int) -> int {
    height := len(table) / width
    sum := 0
    for col in 0..<width {
        op := table[col+(height-1)*width]
        col_sum := 0
        col_product := 1
        for row := height-2; row >= 0; row -= 1 {
            switch op.(byte) {
            case '*':
                col_product *= table[col+row*width].(int)
            case '+':
                col_sum += table[col+row*width].(int)
                col_product = 0
            }
        }
        sum += col_sum + col_product
    }
    return sum
}

process_table_vert :: proc(table: []Cell) -> int {
    sum := 0

    op: byte = '+'
    col_sum := 0
    col_product := 1
    #reverse for cell in table {
        switch val in cell {
        case byte:
            if op == '+' {
                sum += col_sum
            } else if op == '*' {
                sum += col_product
            } else {
                panic("Huh")
            }

            col_sum = 0
            col_product = 1
            op = cell.(byte)
        case int:
            if op == '+' {
                col_sum += val
            } else if op == '*' {
                col_product *= val
            } else {
                panic("Huh")
            }
        }
    }

    if op == '+' {
        sum += col_sum
    } else if op == '*' {
        sum += col_product
    } else {
        panic("Huh")
    }

    return sum
}

main :: proc() {
    when ODIN_DEBUG {
        context.logger = log.create_console_logger()
    }

    input_raw, err := os.read_entire_file("input/day6.txt", context.allocator)
    assert(err == nil)
    defer delete(input_raw)
    input := string(input_raw)

    {
        table, width := parse_table_hori(input)
        defer delete(table)

        result := process_table(table, width)
        fmt.printfln("Part 1: %v", result)
    }

    {
        table := parse_table_vert(input)
        defer delete(table)
        // fmt.println(table)

        result := process_table_vert(table)
        fmt.printfln("Part 2: %v", result)
    }
}

@(test)
day6_example_part1 :: proc(t: ^testing.T) {
    input := """
    123 328  51 64 
     45 64  387 23 
      6 98  215 314
    *   +   *   +  
    """

    table, width := parse_table_hori(input)
    defer delete(table)

    result := process_table(table, width)
    testing.expect_value(t, result, 4277556)
}

@(test)
day6_example_part2 :: proc(t: ^testing.T) {
    input := """
    123 328  51 64 
     45 64  387 23 
      6 98  215 314
    *   +   *   +  
    """

    table := parse_table_vert(input)
    defer delete(table)

    log.debug(table)

    result := process_table_vert(table)
    testing.expect_value(t, result, 3263827)
}
