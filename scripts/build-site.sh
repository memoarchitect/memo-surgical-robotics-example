#!/usr/bin/env bash
# Build the site GitHub Pages serves for this repository, into _site/ (or the folder given):
#
#   index.html    links to the three below
#   surgical/     the surgical robotic system in MEMO Architect, read-only
#   robot-cell/   the robot cell family in MEMO Architect, read-only
#   viewer/       both models in the MEMO viewer
#
# Each is a folder of its own, so each can change without the others.
# MEMO_ARCHITECT is the memo-architect command to run; the default is the one on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."

out="${1:-_site}"
rm -rf "$out" && mkdir -p "$out" && out="$(cd "$out" && pwd)"
architect="${MEMO_ARCHITECT:-memo-architect}"
export MEMO_TOOLCHAIN_COMPILER=sysml-toolkit

(cd surgical-robotic-system && $architect build --standalone --output "$out/surgical")
(cd robot-cell-family && $architect build --standalone --output "$out/robot-cell")
$architect view --output "$out/viewer" surgical-robotic-system robot-cell-family
cp pages/index.html "$out/index.html"
