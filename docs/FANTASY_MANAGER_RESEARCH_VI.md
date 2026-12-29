# Fantasy Manager — Báo cáo nghiên cứu toàn bộ tài liệu

> **Phạm vi:** tổng hợp từ 4 nguồn người dùng cung cấp (Field Guide trực tuyến,
> Devkit trực tuyến, trang itch.io, GitHub upstream) cộng với toàn bộ thư mục
> tài liệu nằm trong GitHub upstream tại thời điểm khảo sát
> (`docs/`, `user_docs/`, `devkit_web/`, `editorial_delivery/`, `game/data/`,
> `tests/`).
>
> **Ngày khảo sát:** 29/12/2026 · **Phiên bản đối chiếu:** GitHub `main` tại
> commit `3421a17` (06/10/2026, `config.version = "0.9.6.2t1"`), bản phát hành
> itch.io mới nhất nhìn thấy là **0.9.6.2** (devlog 06/11/2026).
>
> **Lưu ý bản quyền / tính không chính thức:** đây là tài liệu nghiên cứu nội bộ
> của repo `khobaucam/fm` (repo này ban đầu trống). Không sao chép nguyên văn
> game, art hay code của upstream; mọi số liệu dưới đây là tóm tắt cơ học
> (mechanic) và được đối chiếu chéo giữa guide và file data thật.

---

## Mục lục

1. [Tổng quan game trong 2 phút](#1-tổng-quan-game-trong-2-phút)
2. [Bản đồ nguồn tài liệu](#2-bản-đồ-nguồn-tài-liệu)
3. [Cách chơi — Field Guide (1): vòng lặp ngày, độ khó, mục tiêu](#3-cách-chơi--field-guide-1-vòng-lặp-ngày-độ-khó-mục-tiêu)
4. [Cách chơi (2): worker, stats, phát triển, tử vong](#4-cách-chơi-2-worker-stats-phát-triển-tử-vong)
5. [Cách chơi (3): buildings, jobs, tiền, managers, franchises](#5-cách-chơi-3-buildings-jobs-tiền-managers-franchises)
6. [Cách chơi (4): traits, items/shops, interactions, events, Governor](#6-cách-chơi-4-traits-itemsshops-interactions-events-governor)
7. [Công thức & dữ liệu (Reference): roll, earnings, costs](#7-công-thức--dữ-liệu-reference-roll-earnings-costs)
8. [Hình ảnh: cách game chọn ảnh và quy tắc đặt tên](#8-hình-ảnh-cách-game-chọn-ảnh-và-quy-tắc-đặt-tên)
9. [Mods: 3 loại mod, importer trong game, JSON overrides](#9-mods-3-loại-mod-importer-trong-game-json-overrides)
10. [Character pack: cấu trúc, schema, `skill_requirements`, điều kiện an toàn](#10-character-pack-cấu-trúc-schema-skill_requirements-điều-kiện-an-toàn)
11. [Devkit web 0.2: chế độ, draft/ZIP, giới hạn, kiến trúc, build](#11-devkit-web-02-chế-độ-draftzip-giới-hạn-kiến-trúc-build)
12. [Modding thủ công bằng JSON (modding guide + schema standard)](#12-modding-thủ-công-bằng-json-modding-guide--schema-standard)
13. [Monthly conditions (modding)](#13-monthly-conditions-modding)
14. [Kỹ thuật phát triển: cấu trúc repo/code, save system, bẫy Ren'Py, tests/CI](#14-kỹ-thuật-phát-triển-cấu-trúc-repocode-save-system-bẫy-renpy-testsci)
15. [Lịch sử phát triển: itch.io devlog, GitHub, editorial pass](#15-lịch-sử-phát-triển-itchio-devlog-github-editorial-pass)
16. [Các tài liệu audit nội bộ (save/events/devkit/Android) — tóm tắt](#16-các-tài-liệu-audit-nội-bộ-saveeventsdevkitandroid--tóm-tắt)
17. [Mâu thuẫn, tài liệu đã cũ và lỗi còn mở — cần cảnh giác](#17-mâu-thuẫn-tài-liệu-đã-cũ-và-lỗi-còn-mở--cần-cảnh-giác)
18. [Mục lục toàn bộ file `.md` tìm thấy trong upstream](#18-mục-lục-toàn-bộ-file-md-tìm-thấy-trong-upstream)
19. [Kết luận & hướng đi tiếp theo cho repo này](#19-kết-luận--hướng-đi-tiếp-theo-cho-repo-này)
20. [Phụ lục: thuật ngữ & con số nhanh](#phụ-lục-thuật-ngữ--con-số-nhanh)

---

## 1. Tổng quan game trong 2 phút

| Mục | Thông tin |
|---|---|
| Tên | **Fantasy Manager** — management sim chạy theo từng ngày (daily loop) |
| Tác giả | `clockwork_horologist` (itch.io) / `Horologist1` (GitHub) |
| Engine | **Ren'Py** (code trong GitHub: ~3,75 MB Ren'Py + ~578 KB Python + ~427 KB JavaScript của devkit) |
| Nền tảng tải | PC (~628 MB), Mac (~624 MB), Android APK (~641 MB) — bản 0.9.6.2 trên itch.io, "name your own price" |
| Trạng thái | In development; itch.io ghi 4,3/5 sao (20 lượt đánh giá), ~vài giờ mỗi phiên chơi trung bình |
| Ngôn ngữ trong game | English (itch.io ghi 1 ngôn ngữ). Một số tài liệu nội bộ viết bằng tiếng Tây Ban Nha |
| Nội dung 18+ | Trang itch.io gắn cổng tuổi 18+; game có **NSFW mode** và **SFW mode** đầy đủ. Tài liệu này chỉ mô tả cơ học, không mô tả chi tiết nội dung người lớn |
| License (itch.io ghi) | Code: Artistic License 2.0; Asset: CC BY-NC-SA 4.0. Trên GitHub, field `licenseInfo` để trống; file `game/license.txt` là toàn văn CC BY-NC-SA 4.0 (xem cảnh báo ở mục 17) |
| Định hướng | "Thư tình" gửi tới **Whoremaster (WM)**: mô phỏng quản lý nhà thổ/doanh nghiệp fantasy, thu thập nhân vật, cộng đồng tự làm character pack. Khác WM ở chỗ nền tảng modding được thiết kế tử tế ngay từ đầu, có importer trong game và devkit web, không cần code cho mod cơ bản |
| Disclosure AI | Tác giả công khai dùng AI hỗ trợ: code (DeepSeek → Cursor), graphics (phác thảo + tham chiếu ảnh + LoRA vẽ tay), sound (jingle tạo bằng Suno vì nhạc miễn phí cấm dùng trong nội dung NSFW) |

**Ý tưởng cốt lõi:** bạn bắt đầu với $6.000 và một tòa nhà đổ nát không bán được
(Building 1), tuyển/mua/bắt worker, gán họ vào các job trong building, nhấn
**Next Day**, đọc **Daily Report** rồi lặp lại — đồng thời leo 16 objective trong
Journal để lật đổ Governor qua một trong hai con đường: **Assassination**
(ám sát) hoặc **Blackmail** (tống tiền), chọn ở objective 9.

**Điểm bán hàng thực sự là modding:** thả ảnh vào folder + sửa JSON đơn giản là
thêm được nhân vật mới; có converter tự động từ pack của Whoremaster; devkit web
tạo và kiểm tra ZIP để cài thẳng trong game (PC và Android).

---

## 2. Bản đồ nguồn tài liệu

### 2.1 Bốn nguồn người dùng cung cấp

| Nguồn | URL | Nội dung chính |
|---|---|---|
| Field Guide | https://horologist1.github.io/fantasy-manager/guide/ | Tài liệu người chơi + modder đầy đủ nhất, 4 tab: *How to play*, *Formulas & data*, *Images*, *Mods*. Danh sách trait/worker/ảnh được sinh tự động từ `game/data/` mỗi lần deploy |
| Devkit | https://horologist1.github.io/fantasy-manager/devkit/ | Ứng dụng web tĩnh (không cần cài game) để tạo project mod: 3 chế độ project, draft `.fmproject.json`, export ZIP đã validate |
| itch.io | https://clockwork-horologist.itch.io/fantasy-manager | Trang tải (PC/Mac/Android), mô tả, đánh giá, devlog theo phiên bản |
| GitHub | https://github.com/Horologist1/fantasy-manager | Source công khai (Ren'Py + Python + devkit_web JS), tạo 05/11/2025, ~146 commit trên `main`, 3 branch, 0 tag, 0 release, 0 sao/fork tại thời điểm khảo sát. **Ảnh nhân vật bị loại khỏi repo** (`.gitignore`: `game/images/`) nên clone từ GitHub không có art |

Trang gốc Pages (`/fantasy-manager/`) chỉ redirect sang `/devkit/`. Workflow
GitHub Pages (`.github/workflows/devkit-pages.yml`) tự động bake catalog từ
`game/data/`, chạy test, build devkit offline, build Field Guide và đóng gói
`guide/mira_example_pack.zip` rồi deploy — khi push vào `main` chạm vào
`devkit_web/**`, `game/data/**`, `fm_mods/**`, template pack Mira hoặc
`options.rpy`.

### 2.2 Cây tài liệu trong GitHub upstream (đã đọc toàn bộ)

```
docs/                 7 file .md nội bộ (tiếng Tây Ban Nha, một phần tiếng Anh)
  RENPY_DEVELOPMENT_NOTES.md          ghi chú phát triển Ren'Py & save system
  JSON_OVERRIDES_2026-09-10.md        thiết kế JSON override mode
  ANDROID_MOD_IMPORT_2026-09-10.md    import mod trên Android (đã test máy thật Android 16)
  DEVKIT_upgrade_2026-09-10.md        nâng cấp Devkit 0.2 & kiểm chứng
  REVIEW_devkit_architecture_2026-09-10.md  review kiến trúc devkit (5 finding)
  AUDIT_general_2026-09-10.md         audit save/load & events
  AUDIT_event_verification_2026-09-09.md    kiểm chứng 46 chuyển cảnh của 23 event arc
user_docs/            bundle công khai ship kèm build cho người chơi/modder
  README.md
  guides/game_guide_full.md           guide cũ (một phần ĐÃ LỖI THỜI — mục 17)
  guides/modding_guide.md             recipe mod JSON thủ công
  guides/image_selection_guide.md     quy tắc chọn ảnh chi tiết
  guides/character_pack_guide.md      hướng dẫn character pack đầy đủ
  guides/character_pack_quickstart.md bản 5 bước
  guides/devkit_user_guide.md         (= devkit_web/USER_GUIDE.md)
  guides/devkit_guia_es.md            bản nhanh tiếng Tây Ban Nha
  guides/monthly_conditions_modding.md
  guides/field_guide.html             (sinh ra lúc build, không nằm trong Git)
  templates/                          template JSON + pack mẫu Mira hoàn chỉnh
devkit_web/           source Devkit 0.2
  README.md, USER_GUIDE.md
  field_guide/ (part_play/ref/mods/img.html + build_field_guide.py)  ← nguồn của trang /guide/
  src/{lib,editors,recipes,schemas,converters,catalogs}, tests/
editorial_delivery/2026-09-10/        hồ sơ đợt biên tập văn bản (SUMMARY, AUDIT_REPORT,
                                      2 review ngoài của Codex, 4 proposals, logs test)
game/data/json_schema_standard.md     chuẩn schema JSON (một phần kinh tế đã cũ)
game/data/…                            data thật: workers/traits/items/buildings/events/
                                      interactions/monthly_conditions (đã đếm kiểm chứng)
tests/                                 67 file test Python (contract/invariant/runtime)
```

Tổng cộng upstream có **647 file** được track: `game/` 381, `devkit_web/` 113,
`tests/` 67, `editorial_delivery/` 48, `user_docs/` 23, `docs/` 7. Đuôi file
nhiều nhất: `.png` 211, `.json` 114, `.py` 104, `.js` 67, `.rpy` 47, `.md` 29
(đây là toàn bộ "tài liệu liên quan" dạng văn bản; danh sách chi tiết ở mục 18).

---

## 3. Cách chơi — Field Guide (1): vòng lặp ngày, độ khó, mục tiêu

### 3.1 Vòng lặp ngày (daily loop) — thứ tự xử lý chính xác

Mỗi ngày: vào Tavern (hub) → gán worker vào job / chỉnh comfort → interactions,
training, mua sắm nếu cần → **Next Day** → đọc Daily Report. Đằng sau nút đó,
game xử lý **theo đúng thứ tự**:

1. **Kiểm tra phá sản:** tiền ≤ −$5.000 → game over.
2. Trait có thời hạn đếm ngược (Sick, Pregnant, Poisoned…), lịch nhảy 1 ngày.
3. Buổi sáng từng worker: tính lại health/energy tối đa, comfort cộng joy,
   áp dụng điều chỉnh joy/relationship.
4. **Franchises trả tiền**, sau đó mọi worker được gán làm daily stories (job).
5. Cộng income/costs (costs = upkeep building + comfort worker).
6. **Death check**, rồi nghỉ đêm: hồi health, energy, libido.
7. Level-up cho skill và worker.
8. Áp tiền, kiểm tra phá sản lần nữa.
9. Governor events → random events → Daily Report.

**Lịch:** 1 năm = 12 tháng × 28 ngày; tuần 7 ngày (Monareth, Tuelivane,
Wetheris, Thurramor, Freylorn, Starrith, Sundusk); tháng từ Frostveil đến
Nightspire.

**Khởi đầu:** $6.000 + Building 1 (không bao giờ bán được, và từ 0.9.6.2t1
không tốn upkeep cố định ở mọi cấp).

### 3.2 Năm mức độ khó

| Difficulty | Comfort/level/ngày | Thu nhập job | Hiệu ứng khác |
|---|---|---|---|
| Story | $15 | ×1,3 | Job fail không bao giờ mất tiền |
| Easy | $18 | ×1,15 | Job fail mất tối đa $25 |
| Normal | $20 | ×1,0 | — |
| Hard | $25 | ×0,85 | Upkeep building ×2, hậu quả fail ×2 |
| Nightmare | $30 | ×0,7 | Upkeep ×3, hậu quả fail ×3, −10 mọi job roll |

### 3.3 Journal: 16 objective & ending

Objective 1–7 tự hoàn thành; từ 8 trở đi phải tự mở Journal bấm
"Mark as Complete" (bản 0.9.6.2 thêm mũi tên nhỏ báo đang bị khuất nội dung).

| # | Tên | Yêu cầu |
|---|---|---|
| 1 | First Hires | 3 worker + tiêu điểm quản lý đầu tiên |
| 2 | Choosing the Business | Chọn loại hình cho building đầu |
| 3 | Putting People to Work | 3 worker có job |
| 4 | Building Capital | 5.000 coins |
| 5 | Supplies and Upkeep | Mua Energy Potion, đưa cho worker và dùng |
| 6 | Upgrading | Nâng 1 building lên 1 cấp + building skill +10 |
| 7 | Getting to Know Them | Friendly Lunch với 1 worker ($150) |
| 8 | Expansion | 2 buildings, 10 worker, 10.000 coins (Arena/Academy không tính) |
| 9 | Choosing the Method | **Assassination:** 3 worker Combat hoặc Craft 70+ · **Blackmail:** 2 worker Charm 70+ và 1 nữa Charm/Clever 70+. Chọn 1 đường |
| 10 | The War Chest | 30.000 coins |
| 11 | The Network | 15 worker |
| 12 | The Arsenal | Binding Gem (qua chuỗi rumor events; quá 14 ngày Journal chỉ đường), Obsidian Blade (Elite Emporium), Enchanted Ring (Adventurer's Market) |
| 13 | Holding the City | 3 buildings |
| 14 | The Inner Circle | 3 worker Combat 80+ và 2 worker Clever/Charm 80+ (tính cả trait/equipment) |
| 15 | Proving the Machine | Thu nhập $3.000 trong **một ngày** |
| 16 | The Reckoning | Đòn cuối: Blade (5 Combat 70+) hoặc Shadow (5 Clever 70+) |

**Ending (cả 2 đường như nhau):** nhận **Governor's Castle** ở cấp tối đa 5,
luôn chỉ trả upkeep mức 1; +1 Manager Level; mở **Franchise Holdings**; Governor
ngừng gây áp lực và xóa trait sợ hãi.

**Manager Level tối đa 4** (mỗi nguồn 1 lần): bắt đầu ở 1 → dùng điểm đầu là
objective 1; hoàn thành objective 16; **Master's Elixir** (học Academy, mua
alchemist's pass, làm thư viện quest, nấu Elixir $2.500/lượt); **Arena Champion**
(gladiator thắng 5 trận đặc biệt — thua trước khi vô địch có thể chết).

**Các nơi cần mở khóa:** Academy ($15.000 học phí, mặc cả còn một nửa $7.500),
Laboratory (pass một lần $6.000, mỗi session cách 3 ngày), Arena (giấy phép
$10.000 + thắng trận mở màn), Church of the Circle (tìm 4 ấn, làm ritual đúng
thứ tự → hồi sinh người chết, nghĩa trang giữ 10 mộ), hai shop cao cấp qua event
cứu chủ shop nợ (từ objective 7, đảm bảo có trước ngày 90; shop thứ hai ~20 ngày
sau, đảm bảo trước ngày 120), Franchise Holdings (sau ending, $10.000/loại).

---

## 4. Cách chơi (2): worker, stats, phát triển, tử vong

### 4.1 Ba nguồn worker

| Nguồn | Đặc điểm |
|---|---|
| **Mua** ở chợ (Buy Servants, 5 offer/ngày, refresh 1 lần miễn phí + 1 lần $2.500) | Comfort mong muốn thấp (~1). **Chỉ worker mua được mới bán lại được**: giá = level × $500 |
| **Tuyển mộ** (Recruit Workers trên map, 1 lần/ngày) | Qua recruitment events; unique worker chỉ xuất hiện trong đúng content mode của sheet (SFW-only không hiện ở NSFW và ngược lại). Comfort mong muốn cao hơn (~4). Hết unique thì game sinh worker procedurally |
| **Bắt quái** (loot từ job thành công ở Adventurer's Guild, Monster Taming) | Chỉ NSFW mode. **Đuổi việc (fire) luôn được, thu nhập $0** |

Worker không bán được vẫn bán được cho *specialty buyer* qua interaction
Discipline cấp 5 (giá = `(cost + tổng skill) × level × 3`).

### 4.2 Roster trong data thật (đã đếm kiểm chứng)

`game/data/workers/*.json` có **72 entry**, gồm cả các biến thể SFW/NSFW trùng
tên (Chestnut, Holly, Margarita, Oak, Sage, Kar, Kara, Daisy đều có 2 sheet)
và 4 template quái vô danh (`monster_demon/goblin/orc/slime`). Field Guide
phân loại theo cách *nhận được*:

- **Recruited (20 unique):** Aelis, Aspen, Cedar, Chestnut, Dahlia, Fern,
  Florian, Holly, Iris, Jasmine, Laurel, Lily, Margarita, Marigold, Oak,
  Poppy, Primrose, Rose, Sage, Violet — nhiều người có recruitment event riêng.
- **Bought (24):** Blanchefleur, Bud, Camellia, Clover, Daisy, Delilah, Dorian,
  Draven, Elena, Elowen, Guy, Heather, Ivy, Kael, Lyria, Ragnar, Selene,
  Seraphina, Sorrel, Sylvara, Talon, Thane, Zinnia, Zorak (~$1.200–1.900).
  Game NSFW cũng có thể bị chào các worker SFW.
- **Qua story (5):** Kar/Kara (theo giới tính Lanista + điều kiện Arena/ending;
  SFW: sau khi mở Arena), Varra/Varro (Lanista story, ending Dominion/Mixed),
  Yvara (Academy story NSFW).
- **Monsters (8 loại):** Amanita, Lotus, Moss, Nuphar (tên cố định, bắt 10–15%
  mỗi story thành công) + Demon/Goblin/Orc/Slime (đặt tên mới mỗi lần).

Devlog 0.9.6.2 còn nhắc **Snowdrop** thêm cạnh Margarita, nhưng nhân vật này
**chưa có trong data GitHub HEAD** (mục 17).

### 4.3 Stats

| Stat | Khoảng | Vai trò |
|---|---|---|
| Level | 1+ (không cap) | Tăng health/energy tối đa và hồi phục hằng đêm |
| Health | max = 10 + 5×level + bonus | 0 = chết (Slime thì "reform" sau 3 ngày thay vì chết) |
| Energy | max = 5×level + bonus | Mỗi job tốn energy; 0 thì ngừng làm (trừ Rest) |
| Skills | 0–100 nền | Quyết định roll; bonus có thể đẩy tổng >100 |
| Joy | 0–100 | >80: −3 rebelliousness/ngày; <20: +2/ngày. **Không** ảnh hưởng job roll |
| Rebelliousness | 0–100 | >80: 20% mỗi ngày từ chối làm việc (Rest/Academy không từ chối được) |
| Romance | 0–100 | Mở Romance interactions & romance stories |
| Relationship | 0–100 | Mở Friendship interactions; sàn = 10 + comfort level |
| Comfort level | do người chơi đặt (tối đa 20) | Tốn tiền mỗi ngày = comfort × đơn giá độ khó. Mỗi cấp vượt mong muốn: +1 joy/ngày; mỗi cấp >1: +1 energy regen |
| Libido (NSFW) | 0 – max (nền 20) | Cộng `libido/2` vào sex skills; job phi-sexual bị phân tâm (trừ điểm) nếu libido cao (−5 tại 20, −1 mỗi điểm hơn); xuống dưới 0 thì phần tràn thành rebelliousness |

16 skill thật: **SFW** — Combat, Clever, Charm, Service, Agility, Craft;
**NSFW** — Sex, Anal, BDSM, Hand, Oral, Homo, Special, Group, Extreme,
Striptease.

### 4.4 Worker phát triển thế nào

- **Level:** job thành công đếm dồn; đạt `20 × level hiện tại` thì lên cấp,
  counter reset.
- **Skill tăng theo dùng (uses):** mỗi job cộng 1 use vào một skill đã roll.
  Chi phí use/điểm: 1 use tại skill 0, tăng ~1 mỗi 15 điểm tới 75, sau đó tăng
  vọt theo lũy thừa (chi tiết mục 7). Training và Academy cũng cộng uses.
- Mỗi level/điểm skill nhận được làm giảm rebelliousness bằng comfort level.

### 4.5 Nghỉ ngơi, hồi phục, tử vong

- Đêm: health `+level+1`, energy `+level+(comfort−1)`, libido
  `+1+level−1` mỗi sex job (sàn −2), cộng thêm trait. Job **Rest** cho thêm
  energy; bật auto-rest: dưới 35% tự nghỉ, 95% quay lại làm.
- **Auto-potions:** worker dưới 30% health/energy tự uống potion trong kho đầu ngày.
- **Tử vong:** Church giữ tối đa 10 mộ; hồi sinh tốn `5.000 + 1.000×(level−1)`,
  cần mở khóa Church bằng puzzle 4 ấn tìm mỗi ngày 1 ấn.

---

## 5. Cách chơi (3): buildings, jobs, tiền, managers, franchises

### 5.1 Tám building (data thật: 6 trong `building_types.json` + 2 special)

| Building | Jobs (số ghế gốc) | Cách có |
|---|---|---|
| **Brothel** (NSFW) | Prostitute 3, Masseuse 3, Expert Attendant 3, Stripper 3, Service 3, Manager 1, Rest ∞ | Mua map spot |
| **Restaurant** | Server 3, Cook 3, Manager 1, Rest ∞ | Map spot |
| **Adventurer's Guild** | Adventurer 5, Treasure Hunter 4, Boss Hunting 2, Monster Taming 2 (NSFW), Manager 1, Rest ∞ | Map spot |
| **Tavern** | Bartender 4, Entertainer 3, Tavern Server 3, Manager 1, Rest ∞ | Map spot |
| **Casino** | Dealer 3, Guard 3, Casino Server 3, Manager 1, Rest ∞ | Map spot |
| **Governor's Castle** | Ambassador 3, Courtesan 3 (NSFW), Servant 5, Pleasure Servant 3 (NSFW), Prisoner 9 (không lương), Guards 3, Chamberlain 1, Rest ∞ | Phần thưởng story ending; luôn cấp 5, upkeep như cấp 1 |
| **Academy** | Academics, Amatory Arts (NSFW), Hospitality Arts, Artisan Studies (99 ghế mỗi môn) | Học phí $15.000; học viên tốn `300×(1+0,06×(level−1))`/ngày |
| **Arena** | Exhibition 8, Proving 5, Championship 3 (+3 show NSFW qua Lanista story) | Giấy phép $10.000 + thắng trial |

Mỗi job thêm 1 ghế mỗi building level (Manager/Chamberlain đứng yên ở 1).
Mọi building đều có Rest không giới hạn ghế.

### 5.2 Mua / nâng / đổi / bán

- Map spot: Tavern $15k, Bluehouse $20k, Redhouse $25k, Greenhouse $30k
  (mỗi spot chỉ cho vài loại; Greenhouse nhận mọi loại).
- Nâng cấp level N→N+1: `N² × 1.000` ($1k/$4k/$9k/$16k), tối đa cấp 5.
- Đổi loại hình: $1.000, reset về cấp 1, rep 0, mất skill bonus.
- Bán: giá mua − $5.000 (trừ Building 1).
- **Building skill** (ví dụ Hag Potions, Ingredients, Equipment…):
  `level×10 + bonus` (bonus tối đa +50), dùng cho building check trong random events.
- **Reputation:** crit +10, success +5, fail −5; cap = `level×200 + best manager level×200`.

### 5.3 Chi phí hằng ngày

- Upkeep: **100/300/500/700/900** theo cấp 1–5 (Hard ×2, Nightmare ×3);
  Building 1 = $0; Castle luôn như cấp 1.
- Comfort: `comfort × đơn giá độ khó` mỗi worker — **đây là "lương" duy nhất**,
  không còn wage riêng theo worker (điểm này các guide cũ viết sai, mục 17).
- Skill bonus: $100 mỗi +10 building skill bonus.

### 5.4 Job roll & thu nhập (tóm tắt, công thức đầy đủ ở mục 7)

Mỗi worker tối thiểu 1 story/ngày; reputation cộng thêm `rep/400`, tối đa 6
stories/worker. Roll d100 so với **target** = trung bình skill hiệu dụng,
điều chỉnh bởi story difficulty, trait khớp (~±3/trait), staff synergy, policy,
cap 100 (Nightmare −10):

| Roll | Kết quả | Rep |
|---|---|---|
| ≤ 10% target (min 1, max 25) | Critical success | +10 |
| ≤ target | Success | +5 |
| ≤ target+10 | Mediocre | 0 |
| cao hơn | Failure | −5 |

Tiền trả theo công thức riêng của từng story (thường `50+skill` khi success,
`50+skill×2` khi critical, mediocre ~`skill`, fail mất tiền theo khoảng hụt
nhưng chỉ còn một nửa từ 0.9.6.2t1). Hệ số nhân: trait (mỗi trait ≤×1,2, tổng
≤×1,5), Business Acumen +10%/điểm, staffing (thiếu job lõi → mọi người ×0,5;
Expert Attendant có người → Brothel ×1,1; Service/Server/Entertainer mỗi người
+1 vào mọi roll trong building, cap +40), độ khó, monthly card.

### 5.5 Managers & kỹ năng quản lý của người chơi

- Ghế Manager trong building: mỗi manager giảm 10 điểm **event chance** của
  building đó (sàn 5%) và tăng reputation cap.
- 5 management skills (mỗi điểm +5 vào skill/stat tương ứng):
  **Whore Mastery** (sex skills), **Combat Instruction** (+Combat và +10 health),
  **Servant Training** (−10 rebelliousness cap), **Gang Leader** (+10 energy),
  **Business Acumen** (+10% thu nhập).

### 5.6 Monthly conditions

Từ tháng 3, mỗi tháng bốc 1 lá từ bộ **16 lá** (tắt được): tăng/giảm skill ±10
hoặc thu nhập ×0,9–1,15 cho building/job nhất định; không trùng 2 tháng liên
tiếp. Trong data thật, 16 id là: `quiet_month` (lá trống), `cold_spell`,
`visitors`, `harvest`, `festival`, `formal_visits`, `quiet_trade`,
`bounty_season`, `long_rains`, `watch_crackdown`, `fleet_in_port`,
`bathhouse_season`, `carnival_of_masks`, `court_appetites`, `private_tastes`,
`bad_batch`. Cơ chế modding của hệ này ở mục 13.

### 5.7 Franchises

Franchise Holdings là doanh nghiệp ngoài map: lập $10.000, nâng cấp
`level²×1.000`. Worker gửi đi rời roster, thu về khoảng
`10 + 1,5×level + 0,75×skill trung bình`/ngày.

---

## 6. Cách chơi (4): traits, items/shops, interactions, events, Governor

### 6.1 Traits — 205 trait (đã đếm kiểm chứng)

Phân bố theo file: `traits_core` 81, `traits_races` 12, `traits_nsfw` 36,
`traits_special` 38, `traits_character_arc_rewards` 26, `traits_lanista` 8,
`traits_aelis` 2, `traits_yvara` 2.

- 12 race cũng là trait: Human, Elf, Dwarf, Orc, Ogre, Demon, Angel, Goblin,
  Half-Breed, Slime, Centauride (nữ), Transformed. Hiệu ứng race rất khác nhau,
  ví dụ Slime: `+1 Health Regen`, +15 Joy, Clever cap 50, chết thì reform;
  Transformed: +20% tiền.
- Field Guide chia trait thành: race (12) · trait "sinh ra đã có" (111, được
  roll ngẫu nhiên khi sinh worker) · trait story/status/phần thưởng (74, không
  bao giờ roll ngẫu nhiên; từ events, recruitment, interactions, Governor,
  Arena, arc nhân vật — gồm các trait tạm thời hiện số ngày còn lại).
- Trait có thể: cộng/trừ skill, health, energy, libido, regeneration; nhân thu
  nhập (×0,5 Reforming → ×1,2 Idol/Porn Star/Transformed); đặt cap/minimum;
  đổi stat mỗi ngày; hết hạn sau N ngày (Sick 7, Poisoned 7, Cursed Vitality 7,
  Pregnant 100, Trial Worker 30); xung đột nhau (nhận trait này xóa trait kia,
  ví dụ Rebellious vs Dependant/Obedient/Meek). Nhánh Magic phải có `Magical`
  trước mới stack Strong/Powerful Magic và Psychic.

⚠️ **Lỗi mở duy nhất trên GitHub:** issue "Procedural monster trait pools
reference names absent from trait JSON" — pool trait phụ của quái procedural
trỏ 3 tên chưa có định nghĩa: `Wild` (goblin), `Fearless` (goblin/orc),
`Hard Worker` (orc); hiện UI hiển thị "No description available".

### 6.2 Items & shops — 194 items + 6 nguyên liệu alchemy (kiểm chứng từ data)

Theo loại trong `items/items.json`: accessory 56, clothing 40, consumable 39,
weapon 25, armor 13, gift 10, quest_item 4, misc 4, currency 3. Thêm 6
alchemy ingredients và 1 test item (không bán — từ 0.9.6.2 đã gỡ khỏi Basic Shop).

- Worker mặc tối đa 1 weapon + 1 armor + 1 clothing + 1 accessory; mặc cái thứ
  hai cùng loại sẽ thay cái đầu. **Không có độ bền** (durability không dùng).
- Consumables/gifts dùng một lần; gifts cộng nhỏ joy/romance/relationship.
- Ingredients nuôi **alchemy** ở Academy Laboratory (nấu Health/Energy Potions;
  tổ hợp nguyên liệu thu hẹp khoảng kết quả — thêm từ 0.9.6.2).

| Shop | Giá | Mở khóa |
|---|---|---|
| Basic Shop | 0–200 | Từ đầu |
| Adventurer's Market | 201–500 | Event cứu chủ shop nợ (từ objective 7; đảm bảo trước ngày 90) |
| Elite Emporium | 501+ | Event mở rộng ~20 ngày sau (đảm bảo trước ngày 120), giá $10.000 |

Ví dụ hay bị guide cũ ghi sai giá: Amulet of Desire nay $468 (+5 max libido,
+2 libido regen), Elixir of Passion $1.000 luôn có sẵn ở Elite Emporium.

### 6.3 Interactions

Ngân sách chung cả nhà: **2 + Manager Level lượt/ngày** (training tính chung).
3 nhóm × 5 cấp: **Friendship** (cần relationship 25/50/75/80), **Romance**
(romance 25/50/75/80), **Discipline** (rebelliousness dưới 80/75/50/25); mở cấp
sau phải làm cấp trước ít nhất 1 lần và đạt yêu cầu stat. Chi phí nhỏ ($150–300),
trừ tiền và energy của worker.

Finale cấp 5 (chọn 1 sẽ khóa cấp 5 của 2 nhóm kia):

| Finale | Phần thưởng |
|---|---|
| Romance: Confess Feelings | Trait *Loves you* (×1,15 thu nhập, libido max 5, rebelliousness max 20) hoặc rebelliousness 0 + 40 joy |
| Friendship: Become Confidants | *Best Friends* (+1 joy/ngày, +2 energy regen, +5 max energy) |
| Discipline: Assign Their Place | *House Servant* (+10 Service, +5 Charm, +5 Clever) hoặc *Harem Member* (+5 mọi sex skill, NSFW); cả hai cap reb. 20 |
| Discipline: Sell to a Specialty Buyer | `(cost + Σskill) × level × 3` |

Training (25 skill): worker có thể từ chối (cơ hội chấp nhận 10–98% theo comfort
và rebelliousness; từ chối thì cho qua / ép / phạt). **Repeat** làm lại interaction
vừa rồi. **Take a Walk**: 1 lần/ngày, chọn ngẫu nhiên worker + Friendship interaction,
miễn phí. Toàn bộ interactions trong data: 76 entry (48 structured + 26 training
+ 2 special).

### 6.4 Random events & Governor (data thật: 250 event thường + 25 recruitment)

- Tối đa 1 random event/ngày. Event thường: roll 30% trước, rồi mỗi event tự
  roll xác suất `30 − 10×số manager trong building` (sàn 5%). Story/quest/arc
  event roll riêng (thường 50%), manager không giảm; event guaranteed/cố định
  ngày chạy trước. Cooldown thường 5–30 ngày, vài event giới hạn số lần.
- Choice có thể đòi worker đạt ngưỡng skill (roll d100 theo skill đó), hoặc
  nhiều ngưỡng cùng lúc qua `skill_requirements`, hoặc đánh dấu `guaranteed`
  (không roll, luôn thành công) — cơ chế mới ở mục 10.
- Building level tăng thưởng event: tiền +10%/cấp trên 1, reputation +30%/cấp.
- **Governor:** từ objective 8 bắt đầu để ý, áp lực tăng theo objective. Sau
  lựa chọn ở objective 9, Governor trả đũa một lần (đầu độc 1–2 worker). Từ
  objective 10 có thể ra tay bất kỳ ngày nào: đầu độc worker, sabotage building
  skill 3 ngày, hoặc gián điệp trộm 5–15% tiền.
- Hai arc VN lớn: **Yvara** (Academy, 16 events trong `events_workers_yvara`)
  và **Lanista/Varra/Varro** (Arena, 30 events) — cộng thêm arc SFW 23 và NSFW
  21, plus Aelis 3, monster arcs 11, seasonal 3, shops 7, special 17, building
  72, common 47.

---

## 7. Công thức & dữ liệu (Reference): roll, earnings, costs

Tab *Formulas & data* của Field Guide là nơi đáng tin cậy nhất (được viết lại
khi rule đổi; đối chiếu code 0.9.6.2t1). Tóm tắt:

**Job target**

```
target = avg(skill_options, effective skill) − 10 (Nightmare)
       − libido distraction (job phi-sexual, libido ≥ 20)
       + story.difficulty_modifier
       + 3/trait dương − 3/trait âm (story tự override weights được)
       + staff synergy (cap ±40) + policy focus
target = min(100, target)
```

**Effective skill** = `min(base,100)` cộng trait modifiers, item modifiers,
`floor(libido/2)` (sex skills, NSFW bật), `5 × management skill` tương ứng,
monthly card modifier (chỉ khi làm job). Một skill ngẫu nhiên trong số đã roll
nhận 1 use.

**Thu nhập** = công thức theo outcome của story (`skill` ở đây là target) →
nhân staffing (kẹp ⅓…3) → nhân độ khó (chỉ áp phần dương) → nhân trait
(mỗi trait ≤1,2; tổng ≤1,5; chỉ phần dương) → `×(1+0,1×Business Acumen)` →
monthly card. Fail: tiền mất được **chia đôi** rồi sàn theo độ khó
(Story → 0, Easy → −25).

**Worker formulas**

| Giá trị | Công thức |
|---|---|
| Max health | `10 + 5×level + trait + item + 10×Combat Instruction` |
| Max energy | `5×level + trait + item + 10×Gang Leader` |
| Hồi health/đêm | `level + 1 + trait regen` |
| Hồi energy/đêm | `level + (comfort−1) + trait regen` (Rest cộng thêm comfort−1) |
| Hồi libido/đêm | `max(−2, 1 + level + trait + item − số sex job hôm nay)` |
| Max libido | `20 + trait + item` (áp cap) |
| Lên level | `success ≥ 20×level` rồi reset counter |
| Uses/điểm skill | 1 tại 0; `skill/15+1` tới 75; sau: `6 + int((skill−75)^1.8/5)`; uses thừa mang sang |
| Giảm rebelliousness | `−comfort` mỗi level/điểm skill; `−3×comfort` khi worker từ chối việc |
| Sàn relationship hằng ngày | `10 + comfort` mỗi ngày |
| Bán servant | `level × 500` |
| Specialty buyer | `(cost + Σskill) × level × 3` |
| Hồi sinh | `5.000 + 1.000×(level−1)` |
| Học viên Academy | `300×(1+0,06×(level−1))`/ngày, ~10 skill uses/ngày |

**Building formulas:** upkeep `100+(level−1)×200` (Hard ×2, Nightmare ×3;
Building 1 = 0; Castle = mức 1) · skill-bonus cost `floor(bonus/10)×100`
(Hard ×1,5, Nightmare ×2) · comfort `comfort×đơn giá độ khó` · upgrade
`level²×1.000` · ghế = gốc + (level−1) · building skill `level×10+bonus`
(bonus ≤50) · reputation cap `min(1000, level×200)+min(1000, best manager×200)`
· event money/rep `1+(level−1)×0,1 / 0,3` · event building check cộng độ khó
(Story +35 … Nightmare +10). Tiers reputation: 0 Unknown, 50 New, 100
Recognized, 200 Respected, 300 Well-Known, 400 Popular, 500 Famous, 600 Highly
Regarded, 700 Prestigious, 800 Elite, 900+ Master.

**Bản đồ data trong game** (`game/data/`): `workers/*.json` · `buildings/
building_types.json` (6 building chính) · `buildings/special_buildings.json`
(Academy, Arena) · `buildings/daily_story_extensions/` (22 file, 308
relationship stories — đã đếm) · `events/*.json` + `events/recruit/` (275
entries) · `interactions/*.json` (76) · `traits/*.json` (205) ·
`items/items.json` (194) + `alchemy_ingredients.json` (6) ·
`monthly_conditions/cards.json` (16) · `names.json` (pool đặt tên procedural).

---

## 8. Hình ảnh: cách game chọn ảnh và quy tắc đặt tên

Nguồn: tab *Images* của Field Guide + `user_docs/guides/image_selection_guide.md`.

- Art nằm ở `game/images/workers/<folder>/` (folder lấy từ trường `folder`
  trong worker JSON). Định dạng: `.png .jpg .jpeg .webp .webm .mp4`.
  **Chỉ `profile` là bắt buộc**; thiếu ảnh nào game lặng lẽ fallback xuống bậc sau.
- Chuỗi fallback của daily story/event: ảnh riêng của story (thất bại dùng
  `<tên>_failure`) → ảnh skill của roll → `rest` (chỉ rest story) → `profile`.
  Ảnh thật không có trong folder worker thì tìm tiếp ở folder generic
  `guy` (nam) / `blossom` (nữ).
- Biến thể: `sex.jpg`, `sex (1).jpg`, `sex (2).jpg`… — chọn ngẫu nhiên, giữ
  nguyên trong Daily Report của ngày đó.
- Tiền tố trait theo độ ưu tiên: **Transformed > Magical > Futa > Pregnant**
  (ví dụ `pregnant_sex`, `transformed_magical_oral`). Các file bắt đầu bằng
  `discipline_`, `romance_`, `friendship_`, `obedience` chỉ dùng cho tương tác,
  không dùng làm skill art.
- Alias skill→tên file gồm: Service→`wait/service/maid`, Homo→`les/gay`
  (worker Gay/Lesbian gặp khách ngoài sở thích dùng `hetero`), Special→
  `special/titty`, Striptease→`strip/striptease`, Extreme→`extreme/beast`.
  Lưu ý: file `handjob` **không** được nhận diện cho Hand.
- Interaction images là tên chính xác (thêm được `(N)`): thứ tự thử
  `<image>_lord/_lady` (theo tước hiệu người chơi) → `<image>_male/_female`
  (tên cũ) → `<image>` → fallback theo nhóm → `profile`.
- Training images khắt khe nhất: đúng tên `Training_<Skill>_<Lord|Lady>_<Male|Female>`,
  không có tiền tố trait; thiếu thì hiện ảnh skill đã train.
- Event scenes VN (Yvara, Lanista) không liệt kê trong image browser; art event
  tìm ở folder worker trước rồi `images/events/` (generic_success/failure, nền).

**Thứ tự ưu tiên khi thêm worker mới:** Tier 1: `profile`, `rest` · Tier 2:
16 ảnh skill + bản `_failure` · Tier 3: interactions · Tier 4: ảnh story/event
của job worker sẽ làm.

---

## 9. Mods: 3 loại mod, importer trong game, JSON overrides

### 9.1 Ba loại mod

| Loại | Làm gì | Cài thế nào |
|---|---|---|
| **Character pack** | Thêm nhân vật + ảnh + (tùy chọn) trait mới, recruitment scene, story events, daily stories. Chỉ **thêm**, không thay file gốc | Importer trong game (PC/Android) **hoặc** kéo-thả folder trên PC |
| **JSON override** (thử nghiệm) | Thay **toàn bộ file** data gốc bằng bản đã sửa (balance, rule). Hỗ trợ catalogs: workers, items, traits, buildings, daily story extensions, events | Chỉ qua importer, có tick "Import as JSON override", bắt đầu **game mới** sau đó |
| **Manual PC pack** | File thô chép đè lên game (kể cả thay file gốc) | Chỉ kéo-thả trên PC, **phải backup trước** |

Devkit (và mục *Mods → Create Mods* trong game) dựng/kiểm tra cả 3 loại,
không cần biết code cho mức cơ bản. Bản game từ 0.9.6.2t1 trở xuống chỉ nhập
được nhân vật + ảnh từ character pack có nội dung kèm theo; tính năng
events/traits/stories trong pack cần bản mới hơn 0.9.6.2t1.

### 9.2 Importer trong game (điểm khác biệt lớn nhất so với Whoremaster)

Luồng: *Main menu → Mods → Install mods → Choose ZIP/folder* (Android mở system
file picker) → game kiểm tra và hiện **preview tóm tắt** ("1 character; Also adds:
3 events / 1 recruitment scene / 8 daily stories / 3 traits") → *Install this
pack* → **đóng mở lại game**.

- Pack đã cài lưu **cạnh save** (managed storage `character_mods`), không nằm
  trong thư mục game → cập nhật game không xóa mod. Nhân vật trong pack tuân
  theo bộ lọc SFW/NSFW của người chơi; gỡ mod thì nhân vật trong save còn nhưng
  ảnh/event/story của pack không còn nữa.
- **Chỉ dùng một trong hai cách cài cho cùng một pack.** Importer từ chối pack
  đã tồn tại trong game ("already exists in the game") để chống cài trùng 2 lần.
- Gỡ: *Mods → Install mods → Uninstall* cạnh pack, restart; hủy được trước khi
  restart. Override gỡ tương tự; gỡ cái cuối cùng thì file gốc hiện lại.
- Thông điệp hay gặp: *Overlapping names* (tên nhân vật đã có → cài thành
  "Name (Mod xxxxxx)" và importer tự cập nhật `worker_name`, `has_worker:`,
  folder trong event của pack), *N extra file(s) excluded* (file pack không
  được thêm như scripts/buildings/items — phần còn lại vẫn cài), *Restart
  required* (đã cài, chưa kích hoạt), *installation is incomplete or invalid*
  (file đã cài bị sửa/hỏng → gỡ và nhập lại).
- JSON override: khớp theo **đường dẫn + tên file chính xác** (kể cả hoa thường);
  hai pack cùng thay một file thì pack cài sau thắng cho toàn bộ file; không
  merge field, không migration save cũ, không dependency resolution. An toàn:
  importer chặn mọi thứ game sẽ chạy như Python code (mục 10.3).

### 9.3 Cài thủ công trên PC

Giải nén ZIP, kéo folder `game/` vào thư mục chứa `Fantasy_Manager.exe`, chọn
merge. Character pack chỉ thêm file mới tên lạ nên merge an toàn; nhưng hai
pack trùng tên file sẽ đè nhau — hãy đặt tên file riêng (ví dụ `events_mira.json`
thay vì `events.json`). Gỡ bằng cách xóa đúng các file liệt kê trong `README.txt`
của pack. **Cấm** chép tay JSON override vào thư mục game.

---

## 10. Character pack: cấu trúc, schema, `skill_requirements`, điều kiện an toàn

### 10.1 Cấu trúc ZIP

```text
MyPack.zip
├── README.txt
└── game/
    ├── data/
    │   ├── workers/mypack.json                              ← nhân vật
    │   ├── traits/mypack_traits.json                        ← trait MỚI
    │   ├── events/mypack_events.json                        ← story events
    │   ├── events/recruit/event_recruit_mypack.json         ← recruitment scenes
    │   └── buildings/daily_story_extensions/mypack_stories.json  ← daily stories (append)
    └── images/workers/<Folder>/                             ← ảnh (profile.* bắt buộc)
```

Mọi phần trừ ảnh đều tùy chọn — pack có thể chỉ có events/stories cho nhân vật
gốc ("content-only pack"). **Không được nằm trong character pack:** items,
buildings, interactions, monthly conditions, scripts `.rpy`/`.py` (importer sẽ
exclude và báo số lượng).

### 10.2 Từng loại nội dung

- **Worker** (`data/workers/*.json`, danh sách): `name` phải duy nhất toàn game
  (events tìm theo đúng tên này); `folder` chỉ `[A-Za-z0-9_-]`; `gender`
  male/female; thiếu `nsfw` coi như `true`; `unique` + `encounter_only` để nhân
  vật được tuyển mộ thay vì bán ở chợ; mọi trait liệt kê phải tồn tại trong game
  hoặc pack. Field lạ (ví dụ `image_folder`) bị drop kèm cảnh báo. Worker
  procedural/monster/template không được nhập qua character pack.
- **Trait** (`data/traits/*.json`): tên **phải mới** — trùng tên gốc sẽ bị từ
  chối (trừ khi đó, trait của pack sẽ âm thầm thay trait gốc). Race trait liệt
  kê các race còn lại (kể cả Human) trong `conflicts`. `"only_assigned": true`
  giữ trait chỉ cho nhân vật/event của mình (không thì tân binh ngẫu nhiên cũng
  roll trúng). Hiệu ứng trait nên ghi vào description, ví dụ `[+5 Agility]`.
- **Recruitment scene** (`data/events/recruit/*.json`): `"worker_name"` +
  `"random_worker": false` để gắn với nhân vật; choice tuyển dụng dùng
  `"effect": {"recruit_worker": true}`; text thay được `[event_worker]`,
  `[COST]`, `[actual_cost]`; id theo quy ước bắt đầu `event_recruit_`.
- **Story event** (`data/events/*.json`): id không được bắt đầu bằng
  `event_recruit_` (game loại khỏi daily pool). Chuỗi event nối bằng flag:
  event 1 set `event_flags`, event 2 `start_when: "has_flag:..."` và exclude
  flag "done" của chính nó. Muốn chờ N ngày: event 1 lưu
  `"mira_day": "[calculate_total_days()]"`, event 2 dùng
  `"after_days_from_flag:mira_day,7"`.
- **Daily story extension** (`.../daily_story_extensions/*.json`):
  đúng một job sẵn có, `"merge_mode": "append"` (thiếu coi như append),
  `report` là tiêu đề ngắn ≤~24 ký tự *không* chứa `{worker_name}`. Story độc
  quyền cho nhân vật của bạn: dùng `required_traits` với trait `only_assigned`
  của chính pack (`worker_name` không có tác dụng với daily stories). Bảng
  building/job hợp lệ có sẵn trong guide (8 buildings gồm cả academy/arena và
  job `rest`).

Mẫu chạy được đi kèm repo: `user_docs/templates/character_pack/` ("Mira" —
1 nhân vật, 2 traits, 1 story event, 1 recruitment scene, 1 daily story), và
bản ZIP do Pages build tại `guide/mira_example_pack.zip`.

### 10.3 `skill_requirements` — tính năng mới (sau 0.9.6.2t1)

Một choice trước đây chỉ roll đúng 1 skill (`condition` + `threshold`, viết lặp
lại sẽ bị importer coi JSON lỗi "a key written twice"). Nay thêm được ngưỡng tối
thiểu nhiều skill:

| Choice có | Kết quả |
|---|---|
| `condition` + `threshold` | Roll như cũ |
| `condition` + `skill_requirements` | Chỉ worker đạt mọi ngưỡng mới thử được; roll vẫn theo `condition` |
| Chỉ `skill_requirements` | **Không roll**: worker đạt ngưỡng luôn thành công ("(guaranteed, requires Combat 70, Agility 55)") |

Ngưỡng tính cả trait/equipment như roll thường. Không dùng được với
`worker_selection: "none"`, `condition: "building_skill"` hay trong recruitment
scene; skill NSFW cần `"nsfw": true` ở event hoặc choice.

**Điều kiện an toàn (quan trọng nhất về bảo mật mod):** `start_when`/`stop_when`
chỉ nhận `True/False`, các prefix `has_flag:`, `flag_value:`,
`after_days_from_flag:`, `has_worker:`, `not_has_worker:`,
`has_folder_worker:`, `after_days:`, `before_days:`, `after_date:`,
`exact_date:`… nối bằng AND/OR, hoặc so sánh đơn giản (`money >= 5000`,
`store.current_objective >= 7`). Importer **từ chối** function call, dấu ngoặc
vuông, `__`, và giá trị flag viết dạng `"[...]"` (ngoại lệ duy nhất:
`"[calculate_total_days()]"`) — vì game có chỗ chạy các chuỗi này như Python.

**Importer kiểm tra:** JSON hợp lệ và không trùng key; trait/event-id/story-id
chưa tồn tại trong game và các pack khác; story nhắm đúng building/job và dùng
append; không có code trong condition/flag; nhân vật có profile image và field
hợp lệ. Đạt kiểm tra định dạng ≠ chơi được — vẫn phải test toàn bộ nhánh thành
công/thất bại trong game mới.

Lỗi phổ biến: để daily stories vào `data/events/` (không load), chép cả file
building chỉ để thêm 1 story (đè mất building), ghi `condition` hai lần trong
một choice, thêm field `image_folder` thay vì `folder`, event cho nhân vật không
tồn tại, race trait thiếu `only_assigned`, `{worker_name}` trong `report`.

---

## 11. Devkit web 0.2: chế độ, draft/ZIP, giới hạn, kiến trúc, build

Trang https://horologist1.github.io/fantasy-manager/devkit/ là app tĩnh chạy
hoàn toàn trong trình duyệt (offline được, không CDN): nó **không bao giờ ghi
vào thư mục game gốc**; đọc thư mục PC là read-only tùy chọn. File gốc của game
chỉ làm reference đóng gói sẵn (catalog bake kèm version + hash từng file).

### 11.1 Ba chế độ project

| Chế độ | Dùng cho | Xuất ra |
|---|---|---|
| **Character pack** | Nhân vật thường đặt tên + ảnh PNG/JPG/WebP, kèm trait/event/recruitment/daily story mới | ZIP có prefix `game/` + `README.txt`; cài bằng importer (PC/Android) hoặc kéo-thả (PC) |
| **JSON override (experimental)** | Sửa entry trong bản copy *đầy đủ* của catalog gốc (giữ nguyên các entry/field lạ khác) | ZIP giữ đường dẫn `data/...` gốc; chỉ cài qua importer với cờ override |
| **Manual JSON files (PC)** | Soạn nâng cao ngoài importer: procedural/monster template, items, buildings, interactions, monthly conditions | ZIP thư mục `game/` để chép tay vào PC đã backup; **không** dùng cho Android importer |

### 11.2 Quy trình làm mod bằng devkit

1. Chọn mode + đặt tên mod → trợ lý soạn nội dung theo từng loại
   (Workers / Traits / Events / Recruitment Events / Daily Stories).
2. Thêm ảnh: *Choose portrait* tự đặt thành `profile.png|jpg|webp` đúng folder;
   *Add other images* giữ nguyên tên file. Mỗi folder (kể cả folder đã có trong
   bản PC) vẫn phải có portrait trong pack.
3. **Save draft** tải xuống `.fmproject.json` (gồm cả ảnh, mở lại để sửa tiếp —
   ZIP xuất ra **không** thay thế draft). Draft phải khớp game reference đã chọn;
   sang bản game mới phải mang thay đổi sang project mới, không tái dùng override
   nguyên file cũ một cách mù quáng.
4. **Review & export ZIP**: sửa mọi error (export bị chặn khi còn lỗi), đọc kỹ
   warning, rồi Export. Đổi tên id/name **không** tự cập nhật tham chiếu nơi khác
   — tự kiểm tra các event/job/condition phụ thuộc.

Giới hạn: ≤1.000 nhân vật thường, ≤10.000 file, ≤128 MB nội dung giải nén/project;
ảnh ≤32 MB/file; JSON phải dưới giới hạn importer 4 MB. Công cụ kèm theo: nhập
pack Whoremaster chuyển đổi dữ liệu + đổi tên ảnh (desktop browser), và tool
chuyển GIF→WebM cho PC (đầu ra WebM không qua importer hiện tại).

Ví dụ trong guide: đổi giá Ironroot — tạo project JSON override rỗng → *Items →
Edit existing… → `data/items/alchemy_ingredients.json`* → sửa giá → export; ZIP
chứa **toàn bộ** catalog nguyên liệu với giá mới (không mất các nguyên liệu khác).

### 11.3 Kiến trúc & build (cho người phát triển devkit)

- `src/lib/content_types.js` registry nội dung/schema/bindings;
  `project.js` state project cô lập, draft, validation, export;
  `contract.js` đường dẫn/JSON/identity và luật additive-pack;
  `reference.js` catalog gốc + tra cứu theo project; `zip.js` ghi ZIP offline.
  Modules tái dùng: `src/recipes` (assistants), `src/editors`, `src/schemas`,
  `src/converters` (Whoremaster XML/GIF).
- `src/catalogs/_meta.json` ghi `game_version`, fingerprint dữ liệu và hash từng
  file; `base_files.json` (~2,2 MB) chứa toàn bộ JSON gốc để sửa offline.
  **Không** chép snapshot từ branch khác hay ship HTML build trước khi bake.
- Yêu cầu Node ≥20.11 và Python ≥3.9 có trên PATH. Trong `devkit_web/`:
  `npm ci` rồi `npm run check` (= bake catalogs + sinh docs + build Field Guide +
  chạy test + build offline một file `dist/FantasyManagerDevkit.html`).
  `npm run guide` sinh `user_docs/guides/field_guide.html` (bản offline ship kèm
  game). Biến môi trường: `FM_GAME_ROOT` (test với checkout game khác),
  `PYTHON` (tên executable Python khác).
- Server dev nội bộ: `start.cmd`/`start.sh` phục vụ `src/`; ES modules không
  chạy trực tiếp bằng `file://`. Chỉ push lên `main` mới deploy Pages.

---

## 12. Modding thủ công bằng JSON (modding guide + schema standard)

Ngoài devkit, `user_docs/guides/modding_guide.md` mô tả cách sửa JSON trong
`game/data/` trực tiếp (đường nâng cao/PC), với nguyên tắc "source of truth" là
template trong `user_docs/templates/*.template.json`: giữ mọi key với giá trị
trung tính (`null`/`[]`/`{}`/`0`/`false`), validate JSON parse rồi smoke-test
in-game (1 ngày, 1 event, 1 interaction, 1 daily report).

**Recipe tóm tắt:**

- **Event mới:** `id, description, choices, building_type, worker_selection`;
  outcome riêng thì `effect.success/failure`; gate bằng `conditions.start_when/
  stop_when`, `required_flags/excluded_flags`; gate theo trait ở choice bằng
  `required_traits` (khuyến nghị; `required_trait` số ít là legacy, runtime tự
  merge) + `trait_visibility: hide|blocked` + `blocked_message`; các gate nâng
  cao: `requires_assigned_worker`, `required_building_worker_traits`,
  `required_active_professions/forbidden_active_professions`,
  `required_building_worker_min_skill`, lọc worker-scoped effects bằng
  `restrict_worker_effects_to_filter` + `effect_worker_filter`,
  `player_gender_requirement`; ảnh qua `background_image/success_image/
  failure_image`.
- **Interaction:** metadata `id/name/description/categories/image`, costs và
  `effect` (có `libido` tường minh nếu liên quan, `add_trait/remove_trait` dạng
  string hoặc `{name, duration}`), prerequisites: `stat_requirements`,
  `required/excluded_traits`, `specific_workers` **hoặc** `specific_worker_images`
  (theo folder ảnh — OR với nhau, tiện cho pack dùng chung ảnh), flags.
- **Daily story:** `id, report, descriptions, earnings` theo 4 outcome
  (`failure/mediocre/success/critical_success`); consequences có thể roll trait
  bằng `trait_chance`/`trait_remove_chance` (chance_percent 1–100, 100 = chắc
  chắn) và cho item bằng `give_item`; filter `required/excluded_traits`,
  `stat_requirements`, `worker_gender_requirement`, `nsfw_only`; chuyên môn hóa
  bằng `positive_traits/negative_traits` (vừa cộng điểm roll vừa cộng trọng số
  chọn thông điệp `trait_msg_success/failure`). Job deterministic (`rest`,
  `academy_*`) không roll: tập trung `description` + `consequences.success`,
  đặt `daily_story_count {base:1, bonus_formula:"0"}` cho đúng 1 lượt/ngày.
- **Event chain cho 1 nhân vật:** `worker_name` (string hoặc list) OR
  `specific_worker_images`; `worker_selection: "random"`; `start_when:
  "has_worker:Tên"`; nối chuỗi bằng flags; mẫu đầy đủ trong game:
  `events_workers_aelis.json`.
- **Worker mới:** các field bắt buộc `name, folder, cost, gender, names_list`
  (pool từ `names.json`), `traits`, `description`, `skills` 0–100; quái:
  `monster: true, encounter_only: true, unique: false, nsfw: true`.
- **SFW compatibility:** schema vẫn giữ key libido nhưng runtime SFW tắt mọi
  penalty/effect libido; nội dung NSFW phải gắn cờ `nsfw` và không dựa vào
  libido penalty để cân bằng phần SFW.

`game/data/json_schema_standard.md` (133 dòng) là bản chuẩn hóa liệt kê toàn bộ
key của event/choice/effect, interaction, building/profession/daily story,
items, traits (kèm bộ `modifiers` chuẩn: `earnings_multiplier`,
`skill_modifiers`, `attribute_caps/minimums`, `daily_effects`, `libido_max`,
`libido_regeneration`…; lưu ý modder: giá trị `rebelliousness` đặt trong
`modifiers` là **không có tác dụng** — dùng `daily_effects` hoặc `attribute_caps`).

---

## 13. Monthly conditions (modding)

Hệ điều kiện tháng (`game/data/monthly_conditions/cards.json`, 16 lá) mod được
bằng **JSON override whole-file** (không nằm trong character pack; importer
override không cài ảnh mới — trường `image` chỉ trỏ resource sẵn có).

Contract dữ liệu của một lá: `id/name/description` không rỗng và duy nhất;
`weight` 0–10.000 (0 = loại khỏi bốc); tối đa 3 effects; `quiet_month` phải giữ
trống effects làm fallback an toàn; effect `skill` −10…+10 (bắt buộc nêu skill
rõ ràng), effect `earnings` 0,90…1,15 (không được kèm bộ lọc skill); mỗi effect
phải giới hạn bởi building **hoặc** profession; các mảng
`buildings/professions/skills` trong một mảng là OR, giữa các mảng là AND;
nhiều effect trùng cộng dồn với cap tổng −10/+10 và 0,90/1,15; description tối
đa 500 ký tự; cờ `nsfw` giữ bộ lọc nội dung. Tên skill trong game này: đầu bếp
dùng `Service`, **không có skill `Cooking`**.

Thứ tự áp dụng: tháng mới bốc lá sau khi engine nhảy ngày; lá đang chạy giữ bản
copy đã validate trong save tới khi hết tháng (đổi catalog/gỡ pack giữa tháng
không bốc lại, không reroll khi load). Skill: tính trait → modifier tháng →
trung bình skill của story → difficulty penalty → các modifier story/staff/
policy → cap. Thu nhập: chỉ nhân phần dương, không đụng lỗ, mua/bán, loot hay
thưởng cố định của event. Ước lượng thành công và Auto-fill cũng tính modifier
tháng (Auto-fill vẫn chỉ là heuristic theo skill, không tối ưu tiền, và không
chạy lại khi sang tháng).

---

## 14. Kỹ thuật phát triển: cấu trúc repo/code, save system, bẫy Ren'Py, tests/CI

### 14.1 Cấu trúc code của game (`game/scripts` + `game/python-packages`)

| Nhóm | File/module chính |
|---|---|
| Core/UI | `script.rpy`, `main_flow.rpy`, `core/screens.rpy`, `core/options.rpy` (version), `core/gui.rpy`, `core/calendar.py`, `core/player.py`, `tutorial_system.rpy` + `tutorial_dialogues.rpy`, `config.rpy` |
| Daily loop/events | `events/event_daily_exec.rpy` (next-day), `events_logic.rpy`, `event_resolution.rpy`, `events.rpy`, `event_visuals.rpy` (chọn ảnh), `recruitment_flow/functions.rpy`, `governor_tension.rpy` |
| Workers/buildings | `workers/{worker_loader,worker_stats,worker_traits,worker_interactions,worker_training,worker_management,worker_defaults}.rpy`, `buildings/building_logic.rpy`, `save_snapshot.rpy`, `save_state.rpy` |
| Hệ thống riêng | `academy/{academy_curriculum,academy_library_quest,alchemy_recipes}.rpy`, `church/{church,life_cycle}.rpy`, `arena` (trong Lanista), `lanista/lanista_complete.rpy`, `yvara/yvara_complete.rpy`, `franchise/franchise_holdings.rpy`, `mods/character_mods.rpy`, `core/monthly_conditions.rpy`, `core/{audio,gameplay_improvements*}.rpy` |
| Python packages | `fm_events` (earnings, skill_requirements, building_policy, manager_gating), `fm_mods` (packs, runtime, android_picker), `fm_monthly`, `fm_academy/curriculum`, `fm_alchemy/recipes`, `fm_autorest`, `fm_franchise`, `fm_lanista`, `fm_lifecycle`, `fm_orientation`, `fm_performance`, `fm_roster` (autofill, presets, selection, sorting) |

Audio chỉ gồm `BGM.ogg`, `event.ogg` và 4 SFX (coin, day_chime, notify,
ui_click) — bản 0.9.6.2 sửa crash desktop bằng cách phát SFX UI trên channel cố
định và strip non-audio streams khỏi 2 file ogg (commit HEAD của upstream).
Translations: `game/tl/None/common.rpym` (khung mặc định của Ren'Py).

### 14.2 Save system (đã audit kỹ ngày 10/09/2026)

- Mỗi save = **một file native Ren'Py + một snapshot JSON ghép đôi theo slot,
  GUID và transaction**; ghi một trong hai là sai. Thư mục chính là
  `config.savedir` (cả Android); snapshot v3, 9 trường progress tùy chọn tương
  thích ngược với save cũ.
- `SnapshotFileSave` validate tính loadable *trước* khi ghi và giữ generation
  trước trong `.json.bak.previous.tmp` tới khi save native được xác nhận — file
  này có thể là cứu cánh duy nhất sau sự cố ghi dở, **không** được coi là rác tạm.
- Load chạy `renpy.savetoken.check_load` **trước** deserialize, chọn
  MAIN/BACKUP/RECOVERY theo danh tính đã kiểm, restart context và áp **một**
  snapshot duy nhất lên store sạch. Test `test_snapshot_state_coverage.py` bắt
  buộc mọi `default` công khai mới phải được capture/restore hoặc khai là
  hiển thị/hằng số/derived.

### 14.3 Bẫy Ren'Py kinh điển (từ `RENPY_DEVELOPMENT_NOTES.md`)

1. **Không bao giờ `isinstance(x, dict/list)`** với object Ren'Py
   (`RevertableDict/List/Set/Object` luôn trả False) — dùng `hasattr(x,'get')`,
   `hasattr(x,'append')`… Tại sao worker từng "biến mất" khỏi Manage Buildings.
2. `store.foo = local_fn` trong block `python:` của screen **độc rollback log
   toàn phiên** (ghi chú dẫn chiếu `LA_BIBLIA_DE_LO_QUE_NUNCA_SE_DEBE_HACER.md`
   §8 — file này **không có trong public repo**); `Function(local_fn,…)` trên
   widget thì an toàn.
3. Xóa key trong lúc iterate dict → thu thập key rồi xóa sau vòng lặp.
4. Khởi tạo biến trước conditional (tránh UnboundLocalError); sửa `.rpy` không
   ăn thì xóa `.rpyc`/`game/cache/*.rpyb` rồi khởi động lại hoàn toàn.
5. Log ở `game/log.txt` hoặc `%APPDATA%/RenPy/[game]/log.txt`.
Thứ tự ưu tiên phát triển của tác giả: **Safety > Performance > Cleanliness**.

### 14.4 Tests & CI

- `tests/` có 67 file Python: contract của mọi event/interaction/schema,
  invariant của daily loop/building/worker lifecycle, safety của save pickle và
  snapshot recovery, Android mod import, monthly runtime thật trong engine,
  character mods, gender variants của daily stories, financial stage của Yvara…
  Nhiều test runtime copy toàn bộ project vào tmp (chú thích trong `pytest.ini`:
  chính sách mặc định cũ từng giữ 1,58 GB trong %TEMP%).
- Số liệu báo cáo lịch sử (không phải số tôi tự chạy): release 0.9.6.2 ghi
  **507 tests + 463 subtests xanh**; đợt Devkit 0.2 ghi 187 (sau đó 195) test
  devkit xanh gồm cả việc cho ZIP thật chạy qua importer Python thật; audit
  10/09 ghi 312 tests + 92 kiểm tra native save + 2.202 case event ×2 nền
  (desktop/small-touch), Ren'Py 8.3.7.25031702. Evidence nằm trong thư mục
  `/backups/` bị `.gitignore` loại khỏi public repo nên không kiểm chứng lại được.
- CI duy nhất trong repo là GitHub Pages (mục 2.1); không có GitHub Release/tag —
  bản tải chính thức phân phối qua itch.io.

---

## 15. Lịch sử phát triển: itch.io devlog, GitHub, editorial pass

### 15.1 Nguồn gốc (từ trang itch.io)

Tác giả chơi Whoremaster hơn 15 năm trước và bị mê khoảnh khắc khám phá
character pack của cộng đồng ("mở gacha — ồ, có cả Aeris với 200 ảnh!"). Fantasy
Manager là "love letter" cho trải nghiệm đó nhưng có nền tảng tử tế: questline
nhỏ về Governor, hệ modding mở, converter pack WM cũ, devkit web. Tác giả tự
nhận lúc đầu không biết code — bắt đầu bằng DeepSeek dựng phần lớn script, rồi
học tự viết, gắn Cursor làm cả hai kiểu. Phần ảnh: tự vẽ phác thảo, ảnh tham
chiếu và LoRA, nhưng không muốn bỏ 400+ giờ làm CG nên trông cậy cộng đồng làm
pack (và mua ảnh từ artist khác — chính WM ngày xưa đã truyền cảm hứng đó).

### 15.2 Dòng thời gian devlog (itch.io, đọc từ trang devlog)

| Thời điểm | Bản | Nội dung đáng chú ý |
|---|---|---|
| 21/05–05/07/2026 | loạt vá Android | Sửa lỗi typo phá Android/touch; xin lỗi vì pipeline Android tốn công |
| 01/06–26/06/2026 | 0.9.5.6 (+test) | Thêm ≥2 worker mới theo lời hứa; sửa Academy/Arena bị tính nhầm là building; lab potions; placeholder skills |
| 15/07/2026 | "What I'm working on" | Lanista storyline hoàn chỉnh (nam/nữ), còn thiếu CG |
| 21/08–26/08/2026 | 0.9.6t → t3 hotfix | Bản test lớn từ feedback; hotfix: game mới trên cache cũ, save bị một event phá, Reinforced Save Safety, Force Gay/Les |
| 02/09/2026 | **0.9.6** | Release chính thức chu kỳ này |
| 07/09/2026 | 0.9.6.1 | Tech update: sửa Adventurer's Market unreachable do flag Journal sai, deterministic…; GitHub release commit ghi thêm perf/QoL/font floor |
| 05/10/2026 | 0.9.6.2t1 (TEST) | Monthly conditions, alchemy, temple + nghĩa trang/hồi sinh, mods trong game + Android, JSON overrides, devkit; Margarita (3 giai đoạn story) + Zinnia/Camellia; sửa building mua bị đè, worker tên "Unknown", Android search bar che nút đóng… |
| 06/10/2026 | GitHub HEAD `3421a17` | fix audio streams; trước đó 05/10: character packs kèm events/traits/stories + multi-skill choices (`fc627ce`), Field Guide ra đời |
| 06/11/2026 | **0.9.6.2** | Bản ổn định của 0.9.6.2t1: thêm Snowdrop (kế Margarita), sửa crash SFX chồng chéo, chữ choice bị khóa đọc lại được, save mang sang, Android cài đè + nhập mod được |

GitHub: repo tạo 05/11/2025; `main` ~146 commit; ngoài `main` còn
`feature/devkit-web` (bản devkit cũ giữ làm backup/tham chiếu) và một branch
`cursor/...`. Issue duy nhất đang mở: trait quái (mục 6.1). 0 sao, 0 fork —
repo thiên về nơi chứa source cho Pages/devkit hơn là cộng đồng đóng góp.

### 15.3 Editorial pass 10–11/09/2026 (`editorial_delivery/`)

Một đợt rà soát văn bản quy mô lớn (giọng điệu, độ tường minh, tính nhất quán
text↔hiệu ứng) với review ngoài độc lập (Codex) — toàn bộ bằng tiếng Tây Ban Nha:

- Kiểm kê 188 đơn vị, sửa 109, giữ nguyên có chủ đích 79; viết lại 541 trường
  text, toàn bộ Journal (16 objective + 16 tiêu đề), 35 dòng intro/endgame;
  **không** đụng weights/skills/effects/formulas/images (0 thay đổi cơ học).
- Quyết định của tác giả: bỏ "tiếng Anh giả cổ" khỏi Journal/intro (baoca chỉ
  còn ở 2 bề mặt này), thống nhất giọng trực tiếp dễ hiểu. Nội dung NSFW-gated:
  vì SFW mode ẩn cả object/building (`brothel`, `governor_castle` mang cờ nsfw)
  chứ không lọc từng câu, nên phần văn bản này được viết theo register tường minh
  (vị trí 3/5) thay vì né tránh.
- Thay đổi cấu trúc duy nhất: 18 daily stories thiếu `worker_gender_requirement`
  được chia thành **36 biến thể nam/nữ** giữ nguyên weight/phần thưởng hiện
  tại (đã khóa bằng `test_daily_story_gender_variants.py`).
- Ba proposal còn để tác giả quyết (chưa khép): trùng lặp cấu trúc
  Prostitute ↔ Expert Attendant (đã sửa text, còn mở ở tầng design), nhân vật
  roster bị trùng do SFW/NSFW variants cùng load ở NSFW mode (đã sửa text, còn
  mở ở tầng cơ học), và các arc VN Yvara/Lanista nằm ngoài "review gate"
  (nội dung được đánh giá là tốt nhất game: ~25,6k và ~26,8k từ hội thoại, 0
  arcaism). Codex follow-up 11/09 xác nhận phần lớn đã sửa, còn 2 chỉnh nhỏ
  (3 placeholder `{worker_name}` chưa khai exception; một câu Journal tuyệt đối
  hóa quá mức).

---

## 16. Các tài liệu audit nội bộ (save/events/devkit/Android) — tóm tắt

Nhóm `docs/*2026-09-*` là hồ sơ kiểm chứng của chính tác giả (tiếng Tây Ban Nha),
đều nhấn mạnh giới hạn: kiểm chứng trên catalog/scenario cụ thể bằng Ren'Py
8.3.7, dùng bản copy dùng một lần với save/prefs riêng, nhiều evidence nằm trong
`/backups/` nên không có trong clone công khai.

- **`AUDIT_general_2026-09-10.md`** — sửa 6 nhóm lỗi save/load & events: snapshot
  thiếu 9 trường progress (load mất tiến độ thư viện Academy/intro giám đốc,
  đếm quái, flag bỏ tutorial…), ghi đè cả 2 bản JSON trước save native khiến mất
  generation tương thích cuối cùng, xử lý lỗi sau ghi native làm restore JSON cũ
  đè lên save mới, thiếu validate trước ghi, bỏ qua `savetoken.check_load`, tên
  worker chứa `\Q`/`\1` bị hiểu là chỉ dẫn thay thế. Kết quả báo cáo: 312 tests,
  92 kiểm tra native, 2.202 case event ×2 nền, lint 0 lỗi.
- **`AUDIT_event_verification_2026-09-09.md`** — đối chiếu audit của Claude với
  code thật: sửa style container choice (không kế thừa absolute positioning),
  `Return(None)` trả về True khiến caller tưởng có event hợp lệ, tuyển dụng
  trùng cộng tiền/rep trước khi bị từ chối; rà 46 chuyển cảnh của 23 arc, chỉnh
  text cho khớp nhánh đi được (ví dụ: không nhắc tới cuốn sách đã bị hủy).
- **`REVIEW_devkit_architecture_2026-09-10.md`** — review độc lập devkit cũ với
  5 finding: (1) lỗi đọc file có thể biến thành ghi đè file bằng nội dung mới
  (`readJSON` trả null cho cả thiếu file lẫn JSON hỏng), (2) chưa có định dạng
  xuất tương thích importer (chỉ tải JSON rời), (3) validation không chặn Save,
  (4) identity của entry chưa theo loại (template quái vô danh bị trùng khóa),
  (5) catalog bake lệch phiên bản game và hai nhánh deploy lệch nhau. Đây chính
  là danh sách việc mà **Devkit 0.2** (file dưới) tuyên bố đã giải quyết.
- **`DEVKIT_upgrade_2026-09-10.md`** — bản nâng cấp 0.2: project tách khỏi
  storage game, draft `.fmproject.json` kèm ảnh, export ZIP validate, lỗi đọc
  JSON dừng thao tác thay vì hóa rỗng, identity theo template/variant, fingerprint
  catalog, Pages workflow từ `main`. Báo cáo 187 test devkit + 319 test game,
  kiểm tra cả 62 catalog được phép override qua importer thật. Lưu ý tại thời
  điểm doc: chưa push/Pages deploy trong lượt đó, chưa test máy Android thật
  cho giao diện devkit.
- **`JSON_OVERRIDES_2026-09-10.md`** — thiết kế override (đã tóm tắt ở mục 9):
  thay file toàn bộ theo path chính xác, tối đa 2 pack thử nghiệm chồng nhau
  trong QA, 70 kiểm tra native desktop + 70 small-touch, control âm cố ý phá
  phải fail. Chỉ dùng với mod tin cậy: importer kiểm tra cấu trúc chứ không
  chứng minh nội dung chơi được.
- **`ANDROID_MOD_IMPORT_2026-09-10.md`** — Android dùng Storage Access Framework
  qua system picker, cùng importer với desktop, không cần quyền lưu trữ rộng,
  không sửa APK; đã xác minh trên máy Android 16 thật (gồm APK QA riêng
  `fantasy.manager.modqa` và APK thường), có checklist ảnh chụp từng bước
  (evidence trong `/backups/`, không có trong repo). Điểm cần nhớ cho người
  dùng: cần APK đã chứa importer; gỡ mod không hoàn tác dữ liệu đã ghi vào save.

---

## 17. Mâu thuẫn, tài liệu đã cũ và lỗi còn mở — cần cảnh giác

Đây là phần quan trọng khi dùng các tài liệu này:

1. **Hai "guide cũ" xung đột với Field Guide ở kinh tế hằng ngày (quan trọng
   nhất).** `user_docs/guides/game_guide_full.md` mục 3 và
   `game/data/json_schema_standard.md` mục *Building / Profession* vẫn mô tả
   wage theo worker (`5+level` nếu bought, `20+3×level` nếu recruited) và hệ số
   nhân theo cấp building `1+0,052×(L−1)^1.68` — trong khi tab *What changed
   from the old guides* của Field Guide nói thẳng: **không còn wage riêng**,
   chi phí worker duy nhất là comfort; upkeep cố định 100/300/500/700/900;
   trait cap nay là 1,2/trait và 1,5 tổng (cũ: 1,15/1,6); event chance nay là
   30% roll rồi `30−10×manager` (cũ: 50%); skill lên điểm theo uses (cũ: 10×skill
   successes); comfort đặt tới 20 (cũ 1–5); joy không ảnh hưởng roll (cũ có);
   interactions dùng pool `2+Manager Level`, không còn nhóm Joy/cooldown, không
   có durability. **Kết luận: luôn lấy Field Guide (viết tay, đối chiếu code
   0.9.6.2t1) làm chuẩn; `game_guide_full.md` chỉ còn giá trị ở phần màn hình/
   troubleshooting.**
2. **Đường dẫn tham chiếu chết trong guide cũ:** `modding_guide.md` trỏ tới
   `docs/json_schema_canonical.md`, `docs/EVENT_SKILL_MODIFIERS_NEEDED.md`,
   `docs/templates/…`, `docs/image_selection_guide.md` — các file này không nằm
   ở `docs/` trong bản công khai (đúng vị trí là `game/data/json_schema_standard.md`,
   `user_docs/templates/`, `user_docs/guides/image_selection_guide.md`).
   `RENPY_DEVELOPMENT_NOTES.md` trỏ `LA_BIBLIA_DE_LO_QUE_NUNCA_SE_DEBE_HACER.md`
   §8 cũng không có trong repo.
3. **Version drift ba nơi:** code nói `0.9.6.2t1`; bản tải itch.io là `0.9.6.2`
   (có Snowdrop); `devkit_web/src/catalogs/_meta.json` trong repo vẫn ghi
   `game_version: 0.9.6.1`. Field Guide trên web được sinh lại từ data mỗi lần
   Pages deploy nên thường tươi hơn các file tĩnh. Khi làm mod, nhắm đúng bản
   game người chơi dùng; pack có events/traits/stories cần bản > 0.9.6.2t1.
4. **Lỗi mở:** 3 trait name thiếu định nghĩa cho quái procedural
   (`Wild`, `Fearless`, `Hard Worker`) — xem mục 6.1.
5. **License không nhất quán:** itch.io ghi code Artistic 2.0 + assets
   CC BY-NC-SA 4.0, nhưng GitHub không khai license và chỉ có
   `game/license.txt` (CC BY-NC-SA). Muốn phân phối lại code/art cần xin phép/
   kiểm tra riêng với tác giả; repo này chỉ nghiên cứu, không chứa tài sản của game.
6. **Clone GitHub không chơi được:** ảnh nhân vật (`game/images/`) bị gitignore
   để không host art lên public repo, và thư mục `/backups/` (evidence của các
   audit) cũng bị loại — nhiều đường dẫn trong `docs/` audit vì thế là dead link
   khi clone.
7. Phần lớn tài liệu nội bộ (`docs/`, `editorial_delivery/`) viết bằng **tiếng
   Tây Ban Nha** và mang dấu vết worktree cá nhân (đường dẫn `C:/Users/...`,
   tên slot QA, mốc thời gian phiên làm việc); đọc phải lọc phần quy trình cá
   nhân khỏi phần kiến thức tái sử dụng được. Guide công khai cho người chơi đã
   có bản tiếng Anh đầy đủ (Field Guide + devkit user guide).

---

## 18. Mục lục toàn bộ file `.md` tìm thấy trong upstream

Để tra cứu nhanh mà không cần clone lại upstream. Cột "nguồn đọc" ghi chú thứ
tự ưu tiên sử dụng.

| File | Nội dung | Ưu tiên |
|---|---|---|
| `devkit_web/field_guide/part_play.html` (+ `part_ref.html`, `part_mods.html`, `part_img.html`, `template.html`, `build_field_guide.py`) | Nguồn của Field Guide trực tuyến (4 tab) | ★★★ chuẩn cho gameplay/công thức/mod/image |
| `user_docs/guides/devkit_user_guide.md` = `devkit_web/USER_GUIDE.md` | Hướng dẫn devkit đầy đủ (EN) | ★★★ cho người làm mod bằng devkit |
| `user_docs/guides/character_pack_guide.md` | Character pack chi tiết (EN) | ★★★ |
| `user_docs/guides/character_pack_quickstart.md` | Character pack 5 bước (EN) | ★★ |
| `user_docs/guides/monthly_conditions_modding.md` | Contract monthly conditions (ES+schema) | ★★ khi mod hệ tháng |
| `user_docs/guides/modding_guide.md` | Recipe mod JSON thủ công (EN) | ★★ (kiểm tra đường dẫn chết — mục 17) |
| `user_docs/guides/image_selection_guide.md` | Chọn ảnh/fallback chi tiết (EN) | ★★ |
| `user_docs/guides/game_guide_full.md` | Guide cũ toàn diện (EN) | ★ một phần lỗi thời; còn giá trị troubleshooting |
| `user_docs/guides/devkit_guia_es.md` | Devkit bản nhanh (ES) | ★★ nếu đọc ES |
| `user_docs/README.md`, `user_docs/templates/README.md` | Mục lục bundle + templates (Mira) | ★ |
| `devkit_web/README.md` | Kiến trúc devkit 0.2, build/check, giới hạn | ★★★ cho dev |
| `devkit_web/field_guide/README.md` | Cách cập nhật/sinh Field Guide | ★★ cho dev |
| `docs/RENPY_DEVELOPMENT_NOTES.md` | Bẫy Ren'Py, save snapshot kiến trúc | ★★★ cho dev game |
| `docs/JSON_OVERRIDES_2026-09-10.md` | Thiết kế + QA JSON override | ★★ |
| `docs/ANDROID_MOD_IMPORT_2026-09-10.md` | Import mod Android + kiểm chứng máy thật | ★★ |
| `docs/DEVKIT_upgrade_2026-09-10.md` | Nâng cấp Devkit 0.2 & nghiệm thu | ★★ |
| `docs/REVIEW_devkit_architecture_2026-09-10.md` | Review kiến trúc devkit cũ (5 finding) | ★ lịch sử |
| `docs/AUDIT_general_2026-09-10.md` | Audit save/events | ★★ lịch sử kỹ thuật |
| `docs/AUDIT_event_verification_2026-09-09.md` | Kiểm chứng event arcs | ★ lịch sử |
| `game/data/json_schema_standard.md` | Chuẩn key JSON từng loại nội dung | ★★ (phần kinh tế đã cũ) |
| `editorial_delivery/2026-09-10/SUMMARY.md` | Tổng kết đợt biên tập văn bản | ★ lịch sử |
| `editorial_delivery/2026-09-10/AUDIT_REPORT.md` | Báo cáo audit biên tập chi tiết (532 dòng) | ★ |
| `editorial_delivery/2026-09-10/EXTERNAL_REVIEW_CODEX.md` + `FOLLOWUP_REVIEW_CODEX_2026-09-11.md` | Review ngoài & phúc tra | ★ |
| `editorial_delivery/2026-09-10/proposals/*.md` (4 file) | Đề xuất còn mở: trùng lặp Expert Attendant, chia gender stories, trùng nhân vật roster, lỗ hổng VN arcs | ★★ nếu muốn đóng góp upstream |

Ngoài `.md`, tài liệu "ẩn" còn nằm trong: comment `_comment` đầu một số file
data (ví dụ hợp đồng của relationship stories), `game/data/names.json` (pool
tên), template JSON trong `user_docs/templates/`, test names trong `tests/`,
và các commit message rất chi tiết trên GitHub (đặc biệt `fc627ce` và
`6dfdede`).

---

## 19. Kết luận & hướng đi tiếp theo cho repo này

**Fantasy Manager** là một management sim Ren'Py hướng cộng đồng: vòng lặp ngày
rất chặt (gán việc → Next Day → Daily Report), tiến trình có đích (16 objective
→ lật đổ Governor), nội dung SFW/NSFW tách bạch theo mode và theo từng nhân vật,
và hệ sinh thái mod gồm importer trong game (PC+Android), JSON overrides, devkit
web không cần cài đặt, cùng một Field Guide tự sinh từ data thật. Điểm đáng học
nhất về mặt thiết kế: **mod chỉ được thêm nội dung với điều kiện an toàn nghiêm
ngặt** (ID mới duy nhất, condition whitelist, cấm code trong pack), còn thay đổi
hệ thống phải đi qua override whole-file có preview và yêu cầu game mới.

Repo `khobaucam/fm` hiện là nơi lưu bản nghiên cứu này. Các bước tiếp theo hợp
lý (chọn một, làm trên branch hiện tại):

1. **Bản dịch tiếng Việt của Field Guide** — chuyển `part_play/part_ref` (mục
   gameplay + công thức) thành bản dịch có đối chiếu số liệu với
   `game/data/` hiện tại; đây là tài liệu người chơi còn thiếu.
2. **Character pack mẫu tiếng Việt** — nhân bản pack Mira trong
   `user_docs/templates/character_pack/`, viết nhân vật + trait/event/story mới,
   kiểm bằng đúng bộ luật importer ở mục 10 rồi đóng ZIP test.
3. **Bộ script kiểm tra mod** — viết validator nhỏ quanh `contract` của devkit:
   đếm ID trùng, rà trait chưa định nghĩa (kiểu lỗi `Wild/Fearless` đang mở),
   rà story thiếu outcome branch.
4. **Clone phát triển game** — nếu muốn đóng góp upstream: sparse-checkout như
   cách báo cáo này đã làm, đọc `RENPY_DEVELOPMENT_NOTES.md` trước khi đụng
   save/worker, và nhớ ảnh nhân vật không có trên GitHub.

---

## Phụ lục: thuật ngữ & con số nhanh

| Thuật ngữ | Nghĩa ngắn |
|---|---|
| Daily story | Một "câu chuyện công việc" được roll mỗi ngày cho 1 worker ở 1 job |
| Target | Ngưỡng roll d100 (trung bình skill hiệu dụng ± điều chỉnh) |
| Comfort | "Lương" hằng ngày cho worker; cũng là chỉ số quyết định joy/regen |
| Rebelliousness | Mức chống đối; >80 có nguy cơ từ chối làm việc |
| Trait | Bộ cộng/trừ chỉ số, income multiplier, cap/min, hiệu ứng ngày, xung đột/hết hạn |
| Override | Thay toàn bộ 1 file JSON theo đúng path; pack cài sau thắng |
| Character pack | ZIP chỉ thêm nội dung mới (nhân vật/ảnh/trait/event/story) |
| `.fmproject.json` | Draft sửa được của devkit (kèm ảnh) — khác ZIP xuất bản |
| Uses | Điểm kinh nghiệm tích lũy để tăng skill |

**Con số kiểm chứng từ data (HEAD `3421a17`):** 205 traits · 194 items +
6 ingredients · 76 interactions · 275 events (250 + 25 recruit) · 218 base
daily stories + 308 relationship-extension stories · 8 buildings
(6 chính + Academy + Arena) · 16 monthly cards · 72 worker entries
(gồm biến thể SFW/NSFW và 4 monster templates) · ~647 file trong repo.

**Link nguồn:** [Field Guide](https://horologist1.github.io/fantasy-manager/guide/) ·
[Devkit](https://horologist1.github.io/fantasy-manager/devkit/) ·
[itch.io](https://clockwork-horologist.itch.io/fantasy-manager) ·
[GitHub](https://github.com/Horologist1/fantasy-manager) ·
[Devlog](https://clockwork-horologist.itch.io/fantasy-manager/devlog) ·
[Discord cộng đồng](https://discord.gg/P8ZjWNybqJ) (ghi trên trang itch.io)
