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

	for (room in rooms) {
		print room ":"
		print_room(recursives, room)
		print_room(mundanes, room)

		lt[room] = find_distance(room, middle, 1, 1, middle)
		lb[room] = find_distance(room, middle, 1, room_size, middle)
		lr[room] = find_distance(room, middle, 1, middle, room_size)
		tb[room] = find_distance(room, 1, middle, room_size, middle)
		tr[room] = find_distance(room, 1, middle, middle, room_size)
		br[room] = find_distance(room, room_size, middle, middle, room_size)

		print "lt: " lt[room] " lb: " lb[room] " lr: " lr[room] " tb: " tb[room] " tr: " tr[room] " br: " br[room]
		print ""
	}
}

function find_distance(room, startrow, startcol, endrow, endcol,        r, c, nr, nc) {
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
		grid[r,c] = moves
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
