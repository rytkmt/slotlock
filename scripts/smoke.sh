#!/usr/bin/env bash
# slotlock バイナリのスモークテスト。
# 使い方: scripts/smoke.sh /path/to/slotlock
# 一時 DB を使うので、ユーザーの割り当てデータには触れない。
set -euo pipefail

BIN=${1:?usage: smoke.sh /path/to/slotlock}
BIN=$(cd "$(dirname "$BIN")" && pwd)/$(basename "$BIN")

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export SLOTLOCK_DB="$WORK/slotlock.db"

fail() { echo "FAIL: $*" >&2; exit 1; }
expect_eq() { [ "$1" = "$2" ] || fail "$3: expected '$2', got '$1'"; }

# help
"$BIN" help >/dev/null || fail "help"

# list（空）
"$BIN" list >/dev/null || fail "list (empty)"

# get は未割り当てなら何も出さず exit 1
if out=$("$BIN" get --scope s --key k1); then fail "get on unassigned should exit 1"; fi
expect_eq "$out" "" "get on unassigned prints nothing"

# acquire は --min 以上の番号を返し、同じ key には同じ番号を返す
n1=$("$BIN" acquire --scope s --key k1 --min 2 --max 4)
expect_eq "$n1" "2" "acquire first key"
expect_eq "$("$BIN" acquire --scope s --key k1 --min 2 --max 4)" "$n1" "acquire is stable"
expect_eq "$("$BIN" get --scope s --key k1)" "$n1" "get after acquire"

# 別 key には別番号
n2=$("$BIN" acquire --scope s --key k2 --min 2 --max 4)
[ "$n2" != "$n1" ] || fail "different keys must get different slots"

# run は SLOT_NUMBER を渡し、コマンドの終了コードを伝える
expect_eq "$("$BIN" run --scope s --key k1 --min 2 --max 4 -- bash -c 'echo $SLOT_NUMBER')" "$n1" "run SLOT_NUMBER"
set +e
"$BIN" run --scope s --key k1 --min 2 --max 4 -- bash -c 'exit 7'
rc=$?
set -e
expect_eq "$rc" "7" "run propagates exit code"

# 同じ (scope, key) の同時実行は 2 本目がエラーになる
"$BIN" run --scope s --key k1 --min 2 --max 4 -- sleep 3 &
bg=$!
sleep 1
if "$BIN" run --scope s --key k1 --min 2 --max 4 -- true 2>/dev/null; then
  kill "$bg" 2>/dev/null || true
  fail "concurrent run on same key should fail"
fi
wait "$bg" || true

# 枯渇（範囲 2..4 に 3 つ目まで、4 つ目の key は確保できない）
"$BIN" acquire --scope s --key k3 --min 2 --max 4 >/dev/null
if "$BIN" acquire --scope s --key k4 --min 2 --max 4 2>/dev/null; then
  fail "acquire should fail when exhausted"
fi

# list に出る
list_out=$("$BIN" list --scope s)
case "$list_out" in *k1*) ;; *) fail "list shows k1" ;; esac

# release / force-release
"$BIN" release --scope s --key k1 || fail "release"
if "$BIN" get --scope s --key k1 >/dev/null; then fail "get after release should exit 1"; fi
"$BIN" force-release --scope s --slot "$n2" || fail "force-release"
if "$BIN" get --scope s --key k2 >/dev/null; then fail "get after force-release should exit 1"; fi

echo "smoke OK ($("$BIN" help | head -1 | cut -c1-40))"
