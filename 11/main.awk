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
	start_ids[2026] = 1

	# print_array(operations)
	# print_array(conditions)

	for (i = NR; i >= 1; i--) {
		delete new_start_ids
		for (acc in start_ids) {
			if ("+" == operations[i]) {
				rewind_result = acc - operands[i]
			} else {
				# acc = 10 - iv
				# acc - 10 = -iv
				# -acc + 10 = iv
				# iv = 10 - acc
				rewind_result = operands[i] - acc
			}

			# 3 cases:
			#   there was no condition: the statement would have run
			#   there was a condition:
			#     the statement ran, so rewind_result must have met the condition
			#     the statement didn't run, so acc wasn't modified, so acc must NOT have met the condition
			#     (it's possible for both of these to be viable initial conditions, at the same time)

			if (i in conditions) {
				if (test_inequality(rewind_result, conditions[i], thresholds[i])) {
					new_start_ids[rewind_result] = 1
				}
				if (!test_inequality(acc, conditions[i], thresholds[i])) {
					new_start_ids[acc] = 1
				}
			} else {
				new_start_ids[rewind_result] = 1
			}
		}

		delete start_ids
		for (key in new_start_ids) {
			start_ids[key] = new_start_ids[key]
		}

		print "instruction " i ": " length(start_ids)
		print_start_ids()
	}

	# print_array(start_ids)
	print length(start_ids)
}

function test_inequality(value, operator, threshold) {
	if ("<" == operator) {
		return value < threshold
	} else {
		return value > threshold
	}
}

function print_start_ids(        first_key, min_id, max_id, key, sorted_index, unsorted_index, sorted, i) {
	first_key = 1
	for (key in start_ids) {
		if (first_key) {
			min_id = key
			max_id = key
			first_key = 0
		}
		min_id = (key < min_id ? key : min_id)
		max_id = (key > max_id ? key : max_id)
	}

	sorted_index = 0
	for (unsorted_index = min_id; unsorted_index <= max_id; unsorted_index++) {
		if (unsorted_index in start_ids) {
			sorted[++sorted_index] = unsorted_index
		}
	}

	for (i = 1; i <= sorted_index; i++) {
		print sorted[i]
	}
}

function print_array(arr,        key) {
	for (key in arr) {
		print key ": " arr[key]
	}
	print ""
}
