#!/usr/bin/awk -f

BEGIN {
	FS = ""

	dr[1] = -1; dc[1] =  0
	dr[2] =  1; dc[2] =  0
	dr[3] =  0; dc[3] = -1
	dr[4] =  0; dc[4] =  1
}

/#/ {
	for (c = 1; c <= NF; c++) {
		grid[NR,c] = $c
	}
}

/@/ {
	maze_counts[region_count] = gsub(/@/, "@", s)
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
	# print_grid()

	# also populates maze_starts, maze_ends
	populate_grid()

	print_grid()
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
function find_shortest_sequence_length(region,        id, next_id, direction, robot, rr, rc, nr, nc, aggregate_distance) {
	heap_size = 0
	delete heap
	heap[++heap_size] = ++next_id

	for (robot = 1; robot <= maze_counts[region]; robot++) {
		rr = maze_starts[region,robot,"r"]
		rc = maze_starts[region,robot,"c"]
		aggregate_distance += move_robot(rr, rc, next_id, robot, 0, 0)
	}
	records[next_id,"moves"] = 0
	records[next_id,"score"] = 0 + aggregate_distance

	while(1) {
		id = dequeue()

		for (direction = 1; direction <= 4; direction++) {
			heap[++heap_size] = ++next_id

			aggregate_distance = 0
			for (robot = 1; robot <= records[id,"count"]; robot++) {
				rr = records[id,robot,"r"]
				rc = records[id,robot,"c"]
				aggregate_distance += move_robot(rr, rc, next_id, robot, dr[direction], dc[direction])
			}

			records[next_id,"moves"] = records[id,"moves"] + 1
			if (0 == aggregate_distance) {
				return records[next_id,"moves"]
			} else {
				records[next_id,"score"] = records[next_id,"moves"] + aggregate_distance
			}

			bubble_up()
		}
	}
}

function move_robot(rr, rc, next_id, robot, dr, dc) {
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

function bubble_up(id,        parent, temp) {
	while (id > 1) {
		parent = int(id / 2)
		if (records[parent,"score"] <= records[id,"score"]) {
			break
		}

		swap(id, parent)
		id = parent
	}
}

function dequeue(        id) {
	id = heap[1]

	heap[1] = heap[heap_size]
	delete heap[heap_size--]

    bubble_down(1)

	return id
}
function bubble_down(id,        left, right, best) {
	while(1) {
		left = id * 2
		right = left + 1
		best = id

		if (left <= heap_size && records[left,"score"] < records[best,"score"]) {
			best = left
		}
		if (right <= heap_size && records[right,"score"] < records[best,"score"]) {
			best = right
		}

		if (best == id) {
			return
		}

		swap(id, best)
		id = best
	}
}
function swap(one, other,        temp) {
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

function print_array(a,        key) {
	for (key in a)
		print key ": " a[key]
	print ""
}
