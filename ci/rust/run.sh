#!/usr/bin/env bash
# Rust gate. Kept in one script so local and hosted validation cannot
# quietly drift apart: the ci-rust job in .github/workflows/ci.yml runs
# this file, and so can you. `make test-rs` is the fast inner loop; this
# is the full gate.
#
# Every dependency comes from crates.io, at the version rs/Cargo.lock
# records: the engine (`tabnas-parser`), the BNF-dialect compilers behind
# the `dialects` feature and the fleet grammars behind `fleet`. No
# checkout beside this one is read. The crate is built and tested against
# what a consumer of it gets.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)

cd "$ROOT/rs"

# Run through the MSRV toolchain when one is available. The workflow
# installs it explicitly, but a contributor running this script gets
# whatever `cargo` is on their PATH -- and a newer toolchain accepts code
# and formatting that the MSRV rejects, so the "local and hosted cannot
# drift" claim this script exists for would hold everywhere except the
# compiler version. Loud rather than silent when the toolchain is absent,
# because a quiet fallback is the drift.
#
# `rustup` treats `1.85` and `1.85.1` as DISTINCT versioned channels, so
# the full name of the toolchain that matched is what cargo is run
# through: `cargo +1.85` on a machine carrying only `1.85.1-…` resolves
# the absent `1.85` channel and tries to download it.
MSRV=$(awk -F'"' '/^rust-version = /{print $2; exit}' Cargo.toml)
CARGO=(cargo)
if [[ -n "$MSRV" ]]; then
  MSRV_RE=$(printf '%s' "$MSRV" | sed 's/\./\\./g')
  TOOLCHAIN=""
  if command -v rustup >/dev/null 2>&1; then
    # `|| true` because no match is the normal case this block exists to
    # handle: `grep` exits 1 on no match, `pipefail` makes that the
    # pipeline's status, and `set -e` would end the script silently.
    TOOLCHAIN=$(rustup toolchain list 2>/dev/null \
      | awk '{print $1}' \
      | grep -E "^${MSRV_RE}([.-]|$)" \
      | head -n 1) || true
  fi
  if [[ -n "$TOOLCHAIN" ]]; then
    CARGO=(cargo "+$TOOLCHAIN")
  else
    echo "warning: MSRV $MSRV is not installed; running on $(rustc --version 2>/dev/null)" >&2
    echo "         install it with: rustup toolchain install $MSRV" >&2
    echo "         a newer toolchain can accept what $MSRV rejects" >&2
  fi
fi

# `--locked` on every command that resolves. The committed rs/Cargo.lock is
# the resolution this gate tests, and cargo refuses to run where it would
# have to change it: a version bump, or a dependency added, removed or
# moved, without its lock fails here rather than passing on a lock the
# runner rewrote. Moving a dependency to a newer release is a commit of
# rs/Cargo.toml and rs/Cargo.lock together, never a side effect of a run.
#
# Every phase below is a transient task, and AGENTS.md wants a line from
# one at least every 30 seconds: a cold runner can spend longer than that
# inside one cargo phase compiling a single target with nothing printed,
# and silence reads as a hang. `phase` names the step, runs it, and keeps a
# heartbeat beside it until it ends; the phase's own output still flows.
phase() {
  local label=$1
  shift
  echo "gate: $label"
  (
    elapsed=0
    while sleep 30; do
      elapsed=$((elapsed + 30))
      echo "gate: $label ... still running (${elapsed}s)"
    done
  ) &
  local heartbeat=$!
  local rc=0
  "$@" || rc=$?
  kill "$heartbeat" 2>/dev/null || true
  wait "$heartbeat" 2>/dev/null || true
  return "$rc"
}

phase fmt "${CARGO[@]}" fmt --check
phase build "${CARGO[@]}" build --locked --all-targets
phase test "${CARGO[@]}" test --locked --all-targets
# `--all-targets` does NOT include doctests -- cargo documents the selector
# as "Test all targets (does not include doctests)" -- so a broken example
# in the crate docs (the README's fences run as doctests) passes a gate
# that only runs it.
phase "doc tests" "${CARGO[@]}" test --locked --doc
phase clippy "${CARGO[@]}" clippy --locked --all-targets --all-features -- -D warnings

# A broken or ambiguous intra-doc link is a rustdoc WARNING, and no arm
# above runs rustdoc over the crate docs. `-D warnings` through
# RUSTDOCFLAGS turns that into a failure; `--no-deps` keeps it about this
# crate rather than the engine.
phase rustdoc env RUSTDOCFLAGS="-D warnings" "${CARGO[@]}" doc --locked --no-deps
