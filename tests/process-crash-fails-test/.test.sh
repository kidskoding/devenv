#!/usr/bin/env bash
set -euo pipefail

# The nested `devenv test` runs this script again as part of enterTest.
# Succeed there so that only the process crash can fail the run.
recursion_marker=.process-crash-fails-test-running
if test -f "$recursion_marker"; then
  exit 0
fi

touch "$recursion_marker"
trap 'rm -f "$recursion_marker"' EXIT

set +e
output=$(devenv test --no-tui 2>&1)
status=$?
set -e

printf '%s\n' "$output"

if test "$status" -eq 0; then
  echo "FAIL: devenv test reported success after a process crashed"
  exit 1
fi

grep -q "CRASHER_EXITED" <<<"$output"
grep -q "Processes failed during tests" <<<"$output"
