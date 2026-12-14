"""Tests for gut_shard.py: CI's GUT shards together run every unit test script exactly once."""
import json
import pathlib
import tempfile
import unittest

import gut_shard

GAME = pathlib.Path(__file__).resolve().parents[2] / "game"


def _touch(root: pathlib.Path, relative: str) -> None:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("", encoding="utf-8")


class ScratchProject(unittest.TestCase):
    """A scratch project: four test scripts (one in a subfolder), a helper, a .uid and a stray."""

    def setUp(self) -> None:
        self._dir = tempfile.TemporaryDirectory()
        self.game = pathlib.Path(self._dir.name)
        for relative in [
            "tests/unit/test_b.gd", "tests/unit/test_a.gd", "tests/unit/test_a.gd.uid",
            "tests/unit/helper.gd", "tests/unit/deep/test_d.gd", "tests/unit/test_c.gd",
            "tests/manual/test_stray.gd",
        ]:
            _touch(self.game, relative)
        self.config = {
            "dirs": ["res://tests/unit/"], "include_subdirs": True, "prefix": "test_", "suffix": ".gd",
            "should_exit": True, "log_level": 1,
            "pre_run_script": "res://tests/hooks/pre_run.gd", "post_run_script": "res://tests/hooks/post_run.gd",
        }
        (self.game / ".gutconfig.json").write_text(json.dumps(self.config), encoding="utf-8")

    def tearDown(self) -> None:
        self._dir.cleanup()

    def test_it_collects_what_gut_collects_sorted(self) -> None:
        self.assertEqual(gut_shard.collect(self.game, self.config), [
            "res://tests/unit/deep/test_d.gd", "res://tests/unit/test_a.gd",
            "res://tests/unit/test_b.gd", "res://tests/unit/test_c.gd",
        ])

    def test_without_subfolders_it_keeps_to_the_folder(self) -> None:
        flat = dict(self.config, include_subdirs=False)
        self.assertNotIn("res://tests/unit/deep/test_d.gd", gut_shard.collect(self.game, flat))

    def test_the_shards_cover_every_script_once_and_differ_by_one_at_most(self) -> None:
        paths = [f"res://tests/unit/test_{n:03d}.gd" for n in range(23)]
        for count in range(1, 6):
            shards = [gut_shard.shard(paths, index, count) for index in range(1, count + 1)]
            joined = [path for part in shards for path in part]
            self.assertEqual(sorted(joined), paths, f"{count} shards")
            sizes = [len(part) for part in shards]
            self.assertLessEqual(max(sizes) - min(sizes), 1, f"{count} shards: {sizes}")

    def test_a_shard_that_does_not_exist_is_refused(self) -> None:
        for index, count in [(0, 3), (4, 3), (1, 0)]:
            with self.assertRaises(ValueError):
                gut_shard.shard(["res://tests/unit/test_a.gd"], index, count)

    def test_the_config_keeps_the_settings_and_hooks_and_lists_only_the_shard(self) -> None:
        tests = ["res://tests/unit/test_a.gd"]
        out = gut_shard.shard_config(self.config, tests)
        self.assertEqual(out["dirs"], [])
        self.assertEqual(out["tests"], tests)
        for key in ["prefix", "suffix", "should_exit", "log_level", "pre_run_script", "post_run_script"]:
            self.assertEqual(out[key], self.config[key], key)
        self.assertEqual(self.config["dirs"], ["res://tests/unit/"], "the project's config is left alone")

    def test_main_writes_the_shards_config(self) -> None:
        out = self.game / "shard.json"
        code = gut_shard.main(["--game", str(self.game), "--shard", "2", "--of", "3", "--out", str(out)])
        self.assertEqual(code, 0)
        written = json.loads(out.read_text(encoding="utf-8"))
        self.assertEqual(written["tests"], ["res://tests/unit/test_a.gd"])
        self.assertEqual(written["dirs"], [])

    def test_main_fails_when_it_finds_no_scripts_or_no_such_shard(self) -> None:
        out = self.game / "shard.json"
        self.assertEqual(gut_shard.main(["--game", str(self.game), "--shard", "4", "--of", "3", "--out", str(out)]), 2)
        empty = dict(self.config, prefix="nothing_")
        (self.game / ".gutconfig.json").write_text(json.dumps(empty), encoding="utf-8")
        self.assertEqual(gut_shard.main(["--game", str(self.game), "--shard", "1", "--of", "3", "--out", str(out)]), 1)
        self.assertFalse(out.exists())


class TheProject(unittest.TestCase):
    """The real game/.gutconfig.json: three shards run every test_*.gd under tests/unit once."""

    def test_three_shards_run_every_unit_test_script_once(self) -> None:
        config = json.loads((GAME / ".gutconfig.json").read_text(encoding="utf-8"))
        on_disk = sorted("res://" + path.relative_to(GAME).as_posix() for path in (GAME / "tests" / "unit").rglob("test_*.gd"))
        shards = [gut_shard.shard(gut_shard.collect(GAME, config), index, 3) for index in (1, 2, 3)]
        joined = [path for part in shards for path in part]
        self.assertGreater(len(on_disk), 100)
        self.assertEqual(sorted(joined), on_disk)
        self.assertEqual(len(joined), len(set(joined)))


if __name__ == "__main__":
    unittest.main()
