# Áp dụng toàn bộ thay đổi vào phiên bản Fantasy Manager mới nhất

Repo này chứa một **bản vá hoàn chỉnh** (sửa crash + log spam + toàn bộ tính năng
Christmas) trên nền game mã nguồn mở **Fantasy Manager** của Horologist
(`Horologist1/fantasy-manager`). Tài liệu này hướng dẫn cách mang bản vá đó áp lên
**bản upstream mới nhất** vào bất cứ lúc nào — tự động hay thủ công.

## Thành phần

| File | Vai trò |
|---|---|
| `patches/fantasy-manager-christmas-fixes.patch` | Toàn bộ thay đổi dưới dạng patch (30 file: code `.rpy`, dữ liệu JSON, test, launcher Safe Mode, tài liệu). Tạo trên nền upstream `3421a17f44432a6c4337a65cf28814e0d6374643` (06/10/2026). |
| `apply_to_latest.sh` | Script Linux/macOS: tải upstream mới nhất → áp patch → (tùy chọn) chạy test. |
| `apply_to_latest.ps1` | Script Windows/PowerShell tương đương. |
| `apply_to_installed_game.ps1` + `APPLY_CHRISTMAS_FIXES.cmd` | Áp thẳng vào bản game đã cài trên Windows (kèm sao lưu + hoàn nguyên). |
| `regenerate_patch.sh` | Dành cho maintainer: tạo lại patch sau khi upstream ra bản mới và đã chuyển các thay đổi sang nền mới. |

Chi tiết nội dung bản vá xem [CHRISTMAS_FIXES_2026-12-29.md](CHRISTMAS_FIXES_2026-12-29.md).

## Cách 1 — Chạy tự động (khuyên dùng)

**Windows:**

```powershell
powershell -ExecutionPolicy Bypass -File .\apply_to_latest.ps1 -Test
```

**Linux / macOS:**

```bash
./apply_to_latest.sh ./fantasy-manager-latest --test
```

Script sẽ:

1. Clone upstream mới nhất từ GitHub về thư mục đích (mặc định `./fantasy-manager-latest`,
   phải trống/chưa tồn tại).
2. Cảnh báo nếu upstream đã đi xa hơn base `3421a17…` của patch.
3. Áp patch theo thứ tự ưu tiên: `git apply --3way` (tự hợp nhất 3 chiều khi upstream
   đã thay đổi) → `git apply` → `patch -p1`. Nếu thất bại, giữ lại file `.rej` đánh dấu
   chỗ xung đột và hướng dẫn xử lý ở mục dưới.
4. Chuẩn hóa xuống dòng CRLF cho `Fantasy_Manager_Safe_Mode.cmd`.
5. Với `--test`/`-Test`: chạy `tests/test_christmas_update_contracts.py`
   (cần `pytest`, ví dụ `pip install pytest` trong venv).

## Cách 3 — Áp trực tiếp vào bản đã cài trên Windows (itch.io)

Dành cho người đã cài sẵn `Fantasy_Manager-0.9.6.2-pc` mà không muốn build lại game:

1. Double-click **`APPLY_CHRISTMAS_FIXES.cmd`** trong thư mục repo này
   (hoặc chạy tay: `powershell -ExecutionPolicy Bypass -File .\apply_to_installed_game.ps1`).
2. Script tự tìm thư mục game đã cài (chưa thấy thì hỏi đường dẫn), tự lấy cây đã
   áp patch (thư mục `fantasy-manager-latest` nếu có, không thì tự clone upstream +
   áp patch), **sao lưu toàn bộ file gốc** vào
   `<GameDir>\_christmas_fixes_backup\<ngày-giờ>\`, chép đè 26 file thuộc game
   (18 `.rpy` + 7 JSON + `Fantasy_Manager_Safe_Mode.cmd` cạnh exe), xóa `.rpyc` cũ
   tương ứng và `game\cache` để Ren'Py biên dịch lại.
3. Mở game trong thư mục copy để chơi thử. Muốn làm lại từ đầu: xóa thư mục copy,
   chép lại từ folder gốc, chạy lại `.cmd` (không cần file restore riêng).
   Toàn bộ quá trình áp được ghi vào `apply_log.txt` cạnh script; mở song song với
   `log.txt`/`traceback.txt` của game bằng `XEM_LOG.cmd`.

Hướng dẫn ngắn gọn cho người dùng cuối: `HUONG_DAN_AP_VAO_GAME_DA_CAI.txt` ở gốc repo.
Lưu ý: cách này cần bản cài còn giữ file `.rpy` (mặc định của bản itch); nếu bản build
chỉ có `.rpyc`, script dừng lại và báo rõ — khi đó phải build từ source bằng Ren'Py SDK.

## Sau khi áp xong — chơi thế nào

Clone từ GitHub **không chứa art** (`game/images/` bị `.gitignore` ở upstream) và
không có file `.rpyc` đã biên dịch. Muốn chơi ngay trên thư mục vừa tạo:

- Chép thư mục `images/` (và nếu có, `game/cache`) từ bản cài sẵn tải ở
  https://clockwork-horologist.itch.io/fantasy-manager đè vào, **hoặc**
- Mở thư mục bằng Ren'Py SDK / launcher để tự biên dịch lại, **hoặc**
- Giữ bản build chính thức đang chơi, chỉ thay các file `.rpy`/`.json` theo thư mục mới tạo.

Đừng quên: `Fantasy_Manager_Safe_Mode.cmd` cần nằm **cạnh file exe** của game
(đặt trong thư mục build chính thức) nếu muốn dùng Safe Mode.

## Cách 2 — Áp thủ công

```bash
# Trên Windows thêm -c core.autocrlf=false để cây làm việc giữ nguyên LF như blob gốc
# (mặc định autocrlf=true của Git for Windows đổi file thành CRLF và patch sẽ không khớp):
git clone -c core.autocrlf=false https://github.com/Horologist1/fantasy-manager.git
cd fantasy-manager
git apply ../patches/fantasy-manager-christmas-fixes.patch
# Nếu lỗi do upstream đã thay đổi vùng code liên quan:
git apply --3way ../patches/fantasy-manager-christmas-fixes.patch
# hoặc cuối cùng:
patch -p1 < ../patches/fantasy-manager-christmas-fixes.patch
```

Kiểm tra kết quả: `git status` (khoảng 30 file thay đổi/thêm mới), rồi chạy test:

```bash
python3 -m pytest -q tests/test_christmas_update_contracts.py
```

## Khi upstream ra bản mới hơn base `3421a17…`

Đây là trường hợp script đã chuẩn bị sẵn. `git apply --3way` dùng blob gốc trong
lịch sử clone để hợp nhất; thường patch áp được ngay nếu upstream sửa ở chỗ khác.
Chỉ khi upstream **sửa đúng vùng code bản vá đã chạm** mới sinh xung đột (file `.rej`).

Các vùng hay đụng chạm nhất, theo thứ tự dễ xung đột:

1. `game/scripts/script.rpy` — hàm `evaluate_condition` (helper log cục bộ,
   flag-not-set im lặng) và `initialize_calendar` (bỏ log "kept store"). Lưu ý:
   helper log **phải nằm trong thân hàm** — có test trích xuất nguyên hàm này.
2. `game/scripts/core/screens.rpy` — `job_selection` (dòng Estimated Success trên
   card), màn hình `adjust_comfort` (nút −/+), `report_details` (video fallback),
   màn hình load (nút Daily Autosave → `FilePage(7)`).
3. `game/scripts/core/gameplay_improvements.rpy` + `gameplay_improvements_ui.rpy` —
   batch picker (Academy/Arena + preview ghế).
4. `game/scripts/events/recruitment_flow.rpy`, `recruitment_functions.rpy`,
   `game/scripts/config.rpy` — guard sentinel bool.
5. `game/scripts/save_snapshot.rpy` + `main_flow.rpy` (`label next_day`,
   `day_transition`) — autosave + Personal Time.
6. `game/scripts/lanista/lanista_complete.rpy` (`lanista_corruption_tier`),
   `game/scripts/yvara/yvara_complete.rpy` (stage gates),
   `game/scripts/events/event_visuals.rpy` (log gates),
   `game/scripts/events/events_logic.rpy`, `worker_interactions.rpy`,
   `tutorial_system.rpy` (journal hint).
7. Dữ liệu: `game/data/workers/*_sfw/nsfw_unique.json` (Snowdrop),
   `game/data/events/recruit/event_recruit_unique_workers.json`,
   `events_character_arcs_sfw.json`, `events_special.json`,
   `interactions_training.json` (FF/MM), `game/data/personal_time_scenes.json` (mới),
   `tests/fixtures/event_arc_reviews.json` (thêm 2 transition của Snowdrop +
   tăng số lượng catalogue trong `test_event_presentation_contracts.py` từ 48 lên 50).

**Quy trình chuyển nền (maintainer):**

1. Lấy upstream mới nhất làm nền sạch (pristine), ví dụ clone về `/tmp/upstream-moi`.
2. Chạy `apply_to_latest.sh` ra thư mục tạm; nếu có `.rej`, mở từng file `.rej`,
   ghép tay theo nguyên tắc **giữ logic của bản vá**, chỉ lấy cấu trúc mới nếu
   upstream đã đổi cách tổ chức code.
3. Chạy toàn bộ test: `python3 -m pytest -q`
   (biết trước: 3 test đo font trong `test_font_floor_and_item_names.py` có thể fail
   tùy môi trường — kiểm tra bằng cách chạy trên nền pristine để đối chiếu).
4. Nếu test catalogue/bảo vệ snapshot fail vì thêm worker/event/`default` mới:
   cập nhật `tests/fixtures/event_arc_reviews.json` + con số catalogue,
   thêm field mới vào `_SNAPSHOT_PROGRESS_DEFAULTS` trong `save_snapshot.rpy`.
5. Tạo lại patch:
   `./regenerate_patch.sh /tmp/upstream-moi ./fantasy-manager-latest`
   (mặc định loại trừ `README.md` và `docs/FANTASY_MANAGER_RESEARCH_VI.md` — file
   riêng của repo này; đặt biến `EXCLUDE` nếu muốn đổi).
6. Cập nhật `BASE_SHA` ở đầu `apply_to_latest.sh` và `apply_to_latest.ps1` thành
   SHA của nền mới, áp thử patch mới lên bản upstream tươi một lần nữa, commit.

## Đã kiểm chứng lúc thiết lập (29/12/2026)

- Patch sinh từ diff upstream `3421a17` ↔ cây đã patched; áp lên thư mục upstream
  tươi bằng `git apply` cho cây giống hệt 100% (trừ xuống dòng CRLF của
  `Fantasy_Manager_Safe_Mode.cmd` trên Windows).
- Chạy `apply_to_latest.sh` thật (clone từ GitHub, `--3way`) thành công;
  16/16 test hợp đồng của bản vá đạt; toàn bộ suite trên cây đã áp: 631 passed
  (3 test font fail y hệt nền pristine trong sandbox này).
- `regenerate_patch.sh` đã chạy thử và tạo lại patch áp được, cây kết quả giống hệt.

## Giới hạn cần biết

- Patch neo theo ngữ cảnh dòng xung quanh chỗ sửa. Nếu tác giả viết lại đúng các
  vùng đó ở bản mới, không script nào tự hợp nhất thay được — khi ấy áp tay theo
  `.rej` rồi chạy lại bước 4–6 ở trên là đủ, không cần làm lại từ đầu.
- Art của Snowdrop và ảnh training FF/MM không nằm trong repo (upstream cũng
  gitignore `game/images/`); game sẽ dùng ảnh fallback cho tới khi bản build
  chính thức bổ sung art. Đây là hành vi có sẵn của engine, không phải lỗi patch.
- Personal Time hiện có pool scene khởi đầu (1 cảnh × 16 unique + 8 cảnh chung).
  Muốn đủ như thông báo của tác giả (13 cảnh/unique, pool chung 42), chỉ cần bổ
  sung text vào `game/data/personal_time_scenes.json` — không sửa code.
