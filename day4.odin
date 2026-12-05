package aoc25

import "base:runtime"
import "core:mem"
import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "core:testing"

ROLL_MASK:u8 : 1<<7

construct_neighbor_map :: proc(input_map: string, allocator := context.allocator) -> (result: []u8, width: int, height: int) {
    input_map := strings.trim_space(input_map)
    width = strings.index_byte(input_map, '\n')
    height = strings.count(input_map, "\n") + 1

    result = make([]u8, width*height, allocator)

    log.debugf("%vx%v", width, height)

    y := 0
    it := input_map
    for line in strings.split_lines_iterator(&it) {
        assert(len(line) == width)
        assert(y < height)
        for c, x in line {
            if c == '.' {
                continue
            }

            for dy in -1..=1 {
                for dx in -1..=1 {
                    neighbor_x := x+dx
                    neighbor_y := y+dy

                    if neighbor_x < 0 || neighbor_x >= width { continue }
                    if neighbor_y < 0 || neighbor_y >= height { continue }

                    result[neighbor_x+neighbor_y*width] += 1
                }
            }
            result[x+y*width] -= 1
            // Cells with the bit 7 set has a roll on it.
            result[x+y*width] |= ROLL_MASK
        }

        y += 1
    }

    return result, width, height
}

count_removed :: proc(input_map: string) -> int {
    runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()

    nmap, width, height := construct_neighbor_map(input_map, context.temp_allocator)

    removed := 0
    for {
        removed_this_iteration := 0
        for y in 0..<height {
            for x in 0..<width {
                cell := nmap[x+y*width]
                if cell & ROLL_MASK != 0 && cell&~ROLL_MASK < 4 {
                    for dy in -1..=1 {
                        for dx in -1..=1 {
                            neighbor_x := x+dx
                            neighbor_y := y+dy

                            if neighbor_x < 0 || neighbor_x >= width { continue }
                            if neighbor_y < 0 || neighbor_y >= height { continue }

                            nmap[neighbor_x+neighbor_y*width] -= 1
                        }
                    }
                    nmap[x+y*width] = 0

                    removed_this_iteration += 1
                }
            }
        }
        removed += removed_this_iteration

        if removed_this_iteration == 0 {
            break
        }
    }

    return removed
}

main :: proc() {
    when ODIN_DEBUG {
        context.logger = log.create_console_logger()
    }

    input_raw, err := os.read_entire_file("input/day4.txt", context.allocator)
    if err != nil {
        panic("Couldn't open input file.")
    }
    defer delete(input_raw)

    {
        input := string(input_raw)
        nmap, width, height := construct_neighbor_map(input)
        count := 0
        for cell, i in nmap {
            if cell & ROLL_MASK != 0 && cell & ~ROLL_MASK < 4 {
                count += 1
            }
        }
        fmt.println("Part 1:", count)
    }

    removed := count_removed(string(input_raw))
    fmt.println("Part 2:", removed)
}

@(test)
day4_example_part1 :: proc(t: ^testing.T) {
    input := """
    ..@@.@@@@.
    @@@.@.@.@@
    @@@@@.@.@@
    @.@@@@..@.
    @@.@@@@.@@
    .@@@@@@@.@
    .@.@.@.@@@
    @.@@@.@@@@
    .@@@@@@@@.
    @.@.@@@.@.
    """

    nmap, width, height := construct_neighbor_map(input)
    defer delete(nmap)
    count := 0
    for cell, i in nmap {
        if cell & ROLL_MASK != 0 && cell & ~ROLL_MASK < 4 {
            count += 1
        }
    }

    testing.expect_value(t, count, 13)
}

@(test)
day4_example_part2 :: proc(t: ^testing.T) {
    input := """
    ..@@.@@@@.
    @@@.@.@.@@
    @@@@@.@.@@
    @.@@@@..@.
    @@.@@@@.@@
    .@@@@@@@.@
    .@.@.@.@@@
    @.@@@.@@@@
    .@@@@@@@@.
    @.@.@@@.@.
    """

    removed := count_removed(input)
    testing.expect_value(t, removed, 43)
}
