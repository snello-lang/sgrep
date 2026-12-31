#!/bin/bash
# Copyright 2026 The Snello Programming Language. All rights reserved.
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file.

# Checks the sgrep binary it is given before a release is published: it
# says its version, finds a line in a directory, leaves out what an
# ignore file says, reads a pipe, and ends with the status each calls
# for. The files it searches are in a new temporary directory, which is
# left to the system. Needs bash alone.
#
#	bash release/smoke.sh PATH VERSION
set -euo pipefail

binary=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
version=$2

fail() {
    echo "release/smoke.sh: $*" >&2
    exit 1
}

# expect STATUS PRINTED ARGUMENT... runs sgrep and holds it to both.
expect() {
    local wanted=$1 want=$2 status=0 got
    shift 2
    got=$("$binary" "$@" | tr -d '\r') || status=$?
    [ "$got" = "$want" ] || fail "sgrep $* printed: $got"
    [ "$status" = "$wanted" ] || fail "sgrep $* ended with status $status, want $wanted"
}

expect 0 "sgrep $version" --version

cd "$(mktemp -d)"
mkdir -p tree/deep
printf 'one\na needle\n' > tree/deep/found.txt
printf 'a needle\n' > tree/left.log
printf '*.log\n' > tree/.ignore

expect 0 "tree/deep/found.txt:2:a needle" -n 'ne+dle' tree
expect 1 "" nothing tree
expect 2 "" needle missing 2>/dev/null
[ "$(printf 'x\nneedle\n' | "$binary" -n needle | tr -d '\r')" = "2:needle" ] || fail "a pipe is not searched"
echo "release/smoke.sh: sgrep $version searches"
