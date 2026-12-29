# fm — Fantasy Manager research

Repo này chứa tài liệu nghiên cứu tiếng Việt về game **Fantasy Manager**
(Ren'Py management sim của `clockwork_horologist` / `Horologist1`), được tổng
hợp từ Field Guide, Devkit, trang itch.io và toàn bộ tài liệu trong GitHub
upstream.

**Đọc ngay:** [docs/FANTASY_MANAGER_RESEARCH_VI.md](docs/FANTASY_MANAGER_RESEARCH_VI.md)

Báo cáo gồm: cách chơi & toàn bộ công thức (daily loop, workers, buildings,
jobs, traits, items, interactions, events, Governor, 16 objective), quy tắc
hình ảnh, hệ thống mods (character pack / JSON override / manual PC pack +
importer trong game), Devkit web 0.2, modding JSON thủ công, monthly
conditions, ghi chú phát triển Ren'Py & save system, lịch sử devlog/editorial
pass, các audit nội bộ, và mục cảnh báo tài liệu cũ/mâu thuẫn cần tránh.

> Đây là tài liệu nghiên cứu không chính thức. Game, code và art thuộc về tác
> giả gốc — xem nguồn tại https://github.com/Horologist1/fantasy-manager và tải
> game tại https://clockwork-horologist.itch.io/fantasy-manager.

## Christmas fixes (29/12/2026)

Từ log + traceback thật của bản 0.9.6.2 và thông báo Christmas của tác giả,
repo đã sửa crash recruitment (`.get()` trên bool khi ESC đóng màn hình),
gác cổng toàn bộ log spam, và hiện thực hóa các tính năng mới: Personal
Time, daily autosave 2 recovery slots, Batch Assign cho Academy/Arena kèm
preview ghế, estimated success trên job card, training Sex/Special cặp
FF/MM, Safe Mode Windows, ngưỡng Lanista corruption mới, nút −/+ Adjust
Comfort, và worker mới Snowdrop. Chi tiết: [docs/CHRISTMAS_FIXES_2026-12-29.md](docs/CHRISTMAS_FIXES_2026-12-29.md)

## Áp dụng thay đổi vào phiên bản mới nhất

Toàn bộ thay đổi nằm trong `patches/fantasy-manager-christmas-fixes.patch` (30 file).
Chạy một lệnh để tải upstream mới nhất và áp patch:

- Windows: `powershell -ExecutionPolicy Bypass -File .\apply_to_latest.ps1 -Test`
- Linux/macOS: `./apply_to_latest.sh ./fantasy-manager-latest --test`

Hướng dẫn đầy đủ (áp thủ công, cách chuyển nền khi upstream ra bản mới, xử lý xung đột):
[docs/APPLYING_CHANGES_VI.md](docs/APPLYING_CHANGES_VI.md)

**Đã cài game trên Windows (itch.io)?** Double-click `APPLY_CHRISTMAS_FIXES.cmd`
để áp thẳng vào bản copy để thử (folder gốc giữ nguyên; log quá trình ở `apply_log.txt`, xem lỗi bằng `XEM_LOG.cmd`).
Hướng dẫn ngắn: [HUONG_DAN_AP_VAO_GAME_DA_CAI.txt](HUONG_DAN_AP_VAO_GAME_DA_CAI.txt)
