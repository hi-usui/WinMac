#!/bin/sh
set -eu
cd "$(dirname "$0")/../../.."
work=$(mktemp -d)
trap 'rm -f "$work/test"; rmdir "$work"' EXIT
clang -arch x86_64 -mmacosx-version-min=15.0 -fobjc-arc -Wall -Wextra -Werror \
    tools/metal/bridge/test-mod-ui.m -framework Metal -framework AppKit -framework QuartzCore -o "$work/test"
WINMAC_HDR=0 "$work/test" "$@"
WINMAC_HDR=1 "$work/test" --hdr
if [ -n "${WINMAC_TEST_BRIDGE:-}" ]; then
    abi=$(awk '/^#define ABI / { print $3; exit }' tools/macos/metal-bridge.sh)
    WINMAC_HDR=0 "$work/test" --bridge "$WINMAC_TEST_BRIDGE" "$abi"
fi
