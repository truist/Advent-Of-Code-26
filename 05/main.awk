#!/usr/bin/awk -f

1 == NR {
	split($0, buttons, " ")
}

END {
	iterate(0, 0)

	for (key in results) {
		# print key ": " results[key]
		total += key
	}
	print total
}

function iterate(initial_val, depth,     i, new_val) {
	if (initial_val in results) {
		return
	}
	results[initial_val] += 1

	for (i = 1; i <= length(buttons); i++) {
		new_val = perform_button(buttons[i], initial_val)
		# print "depth " depth ": " initial_val " " buttons[i] " " new_val
		iterate(new_val, depth + 1)
	}
}

function perform_button(b, val) {
	if (b ~ /^\[[[:digit:]]\]$/) { # N
		if (4 == length(val)) {
			return val
		}
		digit = substr(b, 2, 1)
		if (0 == val)
			return digit
		else
			return val digit
	} else if (b ~ /^\[\*[[:digit:]]\]$/) { # *N
		result = val * substr(b, 3, 1)
		if (length(result) > 4) {
			return val
		} else {
			return result
		}
	} else if (b ~ /^\[\/[[:digit:]]\]$/) { # /N
		return int(val / substr(b, 3, 1))
	} else if (b ~ /^\[[[:digit:]]->[[:digit:]]\]$/) { # N->M
		left = substr(b, 2, 1)
		right = substr(b, 5, 1)
		gsub(left, right, val)
		return val
	} else if ("[oct]" == b) {
		result = sprintf("%o", val)
		if (length(result) > 4) {
			return val
		} else {
			return result
		}
	} else if ("[bksp]" == b) {
		if (1 == length(val)) {
			return 0
		} else {
			return substr(val, 1, length(val) - 1)
		}
	} else {
		print "error: shouldn't get here: " b ", " val
		exit 1
	}
}
