package aoc25

import "base:runtime"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

/*
   IDEA
   Construct a list of ranges by iterating over the given ranges, see if they
   overlap with an already existing range and merge them if that's the case.
   After all the ranges have been created, just check the ingredients against
   them.
 */

Range :: struct #all_or_none {
    min, max: int
}

INVALID_RANGE :: Range {-1, -1}

range_includes :: proc(range: Range, num: int) -> bool {
    return num >= range.min && num <= range.max
}

range_overlap :: proc(lhs: Range, rhs: Range) -> bool {
    return lhs.min <= rhs.max && lhs.max >= rhs.min
}

range_merge :: proc(lhs: Range, rhs: Range) -> (merged: Range, ok: bool) {
    if !range_overlap(lhs, rhs) {
        return lhs, false
    }

    return {
        min(lhs.min, rhs.min),
        max(lhs.max, rhs.max),
    }, true
}

range_from_string :: proc(s: string) -> Range {
    delim := strings.index_byte(s, '-')
    min, _ := strconv.parse_int(s[:delim])
    max, _ := strconv.parse_int(s[delim+1:])
    assert(min <= max)
    return {min, max}
}

merge_ranges :: proc(ranges: ^[dynamic]Range) {
    runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()

    // Bubble sort esque mergin alg. Perhaps divide and conquer would be better
    // but I'm not comfortable enough with it to use it here. Maybe some other
    // time.
    to_remove := make([dynamic]int, context.temp_allocator)
    merge_happened := true
    for merge_happened {
        merge_happened = false
        for i in 0..<len(ranges)-1 {
            if ranges[i] == INVALID_RANGE {
                continue
            }

            for j in i+1..<len(ranges) {
                if ranges[j] == INVALID_RANGE {
                    continue
                }

                merged, ok := range_merge(ranges[i], ranges[j])
                if !ok {
                    continue
                }
                merge_happened = true
                ranges[i] = merged
                ranges[j] = INVALID_RANGE
                append(&to_remove, j)
            }
        }
    }

    for i := 0; i < len(ranges); i += 1 {
        if ranges[i] == INVALID_RANGE {
            unordered_remove(ranges, i)
            i -= 1
        }
    }
}

main :: proc() {
    input_raw, err := os.read_entire_file("input/day5.txt", context.allocator)
    assert(err == nil)
    defer delete(input_raw)

    input := strings.trim_space(string(input_raw))
    delim := strings.index(input, "\n\n")
    ranges_it := input[:delim]
    ranges := make([dynamic]Range)
    defer delete(ranges)
    for line in strings.split_lines_iterator(&ranges_it) {
        append(&ranges, range_from_string(line))
    }
    merge_ranges(&ranges)

    fresh_count := 0
    nums_it := input[delim+2:]
    for line in strings.split_lines_iterator(&nums_it) {
        num, ok := strconv.parse_int(line)
        assert(ok)
        for range in ranges {
            if range_includes(range, num) {
                fresh_count += 1
                break
            }
        }
    }

    fresh_id_count := 0
    for range in ranges {
        fresh_id_count += range.max - range.min + 1
    }

    fmt.println("Part 1:", fresh_count)
    fmt.println("Part 2:", fresh_id_count)
}

@(test)
range_merging :: proc(t: ^testing.T) {
    input := "3-5\n10-14\n16-20\n12-18\n"

    ranges := make([dynamic]Range, context.temp_allocator)
    for line in strings.split_lines_iterator(&input) {
        append(&ranges, range_from_string(line))
    }
    merge_ranges(&ranges)

    expected := []Range {
        {3, 5},
        {10, 20},
    }
    testing.expect_value(t, len(ranges), len(expected))

    for range, i in expected {
        testing.expect_value(t, ranges[i], range)
    }
}

@(test)
day5_example_part1 :: proc(t: ^testing.T) {
    input := """
    3-5
    10-14
    16-20
    12-18

    1
    5
    8
    11
    17
    32
    """

    delim := strings.index(input, "\n\n")
    ranges_it := input[:delim]
    ranges := make([dynamic]Range)
    defer delete(ranges)
    for line in strings.split_lines_iterator(&ranges_it) {
        append(&ranges, range_from_string(line))
    }
    merge_ranges(&ranges)

    count := 0
    nums_it := input[delim+2:]
    for line in strings.split_lines_iterator(&nums_it) {
        num, ok := strconv.parse_int(line)
        assert(ok)
        for range in ranges {
            if range_includes(range, num) {
                count += 1
                break
            }
        }
    }

    testing.expect_value(t, count, 3)
}

@(test)
range_count :: proc(t: ^testing.T) {
    input := "3-5\n10-14\n16-20\n12-18\n"

    ranges := make([dynamic]Range, context.temp_allocator)
    for line in strings.split_lines_iterator(&input) {
        append(&ranges, range_from_string(line))
    }
    merge_ranges(&ranges)

    count := 0
    for range in ranges {
        count += range.max - range.min + 1
    }
    testing.expect_value(t, count, 14)
}
