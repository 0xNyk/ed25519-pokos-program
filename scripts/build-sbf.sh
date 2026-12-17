#!/usr/bin/env bash
# Builds an on-chain program, and fails if it links a function whose stack frame is over the
# limit of SBF.
#
# `cargo build-sbf` reports such a function as an error and succeeds all the same.  Code of a
# dependency that the program never calls can be over the limit, as the Poseidon1 constants
# of `p3-koala-bear` are: the linker drops it, so it is harmless.  A function that stays in
# the program is not.
#
# Usage: build-sbf.sh <manifest path> [arguments of cargo build-sbf]
set -euo pipefail

manifest=$1
shift

target_dir=${CARGO_TARGET_DIR:-target}
log=$(mktemp)
trap 'rm -f "$log"' EXIT

# The compiler reports a frame only when it compiles the function, so nothing may come from
# an earlier build.
rm -rf "$target_dir"/sbpf*-solana-solana

cargo build-sbf --manifest-path "$manifest" "$@" 2>&1 | tee "$log"

message='overflows the maximum allowed frame space'
functions=$(sed -n "s/^Error: Function \(.*\) $message.*/\1/p" "$log" | sort -u)

# A report this script cannot read must not pass for no report at all.
if [ "$(grep -c "$message" "$log")" != "$(grep -c "^Error: Function .* $message" "$log")" ]; then
    echo "error: cannot read the stack frame reports of cargo build-sbf" >&2
    exit 1
fi

# The build before `cargo build-sbf` strips it, which names every function it holds.
programs=$(find "$target_dir"/sbpf*-solana-solana/release -maxdepth 1 -name '*.so')
if [ -z "$programs" ]; then
    echo "error: no program was built in $target_dir" >&2
    exit 1
fi

linked=0
for function in $functions; do
    for program in $programs; do
        if grep -aqF -- "$function" "$program"; then
            echo "error: $program links $function, whose stack frame is over the limit" >&2
            linked=1
        fi
    done
done
[ "$linked" -eq 0 ] || exit 1

count=$(printf '%s' "$functions" | grep -c . || true)
echo "Stack frames: $count function(s) over the limit, none linked into the program."
