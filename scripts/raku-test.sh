#!/usr/bin/env bash
# Run Raku tests via prove6. Used by pre-commit and for local runs.
set -euo pipefail

if ! command -v prove6 &>/dev/null; then
    RAKU_PREFIX=$(raku -e 'print $*EXECUTABLE.resolve.parent.parent')
    export PATH="$RAKU_PREFIX/share/perl6/site/bin:$RAKU_PREFIX/bin:$PATH"
fi

exec prove6 -Ilib t/
