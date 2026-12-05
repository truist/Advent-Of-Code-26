#!/usr/bin/awk -f

1 == NR {
	split($0, buttons, " ")
	buttons[0] = "[*1]" # no-op
}

END {
	for (i = 1; i <= length(buttons) - 1; i++) {
		results[calculate_result(i, 0, 0)] += 1
		for (j = 1; j <= length(buttons) - 1; j++) {
			results[calculate_result(i, j, 0)] += 1
			for (k = 1; k <= length(buttons) - 1; k++) {
				results[calculate_result(i, j, k)] += 1
			}
		}
	}

	for (key in results) {
		print key ": " results[key]
		total += key
	}
	print total
}

function calculate_result(i, j, k) {
	return perform_button(buttons[k], perform_button(buttons[j], perform_button(buttons[i], 0)))
}

function perform_button(b, val) {
	if (b ~ /^\[[[:digit:]]\]$/) { # N
		digit = substr(b, 2, 1)
		if (0 == val)
			return digit
		else
			return val digit
	} else if (b ~ /^\[\*[[:digit:]]\]$/) { # *N
		return val * substr(b, 3, 1)
	} else if (b ~ /^\[\/[[:digit:]]\]$/) { # /N
		return int(val / substr(b, 3, 1))
	} else if (b ~ /^\[[[:digit:]]->[[:digit:]]\]$/) { # N->M
		left = substr(b, 2, 1)
		right = substr(b, 5, 1)
		gsub(left, right, val)
		return val
	} else if ("[oct]" == b) {
		return sprintf("%o", val)
	} else if ("[bksp]" == b) {
		if (1 == length(val)) {
			return 0
		} else {
			return substr(val, 1, length(val) - 1)
		}
	} else {
		print "error: shouldn't get here: " b
		exit 1
	}
}
