# Christmas fixes & feature implementation — 29 December 2026

Built on upstream `Horologist1/fantasy-manager` @ `3421a17` (0.9.6.2t1),
driven by a real player session log (`log.txt`, 158,574 lines, 38 in-game
days, build 0.9.6.2) and its `traceback.txt`, plus the author's Christmas
update announcement. Every item below was cross-checked against the code
in this repo; nothing was taken on faith from the announcement.

## 1. Crash: recruitment flow `.get()` on a bool (traceback-verified)

`recruitment_flow.rpy:400` called `chosen_choice_data.get(...)` on the
value `True` (what a bare `Return()` yields in Ren'Py). Path: player presses
ESC during a recruitment choice → `config.rpy` `screen_close_actions`
returned a bare `Return()` → the flow only checked `is None` → crash to
desktop. The main event flow (`events.rpy`) already had the correct guard;
recruitment did not.

Fixes:

- `recruitment_flow.rpy`: non-dict result (other than the explicit
  examine-loop `None`) is treated as a polite dismissal, mirroring `events.rpy`.
- `config.rpy`: the ESC close action for `recruitment_choice_screen` now
  returns `{"_dismiss_recruitment": True}` instead of a bare `Return()`.
- `recruitment_functions.rpy`: `process_recruitment_choice` and
  `apply_recruitment_effects` hardened — any non-dict sentinel yields the
  polite-decline outcome instead of raising.

## 2. Log spam (~158k lines for 38 days)

Hot render/filter paths logged unconditionally. All are now opt-in via store
flags that default off; genuine data errors still warn (once per message).

| Source | Was | Now |
|---|---|---|
| `script.rpy` `evaluate_condition` | trace per call + `has_flag` dump of all flags | gated by `store.fm_verbose_condition_log`; flag-not-set (normal stage gating) silent |
| `script.rpy` `initialize_calendar` | "Calendar init (kept store)" on every condition eval | silent |
| `worker_interactions.rpy` | per-render "Filtering interactions…"/"✗ Skipped…" | removed |
| `events_logic.rpy` `_event_filter_log` | leaked when `config.developer` set; per-event "Checking event index…" | explicit opt-in only (`EVENT_FILTER_DEBUG` / `store.fm_verbose_event_filter_log`); per-event line removed |
| `event_visuals.rpy` | 87 unconditional `renpy.log` statements | single-statement calls gated by `store.fm_verbose_image_log` |

Note: `evaluate_condition`'s two helpers live **inside** the function on
purpose — contract tests extract it wholesale into a stub namespace.

## 3. Story-viewer / audio crash hardening

- `report_details` (end-of-day stories): a `.webm`/`.mp4` story image that
  Ren'Py cannot load (missing file, unsupported codec) now degrades to the
  static fallback instead of crashing the viewer. Safe Mode (below) also
  forces still images.
- Yvara gifts: reaching a stage affection threshold by gifts alone advanced
  `yvara_stage` past pending talks, making them unreachable. Stage-up now
  requires the current stage's talks to be done first (`yvara_complete.rpy`,
  `yvara_recalculate_stage`), so gifts can no longer skip stage talks.

## 4. Christmas features implemented

- **Lanista corruption thresholds** — `lanista_corruption_tier()`
  (`lanista_complete.rpy`): 20/40/55/70/85 → **15/25/35/45/55**. Tier ids,
  labels and traits unchanged.
- **Estimated success on the job card** — `job_selection` already computed
  the estimate for its hover tooltip; the card now also shows
  `Estimated Success: ~x%` (or `N/A`, or `—` for Rest) in both the
  assignable and role-full branches.
- **Adjust Comfort −/+ buttons** — the old 25px `game_menu_button` glyphs
  (+ before −) are now proper 48px `fm_panel_button` steppers, minus left,
  plus right.
- **Journal scroll hint** — a visible "scroll down ▼" text now sits beside
  the existing arrow while content remains below the fold
  (`tutorial_system.rpy`).
- **Batch Assign: Academy/Arena + seat preview** — batch infrastructure
  already existed for standard buildings. The building picker now also
  offers the Academy (once enrolled) and Arena (once unlocked), shows each
  building's current headcount, and the job picker shows
  `Name (active/limit)` per profession, disabling full roles. Counts mirror
  the single-assign screen (active holders only; auto-rest reservations
  never hold a seat).
- **Training: Sex & Special for same-gender pairs** — four new entries in
  `interactions_training.json`: `training_same_sex_ff/mm` and
  `training_same_special_ff/mm`, cloned from the hetero entries' structure
  and effects, with pair-correct text (no penetrative-role assumptions
  reused verbatim). FF/MM cells previously had Hand/Oral/Homo/BDSM/
  Striptease only.
- **Daily autosave, 2 recovery slots** — `fm_daily_autosave()`
  (`save_snapshot.rpy`) writes one rotating slot on page 7 via the normal
  `SnapshotFileSave` path (native save + JSON sidecar), called at the very
  start of `label next_day` — i.e. immediately before the day runs. The
  load screen gains a "Daily Autosave" button that jumps to page 7.
  Failures are logged and never block the day transition.
- **Safe Mode (Windows)** — `Fantasy_Manager_Safe_Mode.cmd` (repo root;
  copy next to the game `.exe`) sets `FM_SAFE_MODE=1`; `options.rpy` then
  disables sound/music/voice at define time, and Movie backgrounds
  (story viewer, event backgrounds) fall back to stills via
  `store.fm_safe_mode`.
- **Margarita & Snowdrop: politely decline** — both recruitment events gain
  a "Politely decline — but leave the door open." choice (no penalty, no
  recruit, worker can return later). Previously Margarita offered no
  decline at all, which made the crash above the only way out.
- **Snowdrop (new unique worker)** — the 0.9.6.2 build already had her
  events; the GitHub tree did not contain her worker/recruit definitions.
  Added: SFW + NSFW worker entries (defined traits only), the
  `event_recruit_snowdrop` recruitment event (3 hire terms + polite
  decline), three personal stages chained by timestamp flags, and a lore
  event — all following Margarita's schema. Art under `game/images/` is
  not in the upstream repo (gitignored there), so her portraits ship with
  the built game, same as every other worker here.
- **Personal Time** — new system (`game/scripts/core/personal_time.rpy` +
  `game/data/personal_time_scenes.json`): every 3–4 days, after the day
  transition, a short scene card shows with one worker (unique workers
  prefer their own scene; others draw from the generic pool), with a small
  morale gain. Scheduling state is snapshot-captured.

## 5. Honest status vs. the announcement

| Announcement item | Status in this build |
|---|---|
| Personal Time every 3–4 days; 13 own scenes per unique, shared pool of 42 | System live; starter content shipped (1 scene × 16 uniques, 8 generic). The file format accepts the author's full pools by dropping entries in — no code change needed. |
| Daily autosave 2 recovery slots | Done (page 7, slots 1–2, rotating). |
| Batch Assign jobs/Academy/Arena + seat preview | Done. |
| Estimated success on every job card | Done (also in the existing hover tooltip). |
| Gay/Lesbian Sex + Special training with same-gender manager | Done (FF/MM entries). |
| Safe Mode Windows `.cmd` | Done. |
| Lanista corruption 15/25/35/45/55 | Done. |
| Proper −/+ Adjust Comfort buttons | Done. |
| Journal reminds to scroll down | Done (text hint beside existing arrow). |
| Margarita/Snowdrop politely decline | Done. |
| Crash opening end-of-day stories | Hardened (unloadable videos degrade to stills). The provided log contains no such crash, so the exact original fault (likely an unloadable video/codec on the player's platform) is mitigated, not reproduced. |
| Audio crash handling | Safe Mode covers the sound-off escape hatch; the provided log shows no audio exception. |
| Gifts skipping Yvara stage talks | Fixed (stage-up requires current talks done). |
| Android mod importing | Already implemented in 0.9.6.2 (`tools/android/ModImportActivity.java`, `fm_mods/android_picker.py`, see `ANDROID_MOD_IMPORT_2026-09-10.md`); no change needed and none made. |

## 6. Tests

- New: `tests/test_christmas_update_contracts.py` (16 tests) — recruitment
  sentinels, condition-log gating, Lanista thresholds, Snowdrop data
  integrity, FF/MM training entries, Personal Time, autosave/Safe Mode
  wiring, batch Academy/Arena + preview, job-card estimate, comfort buttons.
- Full suite: **631 passed**, 11 skipped. The only failing nodes are the
  three font-metric tests in `test_font_floor_and_item_names.py`, which fail
  identically on pristine upstream HEAD in this sandbox (environment font
  metrics) — verified by stash comparison (before/after failing-node sets
  are identical). Two pre-existing failures were briefly introduced during
  development (snapshot coverage for the new defaults, arc-review fixture
  for Snowdrop's transitions, effect-key contract for the lore event,
  self-containment of `evaluate_condition`) and fixed as part of this work;
  the arc catalogue count in `test_event_presentation_contracts.py` was
  bumped 48 → 50 to register Snowdrop's two new transitions.

## 7. Known limitations

- Character art (`game/images/`) is not in the upstream Git repo and is not
  in this one either; new image keys (Snowdrop, FF/MM training branches)
  resolve through the game's existing fallbacks until art ships in a build.
- The provided `log.txt` is a single PC session; Android-specific crash
  paths could not be exercised here.
- `PermissionError` writing `recruitment_flow.rpyc` at startup appears in
  the log's first lines: Ren'Py recompiles `.rpy` when timestamps/cache are
  stale; on a read-only install this is noisy but non-fatal (the game
  continued). No code change — keep the install directory writable or ship
  precompiled `.rpyc`/`game/cache`.

## 8. Follow-up fix: role assignment from Examine Worker ended recruitment

Ren'Py ends the current interaction whenever a `Function(...)` action
returns a non-None value. `add_worker_to_building` and `set_worker_job`
return `True`/`False`, and the assignment buttons in `job_selection` /
`building_selection` called them bare. During recruitment the choice loop
waits on `call screen recruitment_choice_screen`; assigning a role to the
examined candidate therefore ended that interaction with `True`, which the
flow treated as a dismissal — `can_recruit_today` was consumed and the
player was jumped back to `tavern_screen`.

Fix: those five call sites now route through `_fm_void_call(...)`
(`script.rpy`), which runs the helper and discards its result, so the
interaction continues and closing Examine returns to the recruitment
choices with the day's quota intact. Python-level callers (batch assign,
upstream invariants tests) keep the original `True`/`False` contract.

Related cleanup: a candidate pre-assigned during Examine but never hired
would otherwise linger in a building's `assigned_servants` as a ghost.
`remove_unhired_candidate_from_buildings()` (`recruitment_functions.rpy`)
detaches such a candidate when recruitment ends; hired workers are never
touched. It runs in both flow exits (start + resume), before the
recruitment context is cleared.

## 9. Follow-up: Masochist defined at training's final step + crash diagnostics

Training resolves refuse → command → second refusal → **punished**, and
the acceptance roll (comfort bonus + 100 − rebelliousness) funnels
high-rebelliousness workers into that final step. The `punished` outcome
is training's only Masochist source (3% `trait_chance`), and the three
SFW entries (`training_sfw_service/_agility/_charm`) were the only ones
missing that definition. They now define the same 3% Masochist chance at
the final step; with NSFW content disabled the trait roll itself still
refuses NSFW traits, so this only takes effect when NSFW is enabled —
matching every other entry.

Intermittent hard crashes left no evidence: native crashes bypass
Ren'Py's `traceback.txt`, and `log.txt` is truncated on every launch (the
crash session's log is overwritten by the next run). `options.rpy` now
installs faulthandler plus sys/threading excepthooks appending to
`game/fm_crash.log`, which survives across sessions; the two remaining
ungated `Movie(...)` display sites in `screens.rpy` got the same
`fm_safe_mode` gate as the other three.
