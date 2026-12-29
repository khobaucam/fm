"""Contracts for the 2026-12-29 fixes + Christmas-update features.

Covers the crash root cause from the 0.9.6.2 traceback (a bare Return()
sentinel reaching the recruitment flow), the log-spam gates, Lanista
corruption thresholds, Snowdrop content, same-gender training entries,
Personal Time scenes, the daily autosave wiring, batch Academy/Arena
support, and the Safe Mode launcher hook.

Style follows the repo's existing contract tests: behaviour where the code
can be extracted into a stub namespace, source assertions where it cannot.
"""
import json
import re
import unittest
from pathlib import Path
from types import SimpleNamespace

ROOT = Path(__file__).resolve().parents[1]


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8-sig")


def load_json(rel):
    return json.loads(read(rel))


def extract_function(source, name, namespace):
    """Pull one `def name(...)` block (4-space indent) out of an init block."""
    lines = source.splitlines()
    start = next(i for i, ln in enumerate(lines) if ln.strip() == f"def {name}(" or ln.startswith(f"    def {name}("))
    indent = len(lines[start]) - len(lines[start].lstrip())
    block = []
    for ln in lines[start:]:
        if block and ln.strip() and (len(ln) - len(ln.lstrip())) <= indent:
            break
        block.append(ln[indent:] if len(ln) >= indent else ln)
    code = "\n".join(block)
    exec(code, namespace)
    return namespace[name]


class RecruitmentSentinelTests(unittest.TestCase):
    def test_bool_sentinel_is_a_polite_dismissal_not_a_crash(self):
        # The 2026-11-14 traceback: recruitment_flow called .get() on the
        # True returned by a bare Return() ESC-close. The Python entry point
        # must treat any non-dict sentinel as a dismissal.
        source = read("game/scripts/events/recruitment_functions.rpy")
        logs = []
        namespace = {
            "store": SimpleNamespace(workers=[]),
            "renpy": SimpleNamespace(log=logs.append),
            "skill_names": {},
        }
        fn = extract_function(source, "process_recruitment_choice", namespace)
        for sentinel in (True, False, None, "dismissed"):
            result = fn(sentinel, {"id": "event_recruit_test"}, {"name": "Test"})
            self.assertEqual(result["outcome"], "default", sentinel)
            self.assertIn("politely", result["message"], sentinel)

    def test_caller_guards_non_dict_before_get(self):
        flow = read("game/scripts/events/recruitment_flow.rpy")
        self.assertIn('if not hasattr(chosen_choice_data, "get"):', flow)

    def test_esc_close_returns_dismiss_dict_not_bare_return(self):
        config = read("game/scripts/config.rpy")
        self.assertIn('"recruitment_choice_screen": Return({"_dismiss_recruitment": True})', config)


class ConditionLogGateTests(unittest.TestCase):
    def test_flag_not_set_is_silent_and_false(self):
        source = read("game/scripts/script.rpy")
        logs = []
        namespace = {
            "store": SimpleNamespace(event_flags={}, current_day=5, current_month=1, current_year=1),
            "initialize_calendar": lambda: None,
            "calculate_total_days": lambda: 5,
            "renpy": SimpleNamespace(log=logs.append),
            "month_names": ["", "Jan"],
        }
        fn = extract_function(source, "evaluate_condition", namespace)
        self.assertFalse(fn("after_days_from_flag:some_personal_stage_1_at,5"))
        self.assertEqual(logs, [], "expected stage-gate checks to stay out of the player log")


class LanistaThresholdTests(unittest.TestCase):
    def test_christmas_thresholds(self):
        source = read("game/scripts/lanista/lanista_complete.rpy")
        fn_src = source[source.index("def lanista_corruption_tier"):]
        fn_src = fn_src[:fn_src.index("\n    def ")]
        for threshold in ("< 15", "< 25", "< 35", "< 45", "< 55"):
            self.assertIn(threshold, fn_src)
        for old in ("< 20", "< 40", "< 70", "< 85"):
            self.assertNotIn(old, fn_src)


class SnowdropContentTests(unittest.TestCase):
    def test_worker_defined_in_both_modes_with_real_traits(self):
        trait_names = set()
        for path in (ROOT / "game/data/traits").glob("*.json"):
            payload = json.loads(path.read_text(encoding="utf-8"))
            for trait in payload if isinstance(payload, list) else payload.get("traits", []):
                if isinstance(trait, dict):
                    trait_names.add(trait.get("name"))
        for rel in ("game/data/workers/workers_sfw_unique.json",
                    "game/data/workers/workers_nsfw_unique.json"):
            workers = json.loads(read(rel))
            snow = [w for w in workers if w.get("name") == "Snowdrop"]
            self.assertEqual(len(snow), 1, rel)
            for trait in snow[0].get("traits", []):
                self.assertIn(trait, trait_names, f"{rel}: undefined trait {trait}")

    def test_recruit_event_has_polite_decline(self):
        events = load_json("game/data/events/recruit/event_recruit_unique_workers.json")
        snow = next(e for e in events if e.get("id") == "event_recruit_snowdrop")
        options = [c.get("option", "") for c in snow["choices"]]
        self.assertTrue(any(o.startswith("Politely decline") for o in options))
        marg = next(e for e in events if e.get("id") == "event_recruit_margarita")
        self.assertTrue(any(c.get("option", "").startswith("Politely decline") for c in marg["choices"]))

    def test_personal_stages_chain_flags(self):
        events = load_json("game/data/events/events_character_arcs_sfw.json")
        by_id = {e.get("id"): e for e in events}
        self.assertEqual(by_id["snowdrop_personal_stage_1"]["conditions"]["start_when"], "has_worker:Snowdrop")
        self.assertIn("snowdrop_personal_stage_1_at", by_id["snowdrop_personal_stage_2"]["conditions"]["start_when"])
        self.assertIn("snowdrop_personal_stage_2_at", by_id["snowdrop_personal_stage_3"]["conditions"]["start_when"])


class SameGenderTrainingTests(unittest.TestCase):
    def test_ff_mm_sex_and_special_exist(self):
        entries = {e.get("id"): e for e in load_json("game/data/interactions/interactions_training.json")}
        expectations = {
            "training_same_sex_ff": ("FF", "female", "female", "Sex"),
            "training_same_sex_mm": ("MM", "male", "male", "Sex"),
            "training_same_special_ff": ("FF", "female", "female", "Special"),
            "training_same_special_mm": ("MM", "male", "male", "Special"),
        }
        for entry_id, (pair, gf, wg, skill) in expectations.items():
            entry = entries[entry_id]
            self.assertEqual(entry["training_pair"], pair, entry_id)
            self.assertEqual(entry["gender_filter"], gf, entry_id)
            self.assertEqual(entry["worker_gender"], wg, entry_id)
            self.assertEqual(entry["training_skill"], skill, entry_id)


class PersonalTimeTests(unittest.TestCase):
    def test_scenes_file_shape(self):
        scenes = load_json("game/data/personal_time_scenes.json")
        self.assertIn("Margarita", scenes["unique"])
        self.assertIn("Snowdrop", scenes["unique"])
        self.assertGreaterEqual(len(scenes["generic"]), 8)
        for texts in scenes["unique"].values():
            self.assertTrue(texts)

    def test_schedule_and_screen_wired(self):
        code = read("game/scripts/core/personal_time.rpy")
        self.assertIn("def fm_personal_time_due", code)
        self.assertIn("screen personal_time_card", code)
        flow = read("game/scripts/main_flow.rpy")
        self.assertIn("fm_show_personal_time()", flow)


class AutosaveAndSafeModeTests(unittest.TestCase):
    def test_daily_autosave_wiring(self):
        snap = read("game/scripts/save_snapshot.rpy")
        self.assertIn("def fm_daily_autosave", snap)
        self.assertIn('persistent._file_page = "7"', snap)
        self.assertIn('"fm_personal_time_last_day": 0', snap)
        flow = read("game/scripts/main_flow.rpy")
        self.assertIn("fm_daily_autosave()", flow)
        screens = read("game/scripts/core/screens.rpy")
        self.assertIn("FilePage(7)", screens)

    def test_safe_mode_hook_and_launcher(self):
        options = read("game/scripts/core/options.rpy")
        self.assertIn("FM_SAFE_MODE", options)
        self.assertTrue((ROOT / "Fantasy_Manager_Safe_Mode.cmd").exists())


class BatchAssignTests(unittest.TestCase):
    def test_academy_arena_and_seat_preview(self):
        code = read("game/scripts/core/gameplay_improvements.rpy")
        self.assertIn("def batch_picker_buildings", code)
        self.assertIn("def batch_job_seat_preview", code)
        self.assertIn('_type_id == "academy"', code)
        self.assertIn('_type_id == "arena"', code)
        ui = read("game/scripts/core/gameplay_improvements_ui.rpy")
        self.assertIn("batch_picker_buildings()", ui)
        self.assertIn("batch_job_seat_preview", ui)


class ComfortAndJobCardTests(unittest.TestCase):
    def test_job_card_shows_estimated_success(self):
        screens = read("game/scripts/core/screens.rpy")
        self.assertIn("Estimated Success: [_est_line]", screens)

    def test_comfort_steppers_are_panel_buttons(self):
        screens = read("game/scripts/core/screens.rpy")
        block = screens[screens.index('text "Adjust Comfort:"'):]
        block = block[:block.index("Maximum Comfort Reached")]
        self.assertEqual(block.count('style "fm_panel_button"'), 2)
        self.assertLess(block.index('textbutton "-"'), block.index('textbutton "+"'))


class RecruitmentExamineAssignmentTests(unittest.TestCase):
    """Assigning a role from Examine Worker must not end recruitment.

    Ren'Py ends the current interaction when a Function action returns a
    non-None value. add_worker_to_building/set_worker_job return
    True/False, so mid-recruitment assignment handed True to the
    `call screen` running recruitment_choice_loop; the flow read that as
    a dismissal, consumed the day's recruit quota and jumped to the
    tavern. The screen call sites now discard the result via
    _fm_void_call, and an unhired candidate pre-assigned to a building is
    scrubbed when recruitment ends without a hire.
    """

    def test_void_call_discards_function_result(self):
        source = read("game/scripts/script.rpy")
        namespace = {}
        fn = extract_function(source, "_fm_void_call", namespace)
        calls = []

        def fake(*args, **kwargs):
            calls.append((args, kwargs))
            return True

        self.assertIsNone(fn(fake, "worker", "Building 1", job="dealer"))
        self.assertEqual(calls, [(("worker", "Building 1"), {"job": "dealer"})])
        self.assertIsNone(fn(fake))
        with self.assertRaises(ZeroDivisionError):
            fn(lambda: 1 / 0)

    def test_assignment_sites_wrap_result_returning_helpers(self):
        source = read("game/scripts/core/screens.rpy")
        self.assertNotRegex(
            source, r"Function\((?:add_worker_to_building|set_worker_job),"
        )
        self.assertEqual(source.count("Function(_fm_void_call, add_worker_to_building,"), 3)
        self.assertEqual(source.count("Function(_fm_void_call, set_worker_job,"), 2)

    def test_unhired_candidate_scrubbed_from_buildings(self):
        source = read("game/scripts/events/recruitment_functions.rpy")
        candidate = {"name": "Cand"}
        other = {"name": "Other"}
        building = {
            "assigned_servants": [candidate, other],
            "servant_jobs": {"Cand": "dealer", "Other": "rest"},
        }
        store = SimpleNamespace(
            current_recruitment_worker=candidate,
            workers=[],
            available_buildings={"Building 1": building},
        )
        namespace = {"store": store}
        extract_function(source, "_recruitment_worker_already_hired", namespace)
        fn = extract_function(source, "remove_unhired_candidate_from_buildings", namespace)
        fn()
        self.assertEqual(building["assigned_servants"], [other])
        self.assertEqual(building["servant_jobs"], {"Other": "rest"})

    def test_hired_worker_is_never_scrubbed(self):
        source = read("game/scripts/events/recruitment_functions.rpy")
        roster_worker = {"name": "Cand"}
        building = {
            "assigned_servants": [roster_worker],
            "servant_jobs": {"Cand": "dealer"},
        }
        store = SimpleNamespace(
            current_recruitment_worker=roster_worker,
            workers=[roster_worker],
            available_buildings={"Building 1": building},
        )
        namespace = {"store": store}
        extract_function(source, "_recruitment_worker_already_hired", namespace)
        fn = extract_function(source, "remove_unhired_candidate_from_buildings", namespace)
        fn()
        self.assertEqual(building["assigned_servants"], [roster_worker])
        self.assertEqual(building["servant_jobs"], {"Cand": "dealer"})

    def test_flow_scrubs_candidate_before_ending_recruitment(self):
        source = read("game/scripts/events/recruitment_flow.rpy")
        self.assertEqual(source.count("remove_unhired_candidate_from_buildings()"), 2)
        scrub_at = source.rfind("remove_unhired_candidate_from_buildings()")
        clear_at = source.index('clear_restricted_recruitment_context("resume_complete")')
        # Resume path must scrub while current_recruitment_worker is still set.
        self.assertLess(scrub_at, clear_at)


class TrainingMasochistFinalStepTests(unittest.TestCase):
    """Masochist must be defined at training's final step for high rebels.

    The flow is refuse -> command -> second refusal -> punished, and the
    acceptance roll (comfort bonus + 100 - rebelliousness) funnels
    high-rebelliousness workers into that final punished outcome. It is
    training's only Masochist source (trait_chance); every real training
    entry must define it there, and the roll must actually grant it.
    """

    def test_every_entry_defines_masochist_at_final_step(self):
        entries = load_json("game/data/interactions/interactions_training.json")
        checked = 0
        for entry in entries:
            if entry.get("id") == "_training_flow_copy":
                continue
            checked += 1
            punished = (entry.get("training_results") or {}).get("punished") or {}
            chances = punished.get("trait_chance") or []
            mas = next((c for c in chances if str(c.get("trait")) == "Masochist"), None)
            self.assertIsNotNone(mas, entry.get("id"))
            self.assertGreater(int(mas.get("chance_percent", 0)), 0, entry.get("id"))
        self.assertEqual(checked, 29)

    def test_trait_roll_grants_masochist_on_hit(self):
        source = read("game/scripts/workers/worker_training.rpy")
        granted = []

        def add_trait_with_duration(worker, name, duration):
            worker.setdefault("traits", []).append(name)
            granted.append((name, duration))

        worker = {"name": "Test", "traits": []}
        namespace = {
            "store": SimpleNamespace(add_trait_with_duration=add_trait_with_duration),
            "renpy": SimpleNamespace(
                random=SimpleNamespace(randint=lambda lo, hi: lo),
                log=lambda *a: None,
            ),
            "training_resolve_worker": lambda w: w,
            "content_object_is_restricted": lambda tdef: False,
            "persistent": SimpleNamespace(nsfw_enabled=True),
        }
        extract_function(source, "training_trait_chance_entry_name", namespace)
        extract_function(source, "_worker_has_trait_named", namespace)
        fn = extract_function(source, "training_try_trait_chances", namespace)
        changes = {}
        fn(worker, [{"trait": "Masochist", "chance_percent": 3}], changes)
        self.assertEqual(granted, [("Masochist", 0)])
        self.assertEqual(changes.get("traits_from_training"), ["Masochist"])
        self.assertIn("Masochist", worker["traits"])


class CrashDiagnosticsTests(unittest.TestCase):
    """Intermittent hard crashes must leave evidence behind.

    Native crashes bypass Ren'Py's traceback.txt and log.txt is truncated
    on every launch, so options.rpy installs faulthandler + excepthooks
    appending to fm_crash.log, and every Movie display site stays behind
    the fm_safe_mode gate.
    """

    def test_options_installs_faulthandler_and_excepthooks(self):
        source = read("game/scripts/core/options.rpy")
        self.assertIn("faulthandler.enable", source)
        self.assertIn("fm_crash.log", source)
        self.assertIn("_fm_sys.excepthook = _fm_excepthook", source)
        self.assertIn("_fm_threading.excepthook = _fm_thread_excepthook", source)

    def test_every_movie_site_is_safe_mode_gated(self):
        for rel in ("game/scripts/core/screens.rpy", "game/scripts/events/events.rpy"):
            lines = read(rel).splitlines()
            for i, line in enumerate(lines):
                if "Movie(" not in line:
                    continue
                window = lines[max(0, i - 2):i]
                self.assertTrue(
                    any("fm_safe_mode" in w for w in window),
                    "%s:%d Movie site is not gated by fm_safe_mode" % (rel, i + 1),
                )


if __name__ == "__main__":
    unittest.main()
