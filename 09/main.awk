#!/usr/bin/awk -f

BEGIN {
	FS = ""

	connects_W["-"] = 1
	connects_W["7"] = 1
	connects_W["J"] = 1

	connects_E["-"] = 1
	connects_E["F"] = 1
	connects_E["L"] = 1

	connects_N["|"] = 1
	connects_N["L"] = 1
	connects_N["J"] = 1

	connects_S["|"] = 1
	connects_S["F"] = 1
	connects_S["7"] = 1
}

{
	for (c = 1; c <= NF; c++) {
		grid[NR,c] = $c
	}
}

END {
	print_grid()

	deduce_grid()

	print ""
	print_grid()

	print ""
	print "total print time: " calc_print_time()
}

function deduce_grid(        deduce_count, r, c) {
	deduce_count = 1
	while (deduce_count > 0) {
		deduce_count = 0
		for (r = 1; r <= NR; r++) {
			for (c = 1; c <= NF; c++) {
				deduce_count += deduce(r, c)
			}
		}
	}
}

function deduce(row, col,        N, E, S, W, blocked_N, blocked_W, blocked_E, blocked_S) {
	if ("." != get(row, col)) {
		return 0
	}

	N = get(row - 1, col)
	E = get(row, col + 1)
	S = get(row + 1, col)
	W = get(row, col - 1)

	blocked_N = (1 == row || ("." != N && !(N in connects_S)))
	blocked_W = (1 == col || ("." != W && !(W in connects_E)))
	# F
	if ((S in connects_N && E in connects_W) \
		|| (blocked_N \
			&& blocked_W \
			&& ("." == E || E in connects_W) \
			&& ("." == S || S in connects_N))) {
		grid[row,col] = "F"
		return 1
	}

	blocked_E = (NF == col || ("." != E && !(E in connects_W)))
	# 7
	if ((W in connects_E && S in connects_N) \
		|| (blocked_N \
			&& blocked_E \
			&& ("." == W || W in connects_E) \
			&& ("." == S || S in connects_N))) {
		grid[row,col] = "7"
		return 1
	}

	blocked_S = (NR == row || ("." != S && !(S in connects_N)))
	# L
	if ((N in connects_S && E in connects_W) \
		|| (blocked_S \
			&& blocked_W \
			&& ("." == E || E in connects_W) \
			&& ("." == N || N in connects_S))) {
		grid[row,col] = "L"
		return 1
	}

	# J
	if ((N in connects_S && W in connects_E) \
		|| (blocked_S \
			&& blocked_E \
			&& ("." == W || W in connects_E) \
			&& ("." == N || N in connects_S))) {
		grid[row,col] = "J"
		return 1
	}

	# horizontal
	if ((blocked_N && blocked_S) || (W in connects_E && E in connects_W)) {
		grid[row,col] = "-"
		return 1
	}

	# vertical
	if ((blocked_W && blocked_E) || (N in connects_S && S in connects_N)) {
		grid[row,col] = "|"
		return 1
	}

	return 0
}

function calc_print_time(       total_print_time, r, c, trace, print_time) {
	total_print_time = 0
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= NF; c++) {
			trace = get(r, c)
			print_time = 0
			if ("|" == trace) {
				print_time = 2
			} else if ("-" == trace) {
				print_time = 3
			} else if ("F" == trace) {
				print_time = 5
			} else if ("7" == trace) {
				print_time = 7
			} else if ("L" == trace) {
				print_time = 11
			} else if ("J" == trace) {
				print_time = 13
			}

			if (print_time > 0) {
				total_print_time += (print_time * (1 + (r - 1) + (c - 1) * 1000))
			}
		}
	}
	return total_print_time
}

function get(row, col) {
	if (row < 1 || col < 1 || row > NR || col > NF) {
		return ""
	} else {
		return grid[row,col]
	}
}

function print_grid(        r, c) {
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= NF; c++) {
			printf("%s", get(r, c))
		}
		printf("\n")
	}
}
