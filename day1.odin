package aoc25

import "core:fmt"
import "core:log"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

part1 :: proc(content: []u8) {
    dial := 50
    count := 0
    it := string(content)
    for line in strings.split_lines_iterator(&it) {
        dir := line[0]
        amount, _ := strconv.parse_int(line[1:])
        if dir == 'L' {
            amount *= -1
        }
        dial += amount
        dial %%= 100

        if dial == 0 {
            count += 1
        }
    }

    fmt.printfln("Part 1: %v", count)
}

rotations_passing_zero :: proc(input: string) -> int {
    dial := 50
    count := 0
    it := input
    for line in strings.split_lines_iterator(&it) {
        // log.debug(line)
        dir := line[0]
        amount, _ := strconv.parse_int(line[1:])
        if dir == 'L' {
            amount *= -1
        }
        dial += amount
        switch {
        case dial < 0:
            quotion := abs(dial) / 100
            if dial != amount {
                count += 1
            }
            count += quotion
            if quotion > 0 {
                log.debug(line)
            }
        case dial == 0:
            count += 1
            log.debug(line)
        case dial > 0:
            quotion := dial / 100
            count += quotion
            if quotion > 0 {
                log.debug(line)
            }
        }
        dial %%= 100
        // log.debug(dial)
    }

    return count
}

part2 :: proc(content: []u8) {
    fmt.printfln("Part 2: %v", rotations_passing_zero(string(content)))
}

main :: proc() {
    content, _ := os.read_entire_file("input/day1.txt", context.allocator)
    defer delete(content)

    // part1(content)
    part2(content)
}

@(test)
test_part2 :: proc(t: ^testing.T) {
    input := """
    L68
    L30
    R48
    L5
    R60
    L55
    L1
    L99
    R14
    L82
    """

    count := rotations_passing_zero(input)
    testing.expect_value(t, count, 6)
}

@(test)
big_positive_rotation :: proc(t: ^testing.T) {
    count := rotations_passing_zero("R1000")
    testing.expect_value(t, count, 10)
}

@(test)
big_negative_rotation :: proc(t: ^testing.T) {
    count := rotations_passing_zero("L1000")
    testing.expect_value(t, count, 10)
}

@(test)
rotation_from_zero :: proc(t: ^testing.T) {
    input := """
    L50
    L1
    """

    count := rotations_passing_zero(input)
    testing.expect_value(t, count, 1)
}

@(test)
big_negative_rotation_from_zero :: proc(t: ^testing.T) {
    input := """
    L50
    L1001
    """

    count := rotations_passing_zero(input)
    testing.expect_value(t, count, 11)
}

@(test)
big_positive_rotation_from_zero :: proc(t: ^testing.T) {
    input := """
    L50
    R1001
    """

    count := rotations_passing_zero(input)
    testing.expect_value(t, count, 11)
}
