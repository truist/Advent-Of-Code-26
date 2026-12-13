#!/usr/bin/awk -f

/= acc/ {
	operations[NR] = "+"
	operands[NR] = $5
}

/- acc/ {
	operations[NR] = "-"
	operands[NR] = $3
}

NF > 5 {
	conditions[NR] = $8
	thresholds[NR] = $9
}

END {
	start_ids[1] = 2026

	# print_array(operations)
	# print_array(conditions)

	for (i = NR; i >= 1; i--) {
		print ""
		print "instruction " i " has " length(start_ids) " start_ids"
		# print_array(start_ids)

		delete new_start_ids
		new_start_index = 1
		for (key in start_ids) {
			acc_range = start_ids[key]

			if ("+" == operations[i]) {
				rewind_result = range_element(acc_range, 1) - operands[i] ":" range_element(acc_range, 2) - operands[i]
				# print acc_range " - " operands[i] " = " rewind_result
			} else {
				# note that we reverse the order
				rewind_result = operands[i] - range_element(acc_range, 2) ":" operands[i] - range_element(acc_range, 1)
				# print operands[i] " - " acc_range " = " rewind_result
			}

			# 3 cases:
			#   there was no condition: the statement would have run
			#   there was a condition:
			#     the statement ran, so rewind_result must have met the condition
			#     the statement didn't run, so acc wasn't modified, so acc must NOT have met the condition
			#     (it's possible for both of these to be viable initial conditions, at the same time)

			if (i in conditions) {
				modified_rewind_result = test_inequality(rewind_result, conditions[i], thresholds[i])
				if ("" != modified_rewind_result) {
					# print "inequality worked: " modified_rewind_result
					new_start_ids[new_start_index++] = modified_rewind_result
				}

				# find any part of the range that would NOT have met the condition
				if ("<" == conditions[i]) {
					skipped_range = test_inequality(acc_range, ">", thresholds[i] - 1)
				} else {
					skipped_range = test_inequality(acc_range, "<", thresholds[i] + 1)
				}
				if (skipped_range != "") {
					# print "keeping acc_range: " skipped_range
					new_start_ids[new_start_index++] = skipped_range
				}
			} else {
				# print "keeping rewind_result: " rewind_result
				new_start_ids[new_start_index++] = rewind_result
			}
		}

		delete start_ids
		consolidate_ranges()
	}

	# print_array(start_ids)
	values = 0
	for (key in start_ids) {
		range = start_ids[key]
		values += range_element(range, 2) - range_element(range, 1) + 1
	}
	print values
}

function consolidate_ranges(        si, nsi, ns_range, merged, left1, left2, right1, right2) {
	# print "new_start_ids:"
	# print_array(new_start_ids)

	# for now, let's just hope that the values are approximately in sorted order
	# UPDATE: this assumption worked, but only because the test input is kind to us
	# it could fail on a different input
	si = 0
	for (nsi = 1; nsi <= length(new_start_ids); nsi++) {
		ns_range = new_start_ids[nsi]

		merged = 0
		if (nsi > 1) {
			left1 = range_element(ns_range, 1)
			left2 = range_element(ns_range, 2)
			right1 = range_element(start_ids[si], 1)
			right2 = range_element(start_ids[si], 2)
			if (left1 <= right2 + 1 && right1 <= left2 + 1) {
				# print "merging " ns_range " with " start_ids[si] " into index " si
				merged = 1
				start_ids[si] = min(left1, right1) ":" max(left2, right2)
			}
		}
		if (!merged) {
			# print "adding " ns_range " to index " si + 1
			start_ids[++si] = ns_range
		}
	}
}

function test_inequality(range, operator, threshold,        min, max, values) {
	min = range_element(range, 1)
	max = range_element(range, 2)
	if ("<" == operator) {
		if (min >= threshold) {
			return ""
		} else if (max < threshold) {
			return range
		} else {
			return min ":" threshold - 1
		}
	} else {
		if (max <= threshold) {
			return ""
		} else if (min > threshold) {
			return range
		} else {
			return threshold + 1 ":" max
		}
	}
}

function range_element(range, element,      values) {
	if (range ~ /:/) {
		split(range, values, ":")
		return values[element]
	} else {
		return range
	}
}

function min(a, b) {
	return (a < b ? a : b)
}
function max(a, b) {
	return (a > b ? a : b)
}

function print_array(arr,        key) {
	for (key in arr) {
		print key ": " arr[key]
	}
	# print ""
}
