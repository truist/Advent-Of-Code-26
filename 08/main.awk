#!/usr/bin/awk -f

/Seed:/ { seed = $2 }

/start:/ { start = $3 }

/length:/ { len = $3 }

END {
	password = seed
	for (i = 1; 1; i++) {
		password = password reverse(substr(password, i, i))

		if (start + len <= length(password)) {
			break
		}
	}

	print substr(password, start, len)
}

function reverse(str,    i, result) {
    for (i = length(str); i >= 1; i--) {
        result = result substr(str, i, 1)
    }
    return result
}
