#!/usr/bin/awk -f

BEGIN {
    FS = "-"
}

{
	spec_count = split($2, neighbor_list, ",")
	for (spec_index = 1; spec_index <= spec_count; spec_index++) {
		light = neighbor_list[spec_index]

		neighbors[$1,++neighbor_counts[$1]] = light
		neighbors[light,++neighbor_counts[light]] = $1
	}
}

END {
	# print_array(neighbors)
	# print_array(neighbor_counts)
	for (light in neighbor_counts) {
		if (2 == neighbor_counts[light]) {
			corners[++corner_count] = light
		}
	}
	# print_array(corners)

	for (corner_index in corners) {
		measure_distances(corners[corner_index])
	}
	# print_array(distances)

	for (light in neighbor_counts) {
		if (neighbor_counts[light] > 3) {
			if (distances[corners[1],light] == distances[corners[2],light] \
				   && distances[corners[2],light] == distances[corners[3],light] \
				   && distances[corners[3],light] == distances[corners[4],light]) {
				print "center: " light
				exit 0
			}
		}
	}
}

function measure_distances(corner) {
	queue_head = 1
	queue_tail = 1
	delete queue
	queue[queue_tail++] = corner

	distances[corner,corner] = 0

	while (queue_tail > queue_head) {
		current = queue[queue_head++]

		for (neighbor_index = 1; neighbor_index <= neighbor_counts[current]; neighbor_index++) {
			neighbor = neighbors[current,neighbor_index]

			if (!((corner,neighbor) in distances)) {
				distances[corner,neighbor] = distances[corner,current] + 1

				queue[queue_tail++] = neighbor
			}
		}
	}
}

function print_array(a,        key) {
	for (key in a)
		print key ": " a[key]
}
