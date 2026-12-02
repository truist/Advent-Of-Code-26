#!/usr/bin/env bash
set -e
set -u
set -o pipefail

if [[ $# -ne 1 ]]; then
	echo "args: <file>" >&2
	exit 1
fi

_failed() {
	echo "$0 - Script failed at line $1"
}

# Trap the ERR
trap '_failed $LINENO' ERR

input=$1

cat "$input" | sort | uniq -c | sort -nr | head -3 | awk '
	BEGIN	{ total=1 }
			{ total *= $2 }
	END		{ print total }
'
