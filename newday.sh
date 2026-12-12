#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "args: <two-digit-day, e.g. '01'>" >&2
	exit 1
fi

day="$1"

mkdir "$day"
cp template/* "$day/"

cd "$day"

# vim main.* ./*
