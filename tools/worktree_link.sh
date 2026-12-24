#!/usr/bin/env bash
set -euo pipefail

MAIN_REPO="/home/erlend/Projects/fzero-gx-decomp"

ln -sfn "${MAIN_REPO}/orig" orig
ln -sfn "${MAIN_REPO}/build" build
ln -sfn "${MAIN_REPO}/build.ninja" build.ninja
echo "Linked orig/, build/, and build.ninja -> ${MAIN_REPO}"
