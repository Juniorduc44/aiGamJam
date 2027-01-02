#!/usr/bin/env bash
# Private playtests only. Emit a verified path on stdout. No writes to the source repo.
set -euo pipefail
umask 077
blob="$2"
name="$3"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/dead-signal/$blob"
file="$cache/$name"
# The pinned zombieSurvival blobs use SHA-1 even in a SHA-256 workspace.
valid() { [[ -s "$1" ]] && [[ "$(git -C / hash-object --no-filters -- "$(realpath -- "$1")")" == "$blob" ]]; }
compact="$1/experiments/compact-prop_38.glb"
if [[ "$name" == glock.glb ]] && valid "$compact"; then echo "$compact"; exit 0; fi
local_model="$1/.local-assets/avigora.glb"
if [[ "$name" == glock.glb ]] && valid "$local_model"; then echo "$local_model"; exit 0; fi
if valid "$file"; then echo "$file"; exit 0; fi
mkdir -p "$cache"
tmp="$(mktemp -d "$cache/.load.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
repo="${ZOMBIE_SURVIVAL_DIR:-$1/../zombieSurvival}"
export GIT_TERMINAL_PROMPT=0 GIT_NO_LAZY_FETCH=1
if git -C "$repo" cat-file -e "$blob^{blob}" 2>/dev/null; then
    git -C "$repo" cat-file blob "$blob" >"$tmp/model"
elif [[ "${GLOCK_OFFLINE:-0}" != 1 ]]; then
    echo 'Looking for the original asset in your zombieSurvival GitHub repository (one-time local cache)...' >&2
    if command -v gh >/dev/null && command -v timeout >/dev/null; then
        GH_PROMPT_DISABLED=1 timeout 35 gh api --hostname github.com -H 'Accept: application/vnd.github.raw+json' "repos/Juniorduc44/zombieSurvival/git/blobs/$blob" >"$tmp/model" 2>/dev/null || true
    fi
    if ! valid "$tmp/model" && command -v timeout >/dev/null; then
        # Use the user's existing SSH access. Never prompt or accept unknown host keys.
        export GIT_SSH_COMMAND='ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=5'
        git init -q "$tmp/source"
        unset GIT_NO_LAZY_FETCH
        git -C "$tmp/source" remote add origin git@github.com:Juniorduc44/zombieSurvival.git
        git -C "$tmp/source" config remote.origin.promisor true
        git -C "$tmp/source" config remote.origin.partialclonefilter blob:none
        timeout 20 git -C "$tmp/source" fetch -q --depth=1 --no-tags --filter=blob:none origin bc58f7a544332142bdb88edf803b9b1bdd5d600c 2>/dev/null &&
            timeout 45 git -C "$tmp/source" cat-file blob "$blob" >"$tmp/model" 2>/dev/null || true
    fi
fi
valid "$tmp/model" || exit 1
mv -f -- "$tmp/model" "$file"
echo "$file"
