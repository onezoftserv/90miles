"""en.po is generated: a line written only there is lost the next time someone builds it."""
import importlib.util
import json
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]


class EnPo(unittest.TestCase):
    def test_the_catalog_is_what_its_word_list_builds(self) -> None:
        spec = importlib.util.spec_from_file_location("build_po", ROOT / "tools" / "text" / "build_po.py")
        build_po = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(build_po)
        words = json.loads(build_po.SOURCE.read_text(encoding="utf-8"))
        self.assertEqual(
            build_po.build(words).split("\n"),
            build_po.TARGET.read_text(encoding="utf-8").split("\n"),
            "write the words in tools/text/en_menus.json, then run tools/text/build_po.py",
        )


if __name__ == "__main__":
    unittest.main()
