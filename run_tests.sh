#!/usr/bin/env bash
# Run all bats tests in the tests/ directory.
# Usage: ./run_tests.sh

set -euo pipefail
cd "$(dirname "$0")"

echo "=== Running all tests ==="
bats tests/*.bats
