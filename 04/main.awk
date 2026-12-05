#!/usr/bin/awk -f

matched = 0

# all ?
/^\?+$/ {
	total += 1
	next
}

# only ? and a single character, an arbitrary number of times
/^((\?*r)+|(\?*o)+|(\?*y)+|(\?*g)+|(\?*b)+|(\?*v)+)\?*$/ {
	total += 1
	next
}

# no ?
/^[roygbv]+$/ {
	# print $0
	instructions = substr($0, 1, 1)
	# print instructions
	for (b = 2; b <= length($0); b++) {
		looped = 1
		for (r = 0; r <= length($0) - b; r += length(instructions)) {
			remaining_length = min(length(instructions), length($0) - (b + r) + 1)
			# print "b: " b " r: " r " rl: " remaining_length

			remaining_instructions = substr(instructions, 1, remaining_length)
			remaining_barcode = substr($0, b + r, length(instructions))
			# print "ri: " remaining_instructions " rb: " remaining_barcode

			if (remaining_instructions != remaining_barcode) {
				# print "can't loop " instructions
				looped = 0
				break
			}
		}
		if (looped) {
			# print "looped " $0 " with " instructions
			total += length(instructions)
			next
		} else {
			instructions = instructions substr($0, b, 1)
		}
	}

	# print "couldn't loop " $0
	total += length($0)

	next
}

{
	# print "barcode: " $0
	for (loop_length = 1; loop_length <= length($0); loop_length++) {
		instructions = repeat("?", loop_length)
		# print "instructions: " instructions

		looped = 1
		for (barcode_position = 1; barcode_position <= length($0); barcode_position += loop_length) {
			barcode_segment = substr($0, barcode_position, loop_length)

			for (segment_position = 1; segment_position <= length(barcode_segment); segment_position++) {
				segment_char = substr(barcode_segment, segment_position, 1)
				# print "segment_char: " segment_char
				if (segment_char != "?") {
					instructions_char = substr(instructions, segment_position % length(instructions), 1)
					# print "instructions_char: " instructions_char
					if (instructions_char == segment_char) {
						# print "=="
						continue
					} else if ("?" == instructions_char) {
						# print "overwrite"
						instructions = setchar(instructions, segment_position, segment_char)
						continue
					} else {
						# print "not looped"
						looped = 0
						break
					}
				}
			}
		}

		if (looped) {
			print "looped " $0 " with " instructions
			total += length(instructions)
			next
		}
	}

	print "shouldn't get here: " $0
	exit 1
}

{ print $0 }

END { print total }

function min(a, b) { return a < b ? a : b }
function max(a, b) { return a > b ? a : b }

function repeat(c, n,    s) {
	s = sprintf("%*s", n, "")
	gsub(/ /, c, s)
	return s
}

function setchar(s, i, c) {
    return substr(s, 1, i-1) c substr(s, i+1)
}
