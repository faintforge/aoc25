package aoc25

import "base:runtime"
import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "core:testing"

bank_find_highest_joltage :: proc(bank: string, n: int) -> int {
    runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()

    indices := make([]int, n, context.temp_allocator)

    last_digit_idx := -1
    for battery_idx in 0..<n {
        digit_idx := -1
        max := 0
        for curr_digit_idx in last_digit_idx+1..=len(bank)-n+battery_idx {
            digit := int(bank[curr_digit_idx] - '0')
            if digit > max {
                digit_idx = curr_digit_idx
                max = digit
                if max == 9 {
                    break
                }
            }
        }
        last_digit_idx = digit_idx
        indices[battery_idx] = digit_idx
    }

    for i in 1..<len(indices) {
        fmt.assertf(indices[i-1] < indices[i],
            "Digit index %v (%v) has to be smaller than digit index %v (%v)",
            i-1,
            indices[i-1],
            i, indices[i])
    }

    // NOTE: The result could be built directly in the loop above but this made
    // debugging easier.
    result := 0
    for idx in indices {
        result *= 10
        result += int(bank[idx] - '0')
    }

    log.debug(bank, result, indices)

    return result
}

main :: proc() {
    when ODIN_DEBUG {
        context.logger = log.create_console_logger()
    }

    input_raw, err := os.read_entire_file("input/day3.txt", context.allocator)
    if err != nil {
        panic("Couldn't open input file.")
    }
    defer delete(input_raw)

    {
        input := string(input_raw)
        sum := 0
        for bank in strings.split_lines_iterator(&input) {
            sum += bank_find_highest_joltage(bank, 2)
        }
        fmt.println("Part 1:", sum)
    }

    {
        input := string(input_raw)
        sum := 0
        for bank in strings.split_lines_iterator(&input) {
            sum += bank_find_highest_joltage(bank, 12)
        }
        fmt.println("Part 2:", sum)
    }
}

@(test)
example_part1 :: proc(t: ^testing.T) {
    input := """
    987654321111111
    811111111111119
    234234234234278
    818181911112111
    """

    sum := 0
    for bank in strings.split_lines_iterator(&input) {
        sum += bank_find_highest_joltage(bank, 2)
    }
    testing.expect_value(t, sum, 357)
}

@(test)
example_part2 :: proc(t: ^testing.T) {
    input := """
    987654321111111
    811111111111119
    234234234234278
    818181911112111
    """

    sum := 0
    for bank in strings.split_lines_iterator(&input) {
        sum += bank_find_highest_joltage(bank, 12)
    }
    testing.expect_value(t, sum, 3121910778619)
}
