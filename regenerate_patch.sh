#!/usr/bin/env bash
################################################################################
# Tạo lại patches/fantasy-manager-christmas-fixes.patch từ hai cây thư mục:
# cây upstream GỐC (sạch, tại base hiện tại) và cây ĐÃ ÁP thay đổi.
#
# Cách dùng (dành cho maintainer khi upstream ra bản mới):
#   ./regenerate_patch.sh PRISTINE_DIR PATCHED_DIR [OUTPUT_PATCH]
#
#   PRISTINE_DIR  Thư mục chứa upstream gốc ở base mới (không lấy thư mục .git
#                 trong repo này; nên lấy từ clone/tarball của upstream).
#   PATCHED_DIR   Thư mục chứa upstream + toàn bộ thay đổi của ta
#                 (thường là thư mục do apply_to_latest.sh tạo ra, sau khi đã
#                 xử lý xung đột nếu có).
#   OUTPUT_PATCH  Mặc định: ./patches/fantasy-manager-christmas-fixes.patch
#
# Sau khi tạo patch mới:
#   1) Chạy thử apply lên một bản upstream tươi của base mới.
#   2) Chạy pytest (ít nhất tests/test_christmas_update_contracts.py).
#   3) Cập nhật BASE_SHA trong apply_to_latest.sh / apply_to_latest.ps1
#      thành SHA của base mới.
#   4) Commit patch mới vào repo này.
#
# Biến môi trường EXCLUDE (danh sách file cách nhau bởi dấu cách, mặc định
# "README.md docs/FANTASY_MANAGER_RESEARCH_VI.md") sẽ bị loại khỏi phía đã
# patched vì đó là file riêng của repo này, không thuộc bản vá game.
################################################################################
set -euo pipefail

PRISTINE="${1:-}"
PATCHED="${2:-}"
[ -n "$PRISTINE" ] && [ -n "$PATCHED" ] || {
    echo "Thiếu tham số. Cách dùng: $0 PRISTINE_DIR PATCHED_DIR [OUTPUT_PATCH]" >&2
    exit 2
}
OUT="${3:-patches/fantasy-manager-christmas-fixes.patch}"
EXCLUDE="${EXCLUDE:-README.md docs/FANTASY_MANAGER_RESEARCH_VI.md}"

command -v git >/dev/null 2>&1 || { echo "LỖI: chưa cài git." >&2; exit 1; }
[ -d "$PRISTINE" ] || { echo "LỖI: không thấy PRISTINE_DIR: $PRISTINE" >&2; exit 1; }
[ -d "$PATCHED" ] || { echo "LỖI: không thấy PATCHED_DIR: $PATCHED" >&2; exit 1; }

# Chuẩn hóa đường dẫn tuyệt đối để không phụ thuộc thư mục hiện tại làm việc.
PRISTINE="$(cd "$PRISTINE" && pwd)"
PATCHED="$(cd "$PATCHED" && pwd)"
case "$OUT" in
    /*) ;;
    *) OUT="$(pwd)/$OUT" ;;
esac

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# 1) Dựng repo tạm với cây pristine làm commit gốc.
(cd "$PRISTINE" && tar --exclude='./.git' -cf - .) | tar -xf - -C "$WORK"
cd "$WORK"
git init -q
# Giu blob nguyen byte (ke ca tren Windows) de patch sinh ra khop blob upstream.
git config core.autocrlf false
git add -A
git -c user.name="base" -c user.email="base@local" \
    commit -qm "Upstream pristine base for patch generation"

# 2) Phủ cây đã patched lên, loại file riêng của repo này.
(cd "$PATCHED" && tar --exclude='./.git' -cf - .) | tar -xf - -C "$WORK"
for f in $EXCLUDE; do rm -f "$f"; done

# 3) Sinh patch (docs/ bị .gitignore của upstream chặn nên force-add riêng).
git add -A
git add -f docs/CHRISTMAS_FIXES_2026-12-29.md 2>/dev/null || true
git -c user.name="Arena Agent" -c user.email="agent@arena.invalid" commit -qm \
    "fix: recruitment sentinel crash, log-spam gates, Christmas features

Changes on top of the current upstream base. See
docs/CHRISTMAS_FIXES_2026-12-29.md in the khobaucam/fm repo."

mkdir -p "$(dirname "$OUT")"
git format-patch -1 --stdout > "$OUT"
echo "Đã tạo: $OUT"
git diff --stat HEAD~1 HEAD | tail -n 2
