#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 Razman Zaidi
# Build AlphaWRT for the Skyworth GN630E: the pinned AlphaWRT tree (UPSTREAM)
# plus the GN630E board patches and config, laid over a throwaway copy.
#
#   ./build.sh                  full image
#   DRY_RUN=1 ./build.sh        prepare the tree in $WORK/src, skip the build
#   WORK=/Volumes/x ./build.sh  build elsewhere (needs a case-sensitive FS)
#   ALPHAWRT_LOCAL=~/src/alphawrt ./build.sh   use a local AlphaWRT checkout
#
# Images end up in $WORK/openwrt/bin/targets/airoha/en7523/.
set -eu

cat >&2 <<'BANNER'
AlphaWRT for the Skyworth GN630E: https://github.com/idiazraz/alphawrt-gn630e
Just want the firmware? Official images, tested on hardware: https://github.com/idiazraz/alphawrt-gn630e/releases
Building a fork? GPL-2.0 allows it. Keep the AlphaWRT name, credit and
notices, and share the source with any image you share (see AGENTS.md).
BANNER

HERE=$(cd "$(dirname "$0")" && pwd)
WORK=${WORK:-$HERE/.build}
. "$HERE/UPSTREAM"

# 1. the pinned AlphaWRT tree, cloned once
UP="$WORK/alphawrt"
if [ ! -d "$UP/.git" ]; then
	mkdir -p "$WORK"
	if [ -n "$ALPHAWRT_LOCAL" ] && git -C "$ALPHAWRT_LOCAL" cat-file -e "$ALPHAWRT_REF^{commit}" 2>/dev/null; then
		git clone -q --no-checkout "$ALPHAWRT_LOCAL" "$UP"
	else
		git clone -q --no-checkout "$ALPHAWRT_URL" "$UP"
	fi
fi
git -C "$UP" cat-file -e "$ALPHAWRT_REF^{commit}" 2>/dev/null ||
	git -C "$UP" fetch -q "$ALPHAWRT_URL" "$ALPHAWRT_REF"

# 2. a fresh copy to add the board to. It stays a git repo: AlphaWRT's
# build.sh dates each package from git log.
SRC="$WORK/src"
rm -rf "$SRC"
git clone -q --shared --no-checkout "$UP" "$SRC"
git -C "$SRC" checkout -q -B gn630e "$ALPHAWRT_REF"

# 3. board support: AlphaWRT's build.sh git-ams patches/*.patch in order,
# so ours are numbered after its own (09xx); config appended to the GN630V's
cp "$HERE"/patches/*.patch "$SRC/patches/"
{ printf '\n# ---- GN630E ----\n'; cat "$HERE/config"; } >> "$SRC/config/gn630v.config"

DATE=$(git -C "$HERE" log -1 --format=%cI 2>/dev/null || git -C "$SRC" log -1 --format=%cI)
git -C "$SRC" add -A
GIT_AUTHOR_DATE=$DATE GIT_COMMITTER_DATE=$DATE git -C "$SRC" \
	-c user.name=AlphaWRT -c user.email=build@alphawrt.invalid commit -q -m "GN630E board"

echo "tree ready: $SRC (AlphaWRT ${ALPHAWRT_REF%"${ALPHAWRT_REF#????????????}"} + GN630E)"
[ "${DRY_RUN:-0}" = 1 ] && exit 0

# 4. AlphaWRT's own build on that tree
exec sh "$SRC/build.sh" "$WORK/openwrt"
