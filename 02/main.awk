#!/usr/bin/env awk -f

BEGIN {
    waypoints = "roygbv"
}

{
    print $0

    total_distance = 0
	rearranged = ""
    last_index = 1

	# everything is 1-based, not 0-based
    for (i = 1; i <= length($0); i++) {
		instructions[substr($0, i, 1)] += 1
    }

	while (1) {
		max_distance = 0
		max_instruction = 0

		for (instruction in instructions) {
			if (instructions[instruction] > 0) {
				key_index = index(waypoints, instruction)
				key_distance = (key_index - last_index + 5) % 6 + 1
				if (key_distance > max_distance) {
					max_distance = key_distance
					max_instruction = instruction
				}
			}
		}

		if (max_distance > 0) {
			instructions[max_instruction]--
			total_distance += max_distance
			last_index = index(waypoints, max_instruction)
			rearranged = rearranged max_instruction
		} else {
			break
		}
	}

	print rearranged
    print total_distance
}
