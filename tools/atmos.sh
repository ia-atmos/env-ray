#!/bin/sh
# Builds an Atmos program of this environment:
#
#   tools/atmos.sh <file.atm> <out>
#
# with the Atmos compiler and this environment (--env: env.atm before the
# program, and env.cfg for raylib). ASAN=1 builds with the address
# sanitizer.

ROOT=$(cd "$(dirname "$0")/.." && pwd)
[ -n "$ASAN" ] && export ATMOS_ASAN=1
ATMOS_CFLAGS="${ATMOS_CFLAGS:--O2}" "$ROOT/ext/ceu-atmos/atmos" --env="$ROOT/" -o "$2" "$1"
