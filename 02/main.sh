#!/usr/bin/env bash
set -e
set -u
set -o pipefail

if [[ $# -ne 1 ]]; then
	echo "args: <file>" >&2
	exit 1
fi

input=$1

_failed() {
	echo "$0 - Script failed at line $1"
}

# Trap the ERR
trap '_failed $LINENO' ERR

# set -x

declare -A r
declare -A o
declare -A y
declare -A g
declare -A b
declare -A v

first_offset=6
for name in r o y g b v; do
	declare -n current_map="$name"

	next_offset="$first_offset"
	for target in r o y g b v; do
		# shellcheck disable=SC2034,SC2004
		current_map[$target]=$next_offset

		if [[ $next_offset -eq 6 ]]; then
			next_offset=1
		else
			next_offset=$((next_offset + 1))
		fi
	done

	first_offset=$((first_offset - 1))
done
# declare -p r
# declare -p o
# declare -p y
# declare -p g
# declare -p b
# declare -p v


while read -r line ; do
	echo "$line"
	total=0
	lastchar="r"
	for ((i=0; i<${#line}; i++)); do
		targetchar="${line:i:1}"

		# shellcheck disable=SC2178
		declare -n current_map=$lastchar
		offset=${current_map[$targetchar]}

		total=$((total + offset))

		lastchar=$targetchar
	done

	echo "$total"
done < "$input"

