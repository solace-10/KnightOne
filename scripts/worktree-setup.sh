#!/usr/bin/env bash
# Idempotent per-checkout setup for web builds. Native builds don't need it: CMake fetches their
# dependencies into pandora/ext by itself.
#
# Run from anywhere inside a checkout:
#   ./scripts/worktree-setup.sh
#
# Creates only what's missing, copying gitignored prerequisites from Pedro's Knight-One checkout at
# ~/dev/KnightOne, which it never modifies. Safe to re-run at any time.
set -euo pipefail

MAIN_CHECKOUT="${KNIGHTONE_MAIN_CHECKOUT:-$HOME/dev/KnightOne}"

cd "$(git rev-parse --show-toplevel)"

log() { echo "[worktree-setup] $*"; }

# --- 1. emsdk (the web toolchain, gitignored) --------------------------------
# Copied, never symlinked, and not the rest of pandora/ext: FetchContent deletes and re-clones its
# dependencies the first time a build directory is configured, which through a symlink would wipe
# them for every other checkout. On btrfs the copy shares its blocks with the original.
if [ -L pandora/ext ]; then
    log "removing the pandora/ext symlink left by an older version of this script"
    rm pandora/ext
fi
mkdir -p pandora/ext
if [ ! -e pandora/ext/emsdk ]; then
    if [ -e "$MAIN_CHECKOUT/pandora/ext/emsdk" ]; then
        log "copying pandora/ext/emsdk from $MAIN_CHECKOUT"
        cp -a --reflink=auto "$MAIN_CHECKOUT/pandora/ext/emsdk" pandora/ext/emsdk
    else
        log "WARNING: $MAIN_CHECKOUT/pandora/ext/emsdk not found; web builds need pandora/scripts/setup_emscripten.sh"
    fi
fi

# --- 2. .env (FORGE_AUTH_KEY_SECRET, gitignored) ------------------------------
if [ ! -f .env ]; then
    if [ -f "$MAIN_CHECKOUT/.env" ]; then
        log "copying .env from $MAIN_CHECKOUT"
        cp "$MAIN_CHECKOUT/.env" .env
    else
        log "WARNING: $MAIN_CHECKOUT/.env not found; forge upload will fail"
    fi
fi

log "done"
