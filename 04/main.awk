#!/usr/bin/awk -f

{ single_string = single_string $0 }

END {
	# test repeating patterns of increasing length
	for (loop_length = 1; loop_length <= length(single_string); loop_length++) {
		# start with a pattern of all ?
		instructions = repeat("?", loop_length)

		looped = 1
		# grab segments of loop_length from the barcode
		for (barcode_position = 1; barcode_position <= length(single_string); barcode_position += loop_length) {
			barcode_segment = substr(single_string, barcode_position, loop_length)

			# compare the segment to the pattern
			for (segment_position = 1; segment_position <= length(barcode_segment); segment_position++) {
				segment_char = substr(barcode_segment, segment_position, 1)

				# each time we encounter a real character...
				if (segment_char != "?") {
					# grrrr, 1-based modulo
					instructions_char = substr(instructions, (segment_position - 1) % length(instructions) + 1, 1)

					# ...either it matches
					if (instructions_char == segment_char) {
						continue
					# ...or it can replace a ? with a real value, in the pattern
					} else if ("?" == instructions_char) {
						instructions = setchar(instructions, segment_position, segment_char)
						continue
					# ...or the pattern doesn't work
					} else {
						looped = 0
						break
					}
				}
			}
		}

		if (looped) {
			print length(instructions)
			exit 0
		}
	}

	print "shouldn't get here"
	exit 1
}

function repeat(c, n,    s) {
	s = sprintf("%*s", n, "")
	gsub(/ /, c, s)
	return s
}

function setchar(s, i, c) {
    return substr(s, 1, i-1) c substr(s, i+1)
}
