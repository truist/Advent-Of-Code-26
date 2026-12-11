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
	print_grid(grid)

	deduce_grid()
	print_grid(grid)

	get_obstruction_count()
	if (!solve_grid(grid, 1, 1)) {
		print "we failed to solve the grid!"
		exit 1
	}
	print_grid(grid)

	print ""
	print "total print time: " calc_print_time(grid)
}

function get_obstruction_count() {
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= NF; c++) {
			if ("#" == get(grid, r, c)) {
				obstruction_count++
			}
		}
	}
}

function solve_grid(clone_grid, initial_r, initial_c,        r, c) {
	# print "solve_grid " initial_r "," initial_c

	for (r = initial_r; r <= NR; r++) {
		for (c = initial_c; c <= NF; c++) {
			if (!solve(clone_grid, r, c)) {
				return 0
			} else {
				loop_length = check_loop(clone_grid, r, c)
				if (0 == loop_length || loop_length ~ /,/) {
					continue
				} else if (0 == (NR * NF) - loop_length - obstruction_count) {
					print "a single complete loop!"
					return 1
				} else { # we have a loop, but it's not the whole grid
					print "small loop starting at " r "," c
					return 0
				}
			}
		}
		initial_c = 1
	}

	print "we ran off the end of the grid!"
	exit 1

	# # print "finished solve_grid with initial_r " initial_r
	# # print_grid(clone_grid)
	# if (check_single_loop(clone_grid)) {
	# 	# print "it was a single loop"
	# 	return 1
	# } else {
	# 	# print "it wasn't a single loop"
	# 	return 0
	# }
}

function solve(clone_grid, row, col,        N, E, S, W, blocked_N, blocked_W, blocked_E, blocked_S) {
	if ("." != get(clone_grid, row, col)) {
		return 1
	}

	N = get(clone_grid, row - 1, col)
	E = get(clone_grid, row, col + 1)
	S = get(clone_grid, row + 1, col)
	W = get(clone_grid, row, col - 1)

	blocked_N = (1 == row || ("." != N && !(N in connects_S)))
	blocked_W = (1 == col || ("." != W && !(W in connects_E)))
	blocked_E = (NF == col || ("." != E && !(E in connects_W)))
	blocked_S = (NR == row || ("." != S && !(S in connects_N)))

	if (!blocked_E && !blocked_S && !(W in connects_E) && !(N in connects_S) && test_solve(clone_grid, row, col, "F")) {
		return 1
	}
	if (!blocked_W && !blocked_S && !(E in connects_W) && !(N in connects_S) && test_solve(clone_grid, row, col, "7")) {
		return 1
	}
	if (!blocked_E && !blocked_N && !(W in connects_E) && !(S in connects_N) && test_solve(clone_grid, row, col, "L")) {
		return 1
	}
	if (!blocked_W && !blocked_N && !(E in connects_W) && !(S in connects_N) && test_solve(clone_grid, row, col, "J")) {
		return 1
	}
	if (!blocked_W && !blocked_E && !(N in connects_S) && !(S in connects_N) && test_solve(clone_grid, row, col, "-")) {
		return 1
	}
	if (!blocked_N && !blocked_S && !(E in connects_W) && !(W in connects_E) && test_solve(clone_grid, row, col, "|")) {
		return 1
	}
	# print "no fit at " row "," col
	return 0
}

function test_solve(clone_grid, row, col, val,        new_clone_grid, result) {
	test_count++
	if (0 == test_count % 10) {
		print test_count
		print "testing " row "," col " as " val
	}

	# copy_grid(clone_grid, new_clone_grid)
	# new_clone_grid[row,col] = val
	clone_grid[row,col] = val

	result = solve_grid(clone_grid, row, col)

	if (!result) {
		# print "failed " row "," col " as " val
		clone_grid[row,col] = "."
	} else {
		# replace_grid(clone_grid, new_clone_grid)
	}
	return result
}

function check_loop(clone_grid, r, c,    came_from,        start_r, start_c, trace_count, trace) {
	if (r < 1 || c < 1 || r > NR || c > NF) { return 0 }

	trace = get(clone_grid, r, c)
	if ("#" == trace || "." == trace) { return 0 }

	start_r = r
	start_c = c
	# print "start_r,start_c: " start_r "," start_c

	trace_count = 0
	while(1) {
		trace_count++
		# print r "," c ": " trace
		if ("F" == trace) {
			if ("S" != came_from) {
				came_from = "N"
				r++
			} else {
				came_from = "W"
				c++
			}
		} else if ("7" == trace) {
			if ("W" != came_from) {
				came_from = "E"
				c--
			} else {
				came_from = "N"
				r++
			}
		} else if ("L" == trace) {
			if ("E" != came_from) {
				came_from = "W"
				c++
			} else {
				came_from = "S"
				r--
			}
		} else if ("J" == trace) {
			if ("W" != came_from) {
				came_from = "E"
				c--
			} else {
				came_from = "S"
				r--
			}
		} else if ("-" == trace) {
			if ("W" != came_from) {
				came_from = "E"
				c--
			} else {
				came_from = "W"
				c++
			}
		} else if ("|" == trace) {
			if ("N" != came_from) {
				came_from = "S"
				r--
			} else {
				came_from = "N"
				r++
			}
		} else if ("." == trace) {
			return r "," c # no loop, formatted for deduce()'s convenience
		} else {
			print "unrecognized trace: " trace " at " r "," c
			print_grid(clone_grid)
			exit 1
		}

		if (r == start_r && c == start_c) {
			return trace_count
		}

		trace = get(clone_grid, r, c)
	}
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

function deduce(row, col,        N, E, S, W, blocked_N, blocked_W, blocked_E, blocked_S, N_path_end, E_path_end, S_path_end, W_path_end, N_coord_string, E_coord_string, S_coord_string, W_coord_string) {
	if ("." != get(grid, row, col)) {
		return 0
	}

	N = get(grid, row - 1, col)
	E = get(grid, row, col + 1)
	S = get(grid, row + 1, col)
	W = get(grid, row, col - 1)

	# print_grid(grid)
	if (N in connects_S) { N_path_end = check_loop(grid, row - 1, col, "S") }
	if (E in connects_W) { E_path_end = check_loop(grid, row, col + 1, "W") }
	if (S in connects_N) { S_path_end = check_loop(grid, row + 1, col, "N") }
	if (W in connects_E) { W_path_end = check_loop(grid, row, col - 1, "E") }
	# print "for " row "," col ", NESW path ends are:"
	# print N_path_end
	# print E_path_end
	# print S_path_end
	# print W_path_end

	N_coord_string = row - 1 "," col
	E_coord_string = row "," col + 1
	S_coord_string = row + 1 "," col
	W_coord_string = row "," col - 1

	blocked_N = (1 == row || ("." != N && !(N in connects_S)) || E_path_end == N_coord_string || W_path_end == N_coord_string)
	blocked_W = (1 == col || ("." != W && !(W in connects_E)) || N_path_end == W_coord_string || S_path_end == W_coord_string)
	# F
	if ((S in connects_N && E in connects_W) \
		|| (blocked_N \
			&& blocked_W \
			&& ("." == E || E in connects_W) \
			&& ("." == S || S in connects_N))) {
		grid[row,col] = "F"
		return 1
	}

	blocked_E = (NF == col || ("." != E && !(E in connects_W)) || N_path_end == E_coord_string || S_path_end == E_coord_string)
	# 7
	if ((W in connects_E && S in connects_N) \
		|| (blocked_N \
			&& blocked_E \
			&& ("." == W || W in connects_E) \
			&& ("." == S || S in connects_N))) {
		grid[row,col] = "7"
		return 1
	}

	blocked_S = (NR == row || ("." != S && !(S in connects_N)) || E_path_end == S_coord_string || W_path_end == S_coord_string)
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

function calc_print_time(clone_grid,       total_print_time, r, c, trace, print_time) {
	total_print_time = 0
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= NF; c++) {
			trace = get(clone_grid, r, c)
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

function get(source_grid, row, col) {
	if (row < 1 || col < 1 || row > NR || col > NF) {
		return ""
	} else {
		return source_grid[row,col]
	}
}

# function copy_grid(source, dest,    key) {
#     for (key in source) {
#         dest[key] = source[key]
#     }
# }
# function replace_grid(target, source,        key) {
#     delete target

#     for (key in source) {
#         target[key] = source[key]
#     }
# }

function print_grid(source_grid,        r, c) {
	print ""
	for (r = 1; r <= NR; r++) {
		for (c = 1; c <= NF; c++) {
			printf("%s", get(source_grid, r, c))
		}
		printf("\n")
	}
}
