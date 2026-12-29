#!/usr/bin/env bash
################################################################################
# Áp dụng toàn bộ thay đổi (patches/fantasy-manager-christmas-fixes.patch) lên
# bản upstream MỚI NHẤT của Fantasy Manager.
#
# Cách dùng:
#   ./apply_to_latest.sh [THU_MUC_DICH] [--test]
#
#   THU_MUC_DICH  Thư mục sẽ chứa bản game sau khi áp patch
#                 (mặc định: ./fantasy-manager-latest). Thư mục phải trống
#                 hoặc chưa tồn tại.
#   --test        Chạy test hợp đồng của bản vá sau khi áp xong
#                 (yêu cầu pytest: python3 -m pytest).
#
# Script tự tải bản upstream mới nhất từ GitHub, kiểm tra xem upstream đã đi
# xa hơn base của patch chưa (3421a17...), rồi áp patch theo thứ tự ưu tiên:
#   1) git apply --3way   (tự hợp nhất 3 chiều nếu upstream đã thay đổi)
#   2) git apply          (áp trực tiếp)
#   3) patch -p1          (dự phòng khi không có git apply phù hợp)
# Nếu cả 3 đều lỗi, các file .rej được giữ nguyên để xử lý tay theo hướng dẫn
# trong docs/APPLYING_CHANGES_VI.md.
################################################################################
set -euo pipefail

UPSTREAM_URL="https://github.com/Horologist1/fantasy-manager.git"
BASE_SHA="3421a17f44432a6c4337a65cf28814e0d6374643"  # base của patch hiện tại

DEST=""
RUN_TESTS=0
for arg in "$@"; do
    case "$arg" in
        --test) RUN_TESTS=1 ;;
        *) [ -z "$DEST" ] && DEST="$arg" || { echo "Tham số lạ: $arg"; exit 2; } ;;
    esac
done
[ -n "$DEST" ] || DEST="fantasy-manager-latest"

ROOT="$(cd "$(dirname "$0")" && pwd)"
PATCH="$ROOT/patches/fantasy-manager-christmas-fixes.patch"

say() { printf '%s\n' "$*"; }
die() { printf 'LỖI: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "Chưa cài git. Cài git rồi chạy lại (https://git-scm.com)."
[ -f "$PATCH" ] || die "Không thấy patch: $PATCH"

if [ -e "$DEST" ]; then
    if [ -n "$(ls -A "$DEST" 2>/dev/null)" ]; then
        die "Thư mục đích '$DEST' đã tồn tại và không trống. Chọn tên khác hoặc xóa thư mục đó trước."
    fi
    rmdir "$DEST"
fi

# Chuẩn hóa patch về LF: trên Windows (Git for Windows), file patch có thể đã bị
# checkout thành CRLF khiến git apply báo "patch does not apply" ở mọi file.
PATCH_LF="$(mktemp)"
trap 'rm -f "$PATCH_LF"' EXIT
tr -d '\r' < "$PATCH" > "$PATCH_LF"
PATCH="$PATCH_LF"

say "== Tải bản upstream mới nhất từ $UPSTREAM_URL =="
# autocrlf=false: cây làm việc giữ nguyên byte của blob (LF) để patch áp khớp 100%.
git clone --quiet -c core.autocrlf=false "$UPSTREAM_URL" "$DEST" || die "Clone thất bại (mạng?). Kiểm tra kết nối rồi chạy lại."
cd "$DEST"

HEAD_SHA="$(git rev-parse HEAD)"
say "Upstream mới nhất: ${HEAD_SHA}"
if [ "$HEAD_SHA" != "$BASE_SHA" ]; then
    say "LƯU Ý: upstream đã có commit mới hơn base của patch (${BASE_SHA})."
    say "Script sẽ thử áp dụng 3 chiều (3-way); nếu vẫn xung đột, hãy xem docs/APPLYING_CHANGES_VI.md."
fi

reset_tree() {
    git checkout -- . >/dev/null 2>&1 || true
    git clean -fd >/dev/null 2>&1 || true
}

APPLIED=""
if git apply --3way "$PATCH" 2>/dev/null; then
    APPLIED="git apply --3way"
else
    reset_tree
    if git apply "$PATCH" 2>/dev/null; then
        APPLIED="git apply"
    else
        reset_tree
        if command -v patch >/dev/null 2>&1 && patch -p1 --batch --silent < "$PATCH" 2>/dev/null; then
            APPLIED="patch -p1"
        fi
    fi
fi

if [ -z "$APPLIED" ]; then
    say ""
    say "CHƯA áp được patch tự động (upstream đã thay đổi ở vùng patch chạm tới)."
    say "Các file .rej trong thư mục đích đánh dấu đúng chỗ xung đột."
    say "Cách xử lý tay: mở docs/APPLYING_CHANGES_VI.md, mục 'Khi upstream ra bản mới hơn'."
    exit 1
fi
say "Đã áp patch bằng: $APPLIED"

# Safe Mode launcher cần CRLF trên Windows khi được copy nguyên trạng qua git.
if [ -f Fantasy_Manager_Safe_Mode.cmd ] && command -v python3 >/dev/null 2>&1; then
    python3 - <<'PY'
data = open("Fantasy_Manager_Safe_Mode.cmd", "rb").read().replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
open("Fantasy_Manager_Safe_Mode.cmd", "wb").write(data)
PY
fi

CHANGED="$(git status --porcelain | wc -l | tr -d ' ')"
say "Số file thay đổi/thêm mới so với upstream gốc: $CHANGED"

if [ "$RUN_TESTS" = "1" ]; then
    say "== Chạy test hợp đồng của bản vá =="
    if python3 -c "import pytest" >/dev/null 2>&1; then
        python3 -m pytest -q tests/test_christmas_update_contracts.py || die "Test thất bại — xem output phía trên."
        say "Test bản vá: ĐẠT."
    else
        say "Bỏ qua test: chưa cài pytest (pip install pytest), hoặc dùng venv riêng."
    fi
fi

say ""
say "HOÀN TẤT. Bản game đã áp thay đổi nằm ở: $DEST"
say "Lưu ý: thư mục game/ trong clone không chứa art (game/images/ bị gitignore ở upstream)."
say "Muốn chơi ngay: chép thư mục images/ + các file .rpyc từ bản cài sẵn (itch.io) đè vào,"
say "hoặc chạy bản build chính thức rồi thay các file .rpy/.json theo thư mục này."
