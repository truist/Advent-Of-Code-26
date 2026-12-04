#!/usr/bin/awk -f

{
	if (NR == 1) {
		cols = length($0)
	}

	for (i = 1; i <= length($0); i++) {
		if (substr($0, i, 1) == "#") {
			trees[NR, i] = 1
		}
	}
}

function is_tree(r, c) {
	return (r, c) in trees
}

END {
	squares = 0

	# assume the input has the same number of rows and cols
	for (row = 1; row <= cols; row++) {
		for (col = 1; col <= cols; col++) {
			if (is_tree(row, col)) {
				# print "found tree at " row col
				for (offset = 1; offset <= NR - row; offset++) {
					for (rotation = 0; rotation < offset; rotation++) {
						# print "considering offset " offset " rotation " rotation
						if (is_tree(row + rotation, col + offset - rotation) \
							   && is_tree(row + offset - rotation, col - rotation) \
							   && is_tree(row + offset, col + offset - rotation - rotation)) {
							squares++
							# print "found a square"
						}
					}
				}
			}
		}
	}

	print squares
}
