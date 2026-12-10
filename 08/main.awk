#!/usr/bin/awk -f

/Seed:/ { seed = $2 }

/start:/ { start = $3 + 100000000000000 }
# /start:/ { start = $3 }

/length:/ { len = $3 }

END {
	needed_length = length(seed)
	for (needed_rounds = 1; 1; needed_rounds++) {
		prior_length = needed_length
		needed_length += needed_rounds
		if (needed_length >= start + len) {
			break
		}
	}

	password = seed
	for (i = 1; 1; i++) {
		password = password reverse(substr(password, i, i))
		if (length(password) > needed_rounds * 2) {
			break
		}
	}

	print "start: " start
	print "len: " len
	print "needed_rounds: " needed_rounds
	print "needed_length: " needed_length
	print "prior_length: " prior_length
	print "length(password): " length(password)

	final_round_substr_start = start - prior_length
	print "frss: " final_round_substr_start

	print "in round " needed_rounds " we would copy " needed_rounds " characters from position " needed_rounds " to position " prior_length ", but reversed"
	new_segment = substr(password, needed_rounds, needed_rounds)

	print "then the password would be at " start ", which would be " final_round_substr_start " characters into the new (reversed) segment"
	# grab out the smaller segment before reversing it, for speed
	# but I don't really understand why the offset is "2" here
	segment_substr = substr(new_segment, needed_rounds - final_round_substr_start - len + 2, len)

	print reverse(segment_substr)

	# print substr(password, start, len)
}

function reverse(str,    i, result) {
    for (i = length(str); i >= 1; i--) {
        result = result substr(str, i, 1)
    }
    return result
}
