#!/usr/bin/env bash
# Shared helpers for AWS capability probes.
# All probes run against the LOCAL EMULATOR only.
# Real AWS is never called. Safety guard is in place: if anyone adds
# real-AWS code later, it must pass -Target real and use ms-test- prefixed names.

set -uo pipefail

PROFILE="${PROFILE:-emulator}"
REGION="${REGION:-us-east-1}"

# ---- safety guard: refuse non-emulator targets ----
require_emulator() {
    if [ "$PROFILE" != "emulator" ]; then
        echo "REFUSED: only the 'emulator' profile is allowed in this project. Got: $PROFILE" >&2
        echo "This project does not touch real AWS. See README." >&2
        exit 2
    fi
}

# ---- unique resource name with ms-test- prefix ----
name() {
    local svc="$1"
    local suffix="${2:-$(date +%s)}"
    echo "ms-test-${svc}-${suffix}"
}

# ---- run a probe step: prints PASS / FAIL, keeps exit code out ----
run_probe() {
    local label="$1"; shift
    local out rc
    out=$("$@" 2>&1); rc=$?
    if [ $rc -eq 0 ]; then
        echo "  PASS  $label"
        echo "$out" | sed 's/^/        /'
    else
        echo "  FAIL  $label"
        echo "$out" | sed 's/^/        /'
    fi
    return $rc
}

# ---- call aws CLI against the emulator ----
aws_em() {
    aws --profile "$PROFILE" --region "$REGION" "$@"
}
