#!/usr/bin/awk -f

BEGIN {
	FS = ""

	region_count = 1
	region_starts[region_count] = 1
}

/#/ {
	for (c = 1; c <= NF; c++) {
		grid[NR,c] = $c
	}
}

/^$/ {
	region_starts[++region_count] = NR + 1
}

END {
	# print_array(region_starts)
	# print_grid()

	total = 1
	for (region = 1; region <= region_count; region++) {
		for (row = region_starts[region] + 1; row < (region == region_count ? NR : region_starts[region + 1]); row++) {
			for (col = 2; col < NF; col++) {
				if ("@" == grid[row,col]) {
					region_moves[region] += count_moves(row, col)
				}
			}
		}
		total *= region_moves[region]
	}

	# print_grid()
	print total
}

function count_moves(r, c,        moves) {
	head = 1
	tail = 1
	enqueue(r, c, 0)

	while (tail > head) {
		r = queue[head,"r"]
		c = queue[head++,"c"]
		moves = grid[r,c]

		if ("S" == grid[r-1,c] || "S" == grid[r+1,c] || "S" == grid[r,c-1] || "S" == grid[r,c+1]) {
			return moves + 1
		}

		if ("." == grid[r-1,c]) {
			enqueue(r-1, c, moves + 1)
		}
		if ("." == grid[r+1,c]) {
			enqueue(r+1, c, moves + 1)
		}
		if ("." == grid[r,c-1]) {
			enqueue(r, c-1, moves + 1)
		}
		if ("." == grid[r,c+1]) {
			enqueue(r, c+1, moves + 1)
		}
	}

	print "ran out of queue!"
	print_grid()
	exit 1
}

function enqueue(r, c, moves) {
	queue[tail,"r"] = r
	queue[tail++,"c"] = c
	grid[r,c] = moves
}

function print_grid(        r, c) {
	print ""
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= NF; c++) {
			printf("%s", grid[r,c])
		}
		printf("\n")
	}
}

function print_array(a,        key) {
	for (key in a)
		print key ": " a[key]
}
