#!/usr/bin/awk -f

{
	if (NR == 1) {
		cols = length($0)
	}

	for (i = 1; i <= length($0); i++) {
		grid[NR, i] = substr($0, i, 1)
	}
}

function is_tree(r, c) {
	return grid[r, c] == "#"
}

END {
	squares = 0

	# assume the input has the same number of rows and cols
	for (row = 1; row <= cols; row++) {
		for (col = 1; col <= cols; col++) {
			if (is_tree(row, col)) {
				for (offset = 1; offset <= cols - col; offset++) {
					if (is_tree(row, col + offset) && is_tree(row + offset, col) && is_tree(row + offset, col + offset)) {
						squares++
					}
				}
			}
		}
	}

	print squares
}
