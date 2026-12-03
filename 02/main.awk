#!/usr/bin/env awk -f

BEGIN {
    waypoints = "roygbv"
}

{
    print $0

    total = 0
    last = 1

	# everything is 1-based, not 0-based
    for (i = 1; i <= length($0); i++) {
		target = substr($0, i, 1)

		# this is 1-based too
		target_index = index(waypoints, target)

		distance = (target_index - last + 5) % 6 + 1
		total += distance

        last = target_index
    }

    print total
}
