#!/usr/bin/awk -f

BEGIN {
	acc = 2026
}

/= acc.*if/ {
	if (test_inequality($8, $9)) {
		mod_acc($4, $5)
	}
	next
}

/- acc.*if/ {
	if (test_inequality($8, $9)) {
		sub_acc($3)
	}
	next
}

function test_inequality(operator, value) {
	if ("<" == operator) {
		return acc < value
	} else {
		return acc > value
	}
}

/= acc/ {
	mod_acc($4, $5)
}

/- acc/ {
	sub_acc($3)
}

function mod_acc(sign, value) {
	if ("+" == sign) {
		acc += value
	} else {
		acc -= value
	}
}

function sub_acc(value) {
	acc = value - acc
}

END { print acc }
