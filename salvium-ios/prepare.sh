#!/usr/bin/env bash
# prepare.sh <empty work dir> : salvium/monero_c with Salvium v1.1.3c and the patches in patches/.
# Stops unless the sources are byte-for-byte the expected ones.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$1"; cd "$1"
[ -e monero_c ] && { echo "exists: $PWD/monero_c" >&2; exit 1; }

MONERO_C=a63d46b74447cef2d8baa94adbd288cd9f41a2a7
SALVIUM_TAG=v1.1.3c
SALVIUM_COMMIT=9aece4900
G() { git -c user.name=build -c user.email=build@localhost -c advice.detachedHead=false -c core.autocrlf=false "$@"; }
# the same "hash  path" lines on both systems
if [ "$(uname)" = Darwin ]; then HASH=(shasum -a 256); else HASH=(sha256sum); fi

G clone -q https://github.com/salvium/monero_c.git
G -C monero_c checkout -q "$MONERO_C"
cd monero_c
rm -rf salvium
G clone -q https://github.com/salvium/salvium.git salvium
G -C salvium checkout -q "$SALVIUM_TAG"
case "$(git -C salvium rev-parse HEAD)" in
  "$SALVIUM_COMMIT"*) ;;
  *) echo "tag $SALVIUM_TAG is not commit $SALVIUM_COMMIT" >&2; exit 1 ;;
esac
G -C salvium am -q --whitespace=nowarn "$here"/patches/monero_c/*.patch
G -C salvium submodule update --init --recursive --force -q
touch salvium/.patch-applied
G apply --ignore-whitespace "$here/patches/wrapper-find-boost.patch"
G apply "$here/patches/fix-av.patch"

# the whole prepared tree, before the wallet patches
find . -type f -not -path '*/.git/*' -not -path './contrib/depends/sources/*' -not -path '*/__pycache__/*' -print0 \
  | LC_ALL=C sort -z | xargs -0 "${HASH[@]}" > ../prepared-tree.list
tree="$("${HASH[@]}" ../prepared-tree.list | cut -d' ' -f1)"
echo "prepared tree: $(wc -l < ../prepared-tree.list | tr -d ' ') files, $tree"
[ "$tree" = "$(cat "$here/expected-prepared-tree.sha256")" ] || { echo "the prepared tree is not the expected one (see prepared-tree.list)" >&2; exit 1; }

for p in "$here"/patches/wallet/*.patch; do
  patch -p1 -F0 -s --no-backup-if-mismatch < "$p"
  echo "applied $(basename "$p")"
done
"${HASH[@]}" -c "$here/expected-patched-files.sha256"
echo "PREPARED $PWD"
