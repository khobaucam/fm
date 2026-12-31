# Việc tồn đọng — ghi nhận để làm sau (chờ người dùng nhắn "go")

Trạng thái tại `6e52b32` (29/12/2026). Các mục dưới đây **chưa triển khai**;
chỉ bắt đầu khi người dùng xác nhận "go".

## 1. Daily Autosave: giao diện mới + ngữ nghĩa slot cố định (chỉ màn Load)

Bối cảnh đã thống nhất với người dùng:

- Bỏ nút "Daily Autosave" cũ bên trái (`load()` trong `screens.rpy`, xpos 458
  ypos 262) và bỏ số "7" khỏi ô chỉ thị trang thừa (xpos 915). Mặc định chỉ
  có 6 trang; khóa trang nội bộ "7" vẫn dùng để lưu trữ (người dùng không
  thấy), dữ liệu autosave cũ đọc thẳng.
- Nút **"Daily Autosave"** mới: nửa phải màn hình, ngang hàng số trang
  (`y=204`, canh cột phải ~`x=1055`), cao 48px như nút trang, **luôn hiển
  thị**. Style như nút trang: thường chữ nâu đậm trên nền tan; khi đang mở
  autosave thì khung nâu đậm chữ kem (giống ô trang hiện tại). Action
  `FilePage(7)`.
- Giao diện autosave: **2 slot ngang hàng, căn giữa** — trái là slot 1 với
  tiêu đề **"Start of the Day"** ở trên; phải là slot 2 với tiêu đề
  **"End of the Day"** ở trên. Giữ kích thước slot 393×207 và nút Delete.
  Hàng số trang 1–6 vẫn hiện để quay lại. Không đụng màn Save.
- Ngữ nghĩa slot (thay xoay vòng cũ): slot 1 ghi tại `next_day` trước khi
  ngày chạy (`fm_daily_autosave` trong `save_snapshot.rpy`); slot 2 ghi cuối
  quá trình xử lý ngày (sau `daily_report` + `run_start_of_day_automation`,
  ngay trước khi về tavern) ở cả 3 nhánh của `next_day` trong
  `main_flow.rpy`. Xóa biến xoay vòng `fm_autosave_next_slot`.
- Đánh đổi đã biết: 2 lần lưu đầy đủ/ngày thay vì 1 như hiện tại.

Lỗi đã phát hiện (được thay thế bởi thiết kế trên): vòng xoay cũ đảo ngược
(`save_snapshot.rpy:2961` + `:2971`) — biến được đặt lại đúng giá trị cũ sau
khi ghi slot 2 nên autosave **luôn ghi đè slot 2** (ô dưới-trái), slot 1
không bao giờ được dùng. Đã xác nhận bằng screenshot của người dùng và
`log-2.txt` (hai dòng "daily recovery slot 2 written", không có slot 1).

## 2. Masochist 30% ở training NSFW, gỡ khỏi SFW

- 26 training NSFW: `trait_chance` Masochist trong `training_results.punished`
  từ 3% → **30%** (`game/data/interactions/interactions_training.json`).
- 3 training SFW (`training_sfw_service/_agility/_charm`): **gỡ** Masochist
  (hoàn nguyên trạng thái upstream; phần thêm ở `6e52b32` bị rút lại).
- Cập nhật contract test (NSFW bắt buộc 30%, SFW bắt buộc không có) và sửa
  đoạn masochist trong `docs/CHRISTMAS_FIXES_2026-12-29.md` mục 9.

## 3. Tối ưu cuối ngày — gợi ý, làm sau khi duyệt từng mục

1. `update_skill_levels()` quét toàn roster (`event_daily_exec.rpy:2097` →
   `script.rpy:3189`): chuyển sang cập nhật theo từng worker thực sự thay
   đổi (`update_skill_levels_for_worker` đã có sẵn).
2. Autosave (`save_snapshot.rpy`): bỏ vòng verify
   `json.loads(json.dumps(...))` (dòng ~2334) cho autosave; ghi sidecar JSON
   gọn (compact) thay vì `indent=2`.
3. Cache `load_events_from_folder` trong phiên (`event_daily_exec.rpy:2206`)
   thay vì nạp lại 250 events mỗi ngày.
4. Đo trước khi tối ưu sâu: log thời gian từng đoạn cuối ngày sau cờ
   verbose sẵn có, dựa trên log thật để quyết định.
5. (Tuỳ chọn, đánh đổi toàn vẹn snapshot) Autosave chỉ ghi bản native, bỏ
   sidecar JSON.
