#!/usr/bin/awk -f

/Seed:/ { seed = $2 }

/start:/ { start = $3 + 100000000000000 }

/length:/ { len = $3 }

END {
    for (i = start; i < start + len; i++) {
        printf "%s", character_at(i)
    }
    printf "\n"
}

function round_for_position(pos,    n, distance) {
    distance = pos - length(seed)
    n = int((sqrt(1 + 8 * distance) - 1) / 2)

    if (n * (n + 1) / 2 < distance) {
        n++
    }

    return n
}

function character_at(pos,    n, prior_length, offset) {
    while (pos > length(seed)) {
        n = round_for_position(pos)
        prior_length = length(seed) + n * (n - 1) / 2
        offset = pos - prior_length

        pos = 2 * n - offset
    }

    return substr(seed, pos, 1)
}
