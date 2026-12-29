################################################################################
### PERSONAL TIME (Christmas update)
###
### Every 3-4 days, after the day transition, a short scene with one worker is
### shown before control returns to the hub. Unique workers each have their
### own scene in game/data/personal_time_scenes.json; everyone else draws from
### the shared generic pool (the upstream author's fuller 13-per-unique /
### 42-generic pools can drop additional entries into the same file without
### code changes).
###
### Scheduling state lives in store (fm_personal_time_last_day /
### fm_personal_time_interval / fm_personal_time_last_worker) so it persists
### in snapshots like other day-cycle state.
################################################################################

default fm_personal_time_last_day = 0
default fm_personal_time_interval = 3
default fm_personal_time_last_worker = None

init python:
    import json as _fm_json_pt
    import random as _fm_random_pt

    def _fm_personal_time_scenes():
        """Load (and session-cache) the Personal Time scene pools."""
        cached = renpy.session.get("fm_personal_time_scenes")
        if cached is not None:
            return cached
        data = {"unique": {}, "generic": []}
        try:
            with renpy.file("data/personal_time_scenes.json") as handle:
                raw = handle.read()
            if isinstance(raw, bytes):
                raw = raw.decode("utf-8", "replace")
            loaded = _fm_json_pt.loads(raw)
            if isinstance(loaded, dict):
                if isinstance(loaded.get("unique"), dict):
                    data["unique"] = loaded["unique"]
                if isinstance(loaded.get("generic"), list):
                    data["generic"] = [s for s in loaded["generic"] if isinstance(s, str) and s.strip()]
        except Exception as e:
            # Missing/broken scene data must never block the day transition.
            renpy.log(f"PERSONAL TIME: could not load scenes ({e}); feature idle.")
        renpy.session["fm_personal_time_scenes"] = data
        return data

    def fm_personal_time_due():
        """True when 3-4 days have passed since the last Personal Time scene."""
        try:
            roster = [w for w in (getattr(store, "workers", []) or []) if hasattr(w, "get") and w.get("name")]
            if not roster:
                return False
            last_day = int(getattr(store, "fm_personal_time_last_day", 0) or 0)
            interval = int(getattr(store, "fm_personal_time_interval", 3) or 3)
            # Day 1 of a new game is setup, not a routine day: never due.
            total_days = int(calculate_total_days())
            if total_days <= 1:
                return False
            return (total_days - last_day) >= max(1, interval)
        except Exception:
            return False

    def fm_personal_time_pick():
        """Choose (worker, scene_text): prefer an unshown unique worker.

        A unique worker (name present in the unique pool, excluding the last
        shown) gets their own scene; otherwise any roster worker draws from
        the generic pool with their name substituted.
        """
        scenes = _fm_personal_time_scenes()
        roster = [w for w in (getattr(store, "workers", []) or []) if hasattr(w, "get") and w.get("name")]
        if not roster:
            return (None, None)
        unique_pool = scenes.get("unique", {}) or {}
        last_worker = getattr(store, "fm_personal_time_last_worker", None)
        fresh_uniques = [
            w for w in roster
            if w.get("name") in unique_pool and w.get("name") != last_worker
        ]
        if fresh_uniques:
            worker = _fm_random_pt.choice(fresh_uniques)
            texts = [s for s in (unique_pool.get(worker.get("name")) or []) if isinstance(s, str) and s.strip()]
            if texts:
                return (worker, _fm_random_pt.choice(texts))
        any_uniques = [w for w in roster if w.get("name") in unique_pool]
        if any_uniques and _fm_random_pt.random() < 0.7:
            worker = _fm_random_pt.choice(any_uniques)
            texts = [s for s in (unique_pool.get(worker.get("name")) or []) if isinstance(s, str) and s.strip()]
            if texts:
                return (worker, _fm_random_pt.choice(texts))
        generic = scenes.get("generic", []) or []
        if not generic:
            return (None, None)
        worker = _fm_random_pt.choice(roster)
        text = _fm_random_pt.choice(generic).replace("{worker}", str(worker.get("name", "They")))
        return (worker, text)

    def fm_show_personal_time():
        """Show the due Personal Time scene and stamp the schedule.

        A quiet moment, not a full event: tiny morale gain, then the day
        continues. Never raises \u2014 failure simply skips the scene.
        """
        try:
            worker, text = fm_personal_time_pick()
            if worker is None or not text:
                return False
            try:
                if isinstance(worker.get("joy"), (int, float)):
                    worker["joy"] = max(0, min(100, worker["joy"] + 2))
                if isinstance(worker.get("relationship"), (int, float)):
                    worker["relationship"] = min(100, worker["relationship"] + 1)
            except Exception:
                pass
            store.fm_personal_time_last_worker = worker.get("name")
            store.fm_personal_time_last_day = int(calculate_total_days())
            store.fm_personal_time_interval = _fm_random_pt.choice((3, 3, 4))
            renpy.call_screen(
                "personal_time_card",
                worker_name=str(worker.get("name", "Someone")),
                scene_text=text,
            )
            return True
        except Exception as e:
            renpy.log(f"PERSONAL TIME: scene skipped ({e}).")
            return False

screen personal_time_card(worker_name=None, scene_text=None):
    modal True
    zorder 90
    add Solid("#00000099")

    frame:
        xalign 0.5
        yalign 0.5
        xsize 820
        background Transform("gui/Journalback.png", align=(0.5, 0.5))
        padding (50, 38)
        vbox:
            spacing 14
            xfill True
            label "PERSONAL TIME" xalign 0.5 style "header_style"
            if worker_name:
                text "[worker_name!q]" size font_size(26) color "#7a4b2a" bold True xalign 0.5
            if scene_text:
                text "[scene_text!q]" size font_size(24) color gui.journal_text_color text_align 0.0
            textbutton "Continue":
                style "fm_panel_button"
                xalign 0.5
                xsize 240
                ysize 46
                text_size font_size(24)
                action Return()
    key "K_BACKSPACE" action Return()
