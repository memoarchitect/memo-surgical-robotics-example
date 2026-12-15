#!/usr/bin/env bash
# Build the static MEMO dashboard site for GitHub Pages into _site/ (or the folder given):
#
#   index.html                          MEMO-styled multi-model static dashboard
#   models/surgical-robotic-system/     Read-only Architect + static Query REPL
#   models/robot-cell-family/           Read-only Architect + static Query REPL
#   viewer/                             Unified companion book viewer for both models
#
# MEMO_ARCHITECT is the memo-architect command to run; the default is the one on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."

out="${1:-_site}"
rm -rf "$out" && mkdir -p "$out" && out="$(cd "$out" && pwd)"
architect="${MEMO_ARCHITECT:-memo-architect}"
export MEMO_TOOLCHAIN_COMPILER=sysml-toolkit

$architect site \
  --output "$out" \
  --title "MEMO Robotics Reference Models" \
  --subtitle "End-to-end surgical robotics and robot cell family models built with MEMO: read-only Architect, book viewer, and interactive SysML Query REPL." \
  --repo "https://github.com/memoarchitect/memo-surgical-robotics-example" \
  surgical-robotic-system robot-cell-family
