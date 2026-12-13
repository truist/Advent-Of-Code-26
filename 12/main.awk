#!/usr/bin/awk -f

BEGIN {
	FS = ""

	dr[1] = -1; dc[1] =  0
	dr[2] =  1; dc[2] =  0
	dr[3] =  0; dc[3] = -1
	dr[4] =  0; dc[4] =  1
}

$0 ~ /^Room/ {
	current_room = $7
	rooms[current_room] = 1
	next
}

/^$/ {
	current_room_row = 0
}

/[^#.]/ {
	current_room_row++
	for (c = 1; c <= NF; c++) {
		recursives[current_room,current_room_row,c] = $c
	}
}

/[#\.]/ {
	current_room_row++
	for (c = 1; c <= NF; c++) {
		mundanes[current_room,current_room_row,c] = $c
	}
}

END {
	room_size = NF
	middle = int(room_size / 2) + 1

	load_mundane_distances()

	# it looks like even the recursive maps always exit in the middle of each edge!
	for (room in rooms) {
		print_expanded_map(room, 3)
	}

	load_recursive_distances(8)


	# min_dist = 0
	# for (r = 1; r <= room_size; r++) {
	# 	dist = find_recursive_distance("T", r)
	# 	if (dist > 0 && (0 == min_dist || dist < min_dist)) {
	# 		min_dist = dist
	# 	}
	# }

	# print min_dist
}

function print_expanded_map(room, depth) {
	print room ":"
	expanded_size = room_size ^ depth

	for (r = 1; r <= expanded_size; r++) {
		for (c = 1; c <= expanded_size; c++) {
			printf("%s", expanded_cell(room, depth, r, c))
		}
		printf("\n")
	}
	print ""
}

# assume rooms of size 5
# want 125,19 at depth 3
# pass 3,125,19
# first recursion should get the room at 5,1
#   ceil(125 / (room_size ^ (depth - 1) = 25)) = 5
#   ceil(19 / (room_size ^ (depth - 1) = 25)) = 1
# ...with a depth of 1 (just subtract)
# ...with r,c of 25,19
#	(125 - 1) % (room_size ^ (depth - 1)) + 1 = 5
#	(19 - 1) % (room_size ^ (depth - 1)) + 1 = 4
function expanded_cell(start_room, depth, r, c) {
	if (depth == 1) {
		return mundanes[start_room,r,c]
	} else {
		rd = room_size ^ (depth - 1)
		return expanded_cell(recursives[start_room,ceil(r/rd),ceil(c/rd)], depth - 1, mod_base_1(r, rd), mod_base_1(c, rd))
	}
}
function ceil(x) {
    return int(x) + (x > int(x))
}
function mod_base_1(x, n) {
	return (x - 1) % n + 1
}

function find_recursive_distance(room, startrow, startcol, endrow, endcol, depth,        r, c, cf, moves) {
	# print ""
	# print "frd for row " startrow

	delete queue
	delete cache
	head = 1
	tail = 1
	enqueue_directional(startrow, startcol, "w", 0)

	while (tail > head) {
		# print_array(queue)
		# print_array(cache)

		r = queue[head,"r"]
		c = queue[head,"c"]
		cf = queue[head++,"cf"]
		moves = cache[r,c,cf]

		nested_room = recursives[room,r,c]

		print "evaluating room " nested_room " at " r "," c " (from " cf "): " moves

		if ("w" == cf) {
			if (r > 1 && lt[nested_room] > 0) {
				enqueue_directional(r - 1, c, "s", moves + lt[nested_room] + 1)
			}
			if (r < room_size && lb[nested_room] > 0) {
				enqueue_directional(r + 1, c, "n", moves + lb[nested_room] + 1)
			}
			if (lr[nested_room] > 0) {
				if (room_size == c) {
					return moves + lr[nested_room]
				}
				enqueue_directional(r, c + 1, "w", moves + lr[nested_room] + 1)
			}
		} else if ("n" == cf) {
			if (tr[nested_room] > 0) {
				if (room_size == c) {
					return moves + tr[nested_room]
				}
				enqueue_directional(r, c + 1, "w", moves + tr[nested_room] + 1)
			}
			if (r < room_size && tb[nested_room] > 0) {
				enqueue_directional(r + 1, c, "n", moves + tb[nested_room] + 1)
			}
			if (c > 1 && lt[nested_room] > 0) {
				enqueue_directional(r, c - 1, "e", moves + lt[nested_room] + 1)
			}
		} else if ("s" == cf) {
			if (br[nested_room] > 0) {
				if (room_size == c) {
					return moves + br[nested_room]
				}
				enqueue_directional(r, c + 1, "w", moves + br[nested_room] + 1)
			}
			if (r > 1 && tb[nested_room] > 0) {
				enqueue_directional(r - 1, c, "s", moves + tb[nested_room] + 1)
			}
			if (c > 1 && lb[nested_room] > 0) {
				enqueue_directional(r, c - 1, "e", moves + lb[nested_room] + 1)
			}
		} else if ("e" == cf) {
			if (r > 1 && tr[nested_room] > 0) {
				enqueue_directional(r - 1, c, "s", moves + tr[nested_room] + 1)
			}
			if (r < room_size && br[nested_room] > 0) {
				enqueue_directional(r + 1, c, "n", moves + br[nested_room] + 1)
			}
			if (c > 1 && lr[nested_room] > 0) {
				enqueue_directional(r, c - 1, "e", moves + lr[nested_room] + 1)
			}
		} else {
			print "unrecognized cf: " cf
			exit 1
		}
	}

	return 0
}

function enqueue_directional(r, c, came_from, moves) {
	if (!((r,c,came_from) in cache)) {
		cache[r,c,came_from] = moves

		queue[tail,"r"] = r
		queue[tail,"c"] = c
		queue[tail,"cf"] = came_from
		tail++
	}
}

function find_mundane_distance(room, startrow, startcol, endrow, endcol,        r, c, moves, nr, nc) {
	delete queue
	delete cache
	head = 1
	tail = 1
	enqueue(startrow, startcol, 0)

	while (tail > head) {
		r = queue[head,"r"]
		c = queue[head++,"c"]
		moves = cache[r,c]

		for (direction = 1; direction <= 4; direction++) {
			nr = r + dr[direction]
			nc = c + dc[direction]

			if (endrow == nr && endcol == nc) {
				return moves + 1
			} else if ("." == mundanes[room,nr,nc]) {
				enqueue(nr, nc, moves + 1)
			}
		}
	}
	return 0 # no path
}

function enqueue(r, c, moves) {
	if (!((r,c) in cache)) {
		cache[r,c] = moves

		queue[tail,"r"] = r
		queue[tail++,"c"] = c
	}
}

function load_recursive_distances(depth,        room) {
	for (room in rooms) {
		print room ":"
		for (depth = 1; depth <= 8; depth++) {
			lt[room,depth] = find_recursive_distance(room, middle, 1, 1, middle, depth)
			lb[room,depth] = find_recursive_distance(room, middle, 1, room_size, middle, depth)
			lr[room,depth] = find_recursive_distance(room, middle, 1, middle, room_size, depth)
			tb[room,depth] = find_recursive_distance(room, 1, middle, room_size, middle, depth)
			tr[room,depth] = find_recursive_distance(room, 1, middle, middle, room_size, depth)
			br[room,depth] = find_recursive_distance(room, room_size, middle, middle, room_size, depth)

			print "depth: " depth " lt: " lt[room,depth] " lb: " lb[room,depth] " lr: " lr[room,depth] " tb: " tb[room,depth] " tr: " tr[room,depth] " br: " br[room,depth]
		}
		print ""
	}
}

function load_mundane_distances(        room) {
	for (room in rooms) {
		print room ":"
		print_room(recursives, room)
		print_room(mundanes, room)

		lt[room] = find_mundane_distance(room, middle, 1, 1, middle)
		lb[room] = find_mundane_distance(room, middle, 1, room_size, middle)
		lr[room] = find_mundane_distance(room, middle, 1, middle, room_size)
		tb[room] = find_mundane_distance(room, 1, middle, room_size, middle)
		tr[room] = find_mundane_distance(room, 1, middle, middle, room_size)
		br[room] = find_mundane_distance(room, room_size, middle, middle, room_size)

		print "lt: " lt[room] " lb: " lb[room] " lr: " lr[room] " tb: " tb[room] " tr: " tr[room] " br: " br[room]
		print ""
	}
}

function print_room(data, room,        r, c) {
	for (r = 1; r <= room_size; r++) {
		for (c = 1; c <= room_size; c++) {
			printf("%s", data[room,r,c])
		}
		printf("\n")
	}
	print ""
}

function max(a, b) {
	return (a > b ? a : b)
}

function print_array(a,        key) {
	for (key in a) {
		print key ": " a[key]
	}
	print ""
}
