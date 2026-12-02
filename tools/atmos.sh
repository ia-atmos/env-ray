#!/bin/sh
# Builds an Atmos program of this environment, as anyone would:
#
#   tools/atmos.sh <file.atm> <out>
#
# is `atmos --env=<this directory>/ --emit=exe:<out> <file.atm>`, with the
# compiler of tools/setup.sh. ASAN=1 adds --debug=asan.

ROOT=$(cd "$(dirname "$0")/.." && pwd)
exec "$ROOT/ext/ceu-atmos/atmos" --env="$ROOT/" ${ASAN:+--debug=asan} --emit=exe:"$2" "$1"
