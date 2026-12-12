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
			maze_moves[region,maze] += populate_grid(maze_ends[region,maze,"r"], maze_ends[region,maze,"c"])
		}
	}

	print_grid()
	# print_array(maze_starts)
	# print_array(maze_ends)
	# print_array(maze_moves)
}

function populate_grid(r, c,        moves, path_length, direction, nr, nc) {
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

			if ("@" == grid[nr,nc]) {
				path_length = moves + 1
				enqueue(nr, nc, moves + 1)
			} else if ("." == grid[nr,nc]) {
				enqueue(nr, nc, moves + 1)
			}
		}
	}

	return path_length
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
