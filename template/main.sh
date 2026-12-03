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


