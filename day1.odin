// Day 1 of AOC
package main

import "core:bytes"
import "core:fmt"
import "core:mem"
import vmem "core:mem/virtual"
import "core:os"
import "core:strconv"

USE_STATIC_ARENA :: #config(USE_STATIC_ARENA, false)

arena: vmem.Arena
when USE_STATIC_ARENA {
	ARENA_SIZE :: 4 * mem.Megabyte
	arena_buf: [ARENA_SIZE]byte
}

main :: proc() {

	{ 	// setup memory arena
		when USE_STATIC_ARENA { 	// fixed buffer memory arena, exists in data segment
			err := vmem.arena_init_buffer(&arena, arena_buf[:])
			assert(err == .None)
			context.allocator = vmem.arena_allocator(&arena)
		} else { 	// alternate: memory arena with static size (not strictly nessisary)
			err := vmem.arena_init_static(&arena)
			assert(err == .None)
		}

		context.allocator = vmem.arena_allocator(&arena)
	}

	frequency := map[int]int{}
	{ 	// parse file
		input, err := os.read_entire_file_from_path("./inputs/day1.txt", context.temp_allocator)
		assert(err == nil, fmt.tprintf("%s", err))

		split_bytes := bytes.split(input, []byte{'\n'})

		for num in split_bytes {
			id := strconv.parse_int(string(num)) or_continue
			count := frequency[id] or_else 0
			frequency[id] = count + 1
		}
	}

	{ 	// Day 1 - Most common
		find_most_common :: proc(input: map[int]int) -> int {
			count_highest := 0
			id_highest := 0
			for k, v in input {
				if v > count_highest {
					count_highest = v
					id_highest = k
				}
			}
			return id_highest
		}

		first := find_most_common(frequency); delete_key(&frequency, first)
		second := find_most_common(frequency); delete_key(&frequency, second)
		third := find_most_common(frequency)

		fmt.printf(
			"The top 3 most common ids: %d, %d, %d\n\nTheir product: %d\n",
			first,
			second,
			third,
			first * second * third,
		)
	}

	{ 	// Day 2 - Least common
		find_least_common :: proc(input: map[int]int) -> int {
			count_lowest := size_of(int)
			id_lowest := 0
			for k, v in input {
				if v < count_lowest {
					count_lowest = v
					id_lowest = k
				}
			}
			return id_lowest
		}

		first := find_least_common(frequency); delete_key(&frequency, first)
		second := find_least_common(frequency); delete_key(&frequency, second)
		third := find_least_common(frequency)

		fmt.printf(
			"The top 3 least common ids: %d, %d, %d\n\nTheir product: %d\n",
			first,
			second,
			third,
			first * second * third,
		)
	}
}
