#!/usr/bin/env bash
# Unified local & CI test runner for Stryx.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> [1/5] SwiftPM unit tests (StryxCoreTests)"
swift test

echo "==> [2/5] Native C ASan/UBSan tests (runtime/common/profile_loader.h)"
bash runtime/tests/profile_loader/run.sh

echo "==> [3/5] Declarative game manifest schema validation"
python3 scripts/validate-manifests.py

echo "==> [4/5] FH6 installer options tests"
python3 fixes/test-fh6-options.py

echo "==> [5/5] Fix & engine documentation consistency"
python3 tools/export-fix-docs.py --check

if [[ -x "/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine" ]] && [[ -f "engine/tests/fh6-narrow-sparse/run.sh" ]]; then
    echo "==> [Bonus] Running Wine PE mock-COM tests (engine/tests/fh6-narrow-sparse)"
    bash engine/tests/fh6-narrow-sparse/run.sh
fi

echo "ALL STRYX CHECKS PASSED."
