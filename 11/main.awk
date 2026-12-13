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
				rewind_result = range_element(acc_range, 1) - operands[i] "-" range_element(acc_range, 2) - operands[i]
				print acc_range " - " operands[i] " = " rewind_result
			} else {
				# note that we reverse the order
				rewind_result = operands[i] - range_element(acc_range, 2) "-" operands[i] - range_element(acc_range, 1)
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
				if (modified_rewind_result) {
					print "inequality worked: " modified_rewind_result
					new_start_ids[new_start_index++] = modified_rewind_result
				}
				if (!test_inequality(acc_range, conditions[i], thresholds[i])) {
					# does this need to trim acc_range if it is a range?
					print "keeping acc_range: " acc_range
					new_start_ids[new_start_index++] = acc_range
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

function merge_ranges(left, right) {
	left1 = range_element(left, 1)
	left2 = range_element(left, 2)
	right1 = range_element(right, 1)
	right2 = range_element(right, 2)

	return min(left1, right1) "-" max(left2, right2)
}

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
		if (nsi > 1 && range_element(ns_range, 1) <= range_element(prior_ns_range, 2) + 1) {
			print "merging " ns_range " with " prior_ns_range " into index " si
			start_ids[si] = merge_ranges(prior_ns_range, ns_range)
		} else {
			print "adding " ns_range " to index " si + 1
			start_ids[++si] = ns_range
		}
		prior_ns_range = ns_range
	}
}

# function consolidate_ranges(        first_key, min_id, max_id, key, sorted_index, unsorted_index, prior_value) {
	# sorted_index = 0
	# for (unsorted_index = min_id; unsorted_index <= max_id; unsorted_index++) {
	# 	if (unsorted_index in new_start_ids) {
	# 		print unsorted_index " is in new_start_ids"
	# 		if (prior_value == unsorted_index - 1) {
	# 			print "new value is prior_value + 1"
	# 			if (!in_range) {
	# 				range_start = unsorted_index - 1
	# 				print "range_start: " range_start
	# 			}
	# 			in_range = 1
	# 		} else {
	# 			print "new value is disjoint"
	# 			start_ids[++sorted_index] = unsorted_index
	# 		}

	# 		prior_value = unsorted_index
	# 	} else {
	# 		print unsorted_index " is not in new_start_ids"
	# 		if (in_range) {
	# 			print "finishing a range"
	# 			in_range = 0
	# 			start_ids[sorted_index] = range_start "-" unsorted_index - 1
	# 		}
	# 	}
	# }
	# if (in_range) {
	# 	print "still in a range at the end"
	# 	start_ids[sorted_index] = range_start "-" unsorted_index - 1
	# }
	# print ""
# }

function range_element(range, element,      values) {
	if (range ~ "-") {
		split(range, values, "-")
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
			return min "-" threshold - 1
		}
	} else {
		if (max <= threshold) {
			return ""
		} else if (min > threshold) {
			return range
		} else {
			return threshold + 1 "-" max
		}
	}
}

function print_array(arr,        key) {
	for (key in arr) {
		print key ": " arr[key]
	}
	# print ""
}
