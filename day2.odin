package aoc25

import "core:fmt"
import "core:log"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"
import "base:runtime"

sum_dups_in_range :: proc(range: string) -> int {
    delim := strings.index_byte(range, '-')
    low_str := range[:delim]
    high_str := range[delim+1:]

    low_int, _ := strconv.parse_int(low_str)
    high_int, _ := strconv.parse_int(high_str)

    fmt.assertf(high_int >= 10, "Upper-bound must have at least two digits: %v >= 10", low_int)
    assert(low_int <= high_int)

    /*
       IMPORTANT
       95-115 only contains *one* invalid ID: 99. 111 isn't invalid since
       it's 11 and 1, not three ones. A number repeats only TWICE.
       only twice => even digit count

       THOUGHTS
       95-115 - start at lower-bound (95). Even digit count => we can have
       duplicates. Take first digit, that's the smallest digit a duplicate
       could start with. Same applies for larger numbers.

       When the lower-bound has odd digits (998-1012) divide and take the
       ceiling. Now we have to construct the smallest number of that digit
       count.
     */

    log.debug("Checking", range)

    // Find starting number
    num: int
    if len(low_str) & 1 == 0 {
        num, _ = strconv.parse_int(low_str[:len(low_str) / 2])
    } else {
        num = 1
        digit_count := len(low_str) / 2
        for _ in 0..<digit_count-1 {
            num *= 10
        }
    }
    // log.debug(num)

    // Sum invalid IDs
    accum := 0
    for {
        dupped := num
        for i := num; i > 0; i /= 10 {
            dupped *= 10
        }
        dupped += num
        num += 1
        // log.debug(dupped, "tried")

        if dupped < low_int {
            continue
        }
        if dupped > high_int {
            break
        }

        log.debug(dupped, "found")
        accum += dupped
    }

    return accum
}

dup_sum_from_string :: proc(input: string, callback: proc(string) -> int) -> int {
    runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()

    input := strings.trim_space(input)
    ranges, _ := strings.split(input, ",", context.temp_allocator)

    sum := 0
    for range in ranges {
        sum += callback(range)
    }

    return sum
}

sum_arbitrary_dups_in_range :: proc(range: string) -> int {
    delim := strings.index_byte(range, '-')
    low_str := range[:delim]
    high_str := range[delim+1:]

    low_int, _ := strconv.parse_int(low_str)
    high_int, _ := strconv.parse_int(high_str)

    fmt.assertf(high_int >= 10, "Upper-bound must have at least two digits: %v >= 10", low_int)
    assert(low_int <= high_int)

    /*
       THOUGHTS
     */

    log.debug("Checking", range)

    // Find starting number
    // num := low_int % 10
    num := 1
    digit_count := 1
    digit_counter_bound := 9

    found := make(map[int]struct{}, context.temp_allocator)

    accum := 0
    for {
        dupped := num
        for {
            for _ in 0..<digit_count {
                dupped *= 10
            }
            dupped += num

            if dupped < low_int || dupped in found {
                continue
            }

            if dupped > high_int {
                break
            }

            log.debug(dupped, "found")
            found[dupped] = {}

            accum += dupped
        }
        num += 1

        // This feels really stupid but I can't think of another way.
        if num > digit_counter_bound {
            digit_counter_bound *= 10
            digit_counter_bound += 9
            digit_count += 1

            if digit_count > len(high_str) / 2 + 1 {
                break
            }
        }
    }

    return accum
}

main :: proc() {
    when ODIN_DEBUG {
        context.logger = log.create_console_logger()
    }

    input_raw, err := os.read_entire_file("input/day2.txt", context.allocator)
    if err != nil {
        fmt.panicf("Couldn't open file: %v", err)
    }
    defer delete(input_raw)

    input := string(input_raw)
    fmt.println("Part 1:", dup_sum_from_string(input, sum_dups_in_range))
    fmt.println("Part 2:", dup_sum_from_string(input, sum_arbitrary_dups_in_range))
}

@(test)
example :: proc(t: ^testing.T) {
    input := """
    11-22
    95-115
    998-1012
    1188511880-1188511890
    222220-222224
    1698522-1698528
    446443-446449
    38593856-38593862
    565653-565659
    824824821-824824827
    2121212118-2121212124
    """

    answer := 0
    for i in strings.split_lines_iterator(&input) {
        answer += sum_dups_in_range(i)
    }
    testing.expect_value(t, answer, 1227775554)
}

@(test)
example_string :: proc(t: ^testing.T) {
    input := "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124"
    sum := dup_sum_from_string(input, sum_dups_in_range)
    testing.expect_value(t, sum, 1227775554)
}

@(test)
edge_cases :: proc(t: ^testing.T) {
    input := """
    1-11
    1-10
    9-21
    """

    answer := 0
    for i in strings.split_lines_iterator(&input) {
        answer += sum_dups_in_range(i)
    }
    testing.expect_value(t, answer, 22)
}


@(test)
example_part2 :: proc(t: ^testing.T) {
    input := """
    11-22
    95-115
    998-1012
    1188511880-1188511890
    222220-222224
    1698522-1698528
    446443-446449
    38593856-38593862
    565653-565659
    824824821-824824827
    2121212118-2121212124
    """

    sum := 0
    for range in strings.split_lines_iterator(&input) {
        sum += sum_arbitrary_dups_in_range(range)
    }
    testing.expect_value(t, sum, 4174379265)
}
