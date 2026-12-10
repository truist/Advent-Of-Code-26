#!/usr/bin/awk -f

/is at/ {
	locations[$1] = "at"
	split($4, nums, ",")
	instructions[$1,"num1"] = nums[1]
	instructions[$1,"num2"] = nums[2]
	next
}

/from/ {
	locations[$1] = "from"
	split($3, nums, ",")
	instructions[$1,"op1"] = nums[1]
	instructions[$1,"op2"] = nums[2]
	instructions[$1,"dep"] = $5
	next
}

/between/ {
	locations[$1] = "between"
	instructions[$1,"dep1"] = $4
	instructions[$1,"dep2"] = $6
	next
}

{
	print "Unmatched line: " $0
	exit 1
}

END {
	# print_array(locations)
	# print_array(instructions)

	evaluate("SHOVEL", answer)
	print answer[1] "," answer[2]
}

function evaluate(location, answer,        type, target1, target2) {
	type = locations[location]
	if ("at" == type) {
		answer[1] = instructions[location,"num1"]
		answer[2] = instructions[location,"num2"]
	} else if ("from" == type) {
		evaluate(instructions[location,"dep"], target)
		answer[1] = do_operation(target[1], instructions[location,"op1"])
		answer[2] = do_operation(target[2], instructions[location,"op2"])
	} else if ("between" == type) {
		evaluate(instructions[location,"dep1"], target1)
		evaluate(instructions[location,"dep2"], target2)
		answer[1] = (target1[1] + target2[1]) / 2
		answer[2] = (target1[2] + target2[2]) / 2
	} else {
		print "unrecognized type: " type
		exit 1
	}
	# print location " is at " answer[1] "," answer[2]
}

function do_operation(start, operation) {
	op = substr(operation, 1, 1)
	if ("+" == op) {
		return start + substr(operation, 2)
	} else if ("-" == op) {
		return start - substr(operation, 2)
	} else {
		print "unrecognized op: " op
		exit 1
	}
}

function print_array(a,        key) {
	for (key in a)
		print key ": " a[key]
}
