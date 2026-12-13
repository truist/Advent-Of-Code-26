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
		print "instruction " i
		print_array(start_ids)

		delete new_start_ids
		new_start_index = 1
		for (key in start_ids) {
			acc_range = start_ids[key]

			if ("+" == operations[i]) {
				rewind_result = range_element(acc_range, 1) - operands[i] ":" range_element(acc_range, 2) - operands[i]
				print acc_range " - " operands[i] " = " rewind_result
			} else {
				# note that we reverse the order
				rewind_result = operands[i] - range_element(acc_range, 2) ":" operands[i] - range_element(acc_range, 1)
				print operands[i] " - " acc_range " = " rewind_result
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
					print "inequality worked: " modified_rewind_result
					new_start_ids[new_start_index++] = modified_rewind_result
				}

				# find any part of the range that would have met the condition
				if ("<" == conditions[i]) {
					met_range = test_inequality(acc_range, ">", thresholds[i] - 1)
				} else {
					met_range = test_inequality(acc_range, "<", thresholds[i] + 1)
				}
				if (met_range != "") {
					print "keeping acc_range: " met_range
					new_start_ids[new_start_index++] = met_range
				}
			} else {
				print "keeping rewind_result: " rewind_result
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

# function merge_ranges(left, right) {
# 	left1 = range_element(left, 1)
# 	left2 = range_element(left, 2)
# 	right1 = range_element(right, 1)
# 	right2 = range_element(right, 2)

# 	return min(left1, right1) ":" max(left2, right2)
# }

function min(a, b) {
	return (a < b ? a : b)
}
function max(a, b) {
	return (a > b ? a : b)
}

function consolidate_ranges(        si, nsi, ns_range, prior_ns_range) {
	print "new_start_ids:"
	print_array(new_start_ids)

	# for now, let's just hope that the values are approximately in sorted order
	si = 0
	for (nsi = 1; nsi <= length(new_start_ids); nsi++) {
		ns_range = new_start_ids[nsi]

		merged = 0
		if (nsi > 1) {
			left1 = range_element(ns_range, 1)
			left2 = range_element(ns_range, 2)
			right1 = range_element(start_ids[si], 1)
			right2 = range_element(start_ids[si], 2)
			if ((left2 >= right1 - 1 && left2 <= right2 + 1) || (right2 >= left1 - 1 && right2 <= left2 + 1)) {
			# if (nsi > 1 && ranges_intersect(ns_range, start_ids[si])) {
				print "merging " ns_range " with " start_ids[si] " into index " si
				merged = 1
				start_ids[si] = min(left1, right1) ":" max(left2, right2)
				# start_ids[si] = merge_ranges(start_ids[si], ns_range)
			}
		}
		if (!merged) {
			print "adding " ns_range " to index " si + 1
			start_ids[++si] = ns_range
		}
	}
}

# function ranges_intersect(left, right) {
# 	# 50-100, 75-125
# 	# 25-75, 50-100
# 	# 25-75, 75-100
# 	# 25-75, 76-80
# 	# 75-100, 25-75
# 	# 76-80, 25-75
# 	# 10-20, 30-40
# 	left1 = range_element(left, 1)
# 	left2 = range_element(left, 2)
# 	right1 = range_element(right, 1)
# 	right2 = range_element(right, 2)
# 	return (left2 >= right1 - 1 && left2 <= right2 + 1) || (right2 >= left1 - 1 && right2 <= left2 + 1)
# }

function range_element(range, element,      values) {
	if (range ~ /:/) {
		split(range, values, ":")
		return values[element]
	} else {
		return range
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

function print_array(arr,        key) {
	for (key in arr) {
		print key ": " arr[key]
	}
	# print ""
}
