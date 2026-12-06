#!/usr/bin/awk -f

BEGIN {
    FS = "-"
}

/^known/ {
	knowns[++known_count] = $2
	knowns_y[$2] = $3
	knowns_x[$2] = $4
	next
}

/^unknown/ {
	unknown = $2
	next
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
	for (light in neighbor_counts) {
		if (2 == neighbor_counts[light]) {
			corners[++corner_count] = light
		}
	}

	primary_corner = corners[1]
	# print "primary corner: " primary_corner

	measure_distances(primary_corner)
	adjacent_corner = (distances[primary_corner,corners[2]] <= distances[primary_corner,corners[3]] ? corners[2] : corners[3])
	# print "adjacent corner: " adjacent_corner

	# technically "number of intervals" not "number of lights"
	grid_width = distances[primary_corner,adjacent_corner]
	# print "grid width: " grid_width

	measure_distances(adjacent_corner)

	for (known in knowns) {
		calc_base_coords(known)
	}
	calc_base_coords(unknown)
	# print "x coords:"
	# print_array(base_x)
	# print "y coords:"
	# print_array(base_y)

	for (x_mod = -1; x_mod <= 1; x_mod += 2) {
		for (y_mod = -1; y_mod <= 1; y_mod += 2) {
			for (swap = 0; swap <= 1; swap++) {
				success = 1
				translate_x = 0
				translate_y = 0

				for (cell in knowns) {
					# print "cell: " cell
					# print "knowns: " knowns_x[cell] "," knowns_y[cell]

					temp_x = transform_x(cell, swap, x_mod, y_mod)
					temp_y = transform_y(cell, swap, x_mod, y_mod)
					# print "temps: " temp_x "," temp_y

					# assume the knowns are bigger than the temps - maybe that's not safe?
					translate_x = (translate_x > 0 ? translate_x : knowns_x[cell] - temp_x)
					translate_y = (translate_y > 0 ? translate_y : knowns_y[cell] - temp_y)
					# print "translations: " translate_x "," translate_y

					if (temp_x + translate_x != knowns_x[cell] || temp_y + translate_y != knowns_y[cell]) {
						# print "failed"
						success = 0
						break
					}
				}

				if (success) {
					print transform_y(unknown, swap, x_mod, y_mod) + translate_y "," transform_x(unknown, swap, x_mod, y_mod) + translate_x
					exit 0
				}
			}
		}
	}

	print "failed"
	exit 1
}

function transform_x(cell, swap, x_mod, y_mod) {
	return (swap ? base_y[cell] * y_mod : base_x[cell] * x_mod)
}
function transform_y(cell, swap, x_mod, y_mod) {
	return (swap ? base_x[cell] * x_mod : base_y[cell] * y_mod)
}

# calculation per ChatGPT
function calc_base_coords(cell) {
	base_x[cell] = (grid_width + distances[primary_corner,cell] - distances[adjacent_corner,cell]) / 2
	base_y[cell] = distances[primary_corner,cell] - base_x[cell]
}

function measure_distances(corner,        queue_head, queue_tail, queue, current, neighbor_index, neighbor) {
	queue_head = 1
	queue_tail = 1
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
