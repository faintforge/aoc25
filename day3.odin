package aoc25

import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "core:testing"

bank_find_highest_joltage :: proc(bank: string) -> int {
    left_idx := -1
    biggest := 0
    for i in 0..<len(bank)-1 {
        digit := int(bank[i] - '0')
        if digit > biggest {
            left_idx = i
            biggest = digit
        }
        if biggest == 9 {
            break
        }
    }

    right_idx := -1
    biggest = 0
    for i in left_idx+1..<len(bank) {
        digit := int(bank[i] - '0')
        if digit > biggest {
            right_idx = i
            biggest = digit
        }
        if biggest == 9 {
            break
        }
    }

    fmt.assertf(left_idx < right_idx, "Left index %v has to be smaller than right index %v", left_idx, right_idx)
    return int(bank[left_idx] - '0') * 10 + int(bank[right_idx] - '0')
}

main :: proc() {
    when ODIN_DEBUG {
        context.logger = log.create_console_logger()
    }

    input_raw, err := os.read_entire_file("input/day3.txt", context.allocator)
    if err != nil {
        panic("Couldn't open input file.")
    }
    // defer delete(input_raw)

    input := string(input_raw)
    sum := 0
    for bank in strings.split_lines_iterator(&input) {
        sum += bank_find_highest_joltage(bank)
    }
    fmt.println("Part 1:", sum)
}

@(test)
example :: proc(t: ^testing.T) {
    input := """
    987654321111111
    811111111111119
    234234234234278
    818181911112111
    """

    sum := 0
    for bank in strings.split_lines_iterator(&input) {
        sum += bank_find_highest_joltage(bank)
    }
    testing.expect_value(t, sum, 357)
}
