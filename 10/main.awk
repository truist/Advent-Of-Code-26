#!/usr/bin/awk -f

BEGIN {
	FS = ""

	dr[1] = -1; dc[1] =  0
	dr[2] =  1; dc[2] =  0
	dr[3] =  0; dc[3] = -1
	dr[4] =  0; dc[4] =  1
}

/^#+$/ {
	if (length(region_starts) > length(region_ends)) {
		region_ends[region_count] = NR
	} else {
		region_starts[++region_count] = NR
		region_widths[region_count] = NF
		max_width = (NF > max_width ? NF : max_width)
	}
}

/@/ {
	maze_counts[region_count] = gsub(/@/, "@", $0)
}

/#/ {
	for (c = 1; c <= NF; c++) {
		grid[NR,c] = $c
	}
}

# fully fill each maze with a number indicating the distance from the shelter, on all paths
#
# then iterate over all the possible moves (concurrently across all the robots),
# keeping track of (moves so far + total distance from the shelter)
# for each move, enqueue it in a binary heap
# dequeue the best element each time, until a solution is found
#
# maybe cache all the move states (and just keep the one with the best score) to avoid repeats,
# but maybe that just saves memory, not time

END {
	# print_array(region_starts)
	# print_array(region_ends)
	# print_array(region_widths)
	# print_array(maze_counts)
	# print_grid()

	# also populates maze_starts, maze_ends
	populate_grid()

	# print_grid()
	# print_array(maze_starts)
	# print_array(maze_ends)
	# print_array(maze_moves)

	total = 1
	for (region = 1; region <= region_count; region++) {
		total *= find_shortest_sequence_length(region)
	}

	print total
}

# find the robots' start positions
# loop
# iterate over all the directions
# for each direction, determine what would happen to each robot
# if all the robots are at the end, return moves
# add a record to the binary heap, with robot locations and total moves so far
# bubble based on moves + robot distances from the finish
function find_shortest_sequence_length(region,        id, next_id, direction, robot, rr, rc, nr, nc, next_distance, max_distance) {
	heap_size = 0
	next_id = 1
	delete heap
	delete records
	heap[++heap_size] = next_id

	for (robot = 1; robot <= maze_counts[region]; robot++) {
		rr = maze_starts[region,robot,"r"]
		rc = maze_starts[region,robot,"c"]
		next_distance = move_robot(rr, rc, next_id, robot, 0, 0)
		max_distance = (next_distance > max_distance ? next_distance : max_distance)
	}
	records[next_id,"moves"] = 0
	records[next_id,"score"] = 0 + max_distance

	next_id++

	# print_array(heap)
	# print_array(records)

	while(1) {
		# print_heap()
		id = dequeue()
		# print_region_state(region, id)
		# print_heap_element(id)

		for (direction = 1; direction <= 4; direction++) {

			max_distance = 0
			for (robot = 1; robot <= maze_counts[region]; robot++) {
				rr = records[id,robot,"r"]
				rc = records[id,robot,"c"]
				next_distance = move_robot(rr, rc, next_id, robot, dr[direction], dc[direction])
				max_distance = (next_distance > max_distance ? next_distance : max_distance)
			}

			records[next_id,"moves"] = records[id,"moves"] + 1
			if (0 == max_distance) {
				# print_region_state(region, next_id)
				print records[next_id,"moves"]
				return records[next_id,"moves"]
			} else {
				records[next_id,"score"] = records[next_id,"moves"] + max_distance
				# print "direction " direction ", id " next_id " is " records[next_id,"moves"] " moves + " max_distance " distance = " records[next_id,"score"] " score"
			}

			if (is_better(next_id, region)) {
				heap[++heap_size] = next_id++
				bubble_up()
			}
		}
	}
}

function is_better(next_id, region,        cache_key, robot, current_best, next_score) {
	cache_key = "region: " region
	for (robot = 1; robot <= maze_counts[region]; robot++) {
		cache_key = cache_key " r" robot "r: " records[next_id,robot,"r"]
		cache_key = cache_key " r" robot "c: " records[next_id,robot,"c"]
	}

	current_best = best_score[region,cache_key]
	next_score = records[next_id,"score"]
	if (0 == current_best || next_score < current_best) {
		best_score[region,cache_key] = next_score
		return 1
	} else {
		# print "not enqueued (" next_score ">" current_best ")"
	}
	return 0
}

function move_robot(rr, rc, next_id, robot, dr, dc) {
	# print "move: " dr "," dc
	nr = rr + dr
	nc = rc + dc
	if ("#" != grid[nr,nc]) {
		rr = nr
		rc = nc
	}

	records[next_id,robot,"r"] = rr
	records[next_id,robot,"c"] = rc

	return grid[rr,rc]
}

function bubble_up(        element_index, parent_index) {
	element_index = heap_size
	while (element_index > 1) {
		parent_index = int(element_index / 2)
		if (records[heap[parent_index],"score"] <= records[heap[element_index],"score"]) {
			break
		}

		swap(element_index, parent_index)
		element_index = parent_index
	}
}
function dequeue(        element_index) {
	id = heap[1]

	heap[1] = heap[heap_size]
	delete heap[heap_size--]

    bubble_down(1)

	return id
}
function bubble_down(element_index,        left_child_index, right_child_index, best_index) {
	while(1) {
		left_child_index = element_index * 2
		right_child_index = left_child_index + 1
		best_index = element_index

		if (left_child_index <= heap_size && records[heap[left_child_index],"score"] < records[heap[best_index],"score"]) {
			best_index = left_child_index
		}
		if (right_child_index <= heap_size && records[heap[right_child_index],"score"] < records[heap[best_index],"score"]) {
			best_index = right_child_index
		}

		if (best_index == element_index) {
			return
		}

		swap(element_index, best_index)
		element_index = best_index
	}
}
function swap(one, other,        temp) {
	# print "swap: " one "," other
	temp = heap[one];
	heap[one] = heap[other]
	heap[other] = temp
}


function populate_grid() {
	for (region = 1; region <= region_count; region++) {

		# the starts are always in this row
		row = region_starts[region] + 1
		maze_count = 0
		for (col = 2; col < region_widths[region]; col++) {
			if ("@" == grid[row,col]) {
				maze_starts[region,++maze_count,"r"] = row
				maze_starts[region,maze_count,"c"] = col
			}
		}

		# the ends are always in this row
		row = region_ends[region] - 1
		maze_count = 0
		for (col = 2; col < region_widths[region]; col++) {
			if ("S" == grid[row,col]) {
				maze_ends[region,++maze_count,"r"] = row
				maze_ends[region,maze_count,"c"] = col
			}
		}

		for (maze = 1; maze <= maze_count; maze++) {
			populate_maze(maze_ends[region,maze,"r"], maze_ends[region,maze,"c"])
		}
	}
}

function populate_maze(r, c,        moves, direction, nr, nc) {
	head = 1
	tail = 1
	enqueue(r, c, 0)

	while (tail > head) {
		r = queue[head,"r"]
		c = queue[head++,"c"]
		moves = grid[r,c]

		for (direction = 1; direction <= 4; direction++) {
			nr = r + dr[direction]
			nc = c + dc[direction]

			if ("@" == grid[nr,nc] || "." == grid[nr,nc]) {
				enqueue(nr, nc, moves + 1)
			}
		}
	}
}

function enqueue(r, c, moves) {
	queue[tail,"r"] = r
	queue[tail++,"c"] = c
	grid[r,c] = moves
}

function print_grid(        r, c) {
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= max_width; c++) {
			if ((r,c) in grid) {
				printf("%-4s", grid[r,c])
			}
		}
		printf("\n")
	}
	print ""
}

function print_region_state(region, id,        r, c, robot, robot_found) {
	# print id
	for (r = region_starts[region]; r <= region_ends[region]; r++) {
		for (c = 1; c <= max_width; c++) {
			if ((r,c) in grid) {
				robot_found = 0
				for (robot = 1; robot <= maze_counts[region]; robot++) {
					if (r == records[id,robot,"r"] && c == records[id,robot,"c"]) {
						# printf("%-4s", "@")
						printf("\033[93m%-4s\033[0m", "@")
						robot_found = 1
						break
					}
				}
				if (!robot_found) {
					printf("%-4s", grid[r,c])
				}
			}
		}
		printf("\n")
	}
	print ""
}

function print_heap(        id) {
	for (element_index in heap) {
		id = heap[element_index]
		print element_index " -> " id ": " records[id,"score"] " (parent: " int(element_index / 2) ")"
	}
}

function print_heap_element(id) {
	print id ": " records[id,"score"]
}

function print_array(a,        key) {
	for (key in a)
		print key ": " a[key]
	print ""
}
