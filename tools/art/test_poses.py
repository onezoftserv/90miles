"""Tests for the pose rules of design.md C1 (task 1.5), on fixture frames built here.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import unittest

import palette
import png
import poses
import rim

BLACK = (0, 0, 0)
OUTLINE_SET = [(0, 0, 0), (0x22, 0x20, 0x34), (0x45, 0x28, 0x3C), (0x32, 0x3C, 0x39)]


def figure(colour_seed, left=10, right=21, top=3, bottom=30):
    """A 32x32 walk frame: a body block with a light ring and a varied interior."""
    frame = png.blank(32, 32)
    for y in range(top, bottom + 1):
        for x in range(left, right + 1):
            ring = x in (left, right) or y in (top, bottom)
            colour = (0xEE, 0xC3, 0x9A) if ring else ((x * 7 + y * 3 + colour_seed) % 200 + 40, (y * 5) % 250, (x * 11) % 250)
            frame.set(x, y, colour + (255,))
    return frame


def shirt(colour_seed):
    """An overlay: wide rows 17-23 and narrow rows 24-26, so the crouch cut leaves new edges."""
    frame = png.blank(32, 32)
    for y in range(17, 27):
        left, right = (11, 20) if y <= 23 else (13, 18)
        for x in range(left, right + 1):
            frame.set(x, y, (0x5E, 0xF0, (0xBC + colour_seed) % 256, 255))
    return frame


def hair(colour_seed):
    frame = png.blank(32, 32)
    for y in range(1, 9):
        for x in range(11, 21):
            if y > 2 or 13 <= x <= 18:
                frame.set(x, y, (0x66 + colour_seed, 0x39, 0x31, 255))
    return frame


def walk_set(make):
    """Six walk frames per facing, each one different."""
    return {facing: [make(index + 10 * row) for index in range(poses.WALK_FRAMES)] for row, facing in enumerate(poses.FACINGS)}


def mask(image):
    return [[image.get(x, y)[3] > 0 for x in range(image.width)] for y in range(image.height)]


class CrouchRuleTest(unittest.TestCase):
    def test_crouch_deletes_exactly_rows_21_to_23_and_27_to_29(self):
        frame = png.blank(32, 32)
        for y in range(32):
            for x in range(32):
                frame.set(x, y, (y, 0, 0, 255))
        made = poses.apply_rule(poses.CROUCH, frame, "fixture", (6, 0))
        kept = sorted({made.get(x, y)[0] for y in range(32) for x in range(32) if made.get(x, y)[3] > 0})
        self.assertEqual(sorted(set(range(32)) - set(kept)), [21, 22, 23, 27, 28, 29])
        self.assertEqual(poses.CROUCH.deleted_rows, frozenset({21, 22, 23, 27, 28, 29}))
        for y in range(6):
            self.assertTrue(all(made.get(x, y)[3] == 0 for x in range(32)), f"row {y} is empty")
        self.assertEqual(made.get(5, 6)[0], 0, "rows above 21 drop 6 px")
        self.assertEqual(made.get(5, 26)[0], 20)
        self.assertEqual(made.get(5, 27)[0], 24, "rows 24-26 drop 3 px")
        self.assertEqual(made.get(5, 29)[0], 26)
        self.assertEqual(made.get(5, 30)[0], 30, "the feet row stays")
        self.assertEqual(made.get(5, 31)[0], 31)


class RuleErrorTest(unittest.TestCase):
    def test_a_rule_that_pushes_a_pixel_out_of_its_cell_names_the_part_and_the_cell(self):
        frame = png.blank(32, 32)
        frame.set(28, 10, (1, 2, 3, 255))  # turned clockwise and moved 8 px down: y = 28 + 8
        with self.assertRaises(poses.PoseError) as caught:
            poses.apply_rule(poses.TURN_DOWN, frame, "hair_9", (0, 3))
        self.assertIn("hair_9", str(caught.exception))
        self.assertIn("(0, 3)", str(caught.exception))
        self.assertIn("out of", str(caught.exception))

    def test_a_rule_that_drops_a_pixel_outside_its_deleted_rows_names_the_part_and_the_cell(self):
        careless = poses.Rule("careless crouch", lambda x, y: None if y in (10, 21) else (x, y), frozenset({21}))
        frame = png.blank(32, 32)
        frame.set(4, 21, (1, 2, 3, 255))
        poses.apply_rule(careless, frame, "body_man", (6, 1))  # row 21 is the rule's own
        frame.set(4, 10, (1, 2, 3, 255))
        with self.assertRaises(poses.PoseError) as caught:
            poses.apply_rule(careless, frame, "body_man", (6, 1))
        self.assertIn("body_man", str(caught.exception))
        self.assertIn("(6, 1)", str(caught.exception))
        self.assertIn("drops", str(caught.exception))

    def test_building_a_sheet_reports_the_cell_of_the_rule_that_failed(self):
        walk = walk_set(lambda seed: figure(seed))
        walk["down"][0].set(29, 15, (9, 9, 9, 255))  # pushed out by the downed turn
        with self.assertRaises(poses.PoseError) as caught:
            poses.build_sheet(walk, "body_wide")
        self.assertIn("body_wide", str(caught.exception))
        self.assertIn("(0, 3)", str(caught.exception))


class LayoutTest(unittest.TestCase):
    def test_the_sheet_follows_the_frame_layout(self):
        walk = walk_set(lambda seed: figure(seed))
        sheet = poses.build_sheet(walk, "body")
        self.assertEqual((sheet.width, sheet.height), (320, 128))
        for row, facing in enumerate(poses.FACINGS):
            for index in range(poses.WALK_FRAMES):
                self.assertEqual(poses.cell(sheet, index, row), walk[facing][index], f"walk {facing} {index}")
            for column, source in zip(poses.SWIM_COLUMNS, poses.SWIM_FROM):
                self.assertEqual(poses.cell(sheet, column, row), walk[facing][source], f"swim {facing} {column}")
        self.assertEqual(poses.cell(sheet, poses.DEAD_COLUMN, poses.DOWNED_ROW), poses.cell(sheet, poses.DOWNED_COLUMNS[0], poses.DOWNED_ROW))
        used = {(c.column, c.row) for c in poses.MADE_CELLS} | {(i, r) for r in range(3) for i in range(6)}
        self.assertEqual(len(used), 33)
        for row in range(4):
            for column in range(10):
                if (column, row) not in used:
                    self.assertTrue(poses.cell(sheet, column, row).is_empty(), f"unused cell ({column}, {row})")

    def test_downed_lies_the_body_down_and_keeps_the_head_upright_with_a_chest_lift(self):
        # art-sprite-polish D8: the rows from the neck down turn clockwise and drop as before; the
        # head block above the neck moves to their end unturned, so the face stays upright.
        walk = walk_set(lambda seed: figure(seed))
        sheet = poses.build_sheet(walk, "body")
        source = walk["down"][0]
        downed = poses.cell(sheet, 0, poses.DOWNED_ROW)
        lifted = poses.cell(sheet, 1, poses.DOWNED_ROW)
        dx, dy = poses.HEAD_SHIFT
        for y in range(32):
            for x in range(32):
                if y in poses.LIE_DELETED_ROWS:
                    continue
                if y < poses.NECK_ROW:
                    tx, ty = x + dx, y + dy
                else:
                    tx, ty = 31 - y, x + poses.DOWNED_DROP
                # every drawn pixel lands where the rule sends it (the map is not one-to-one over
                # the clear pixels: a clear head-row pixel can share a target with the turned body)
                if source.alpha(x, y):
                    self.assertEqual(downed.get(tx, ty), source.get(x, y), f"({x}, {y})")
        for y in range(31):
            for x in range(32):
                expected = downed.get(x, y + 1) if x in poses.CHEST_COLUMNS else downed.get(x, y)
                self.assertEqual(lifted.get(x, y), expected, f"({x}, {y})")


## balsero_art.tres water_row: the rows above it are drawn while swimming.
WATER_ROW = 19


class SwimBobTest(unittest.TestCase):
    """art-sprite-polish D1 (C19, SP3): the two swim frames bob above the water line."""

    def test_the_swim_cells_come_from_walk_frames_1_and_3(self):
        self.assertEqual(poses.SWIM_FROM, (1, 3), "walk 1 and 4 are both high steps; 1 and 3 bob")

    def test_the_tracked_body_sheets_two_swim_cells_differ_above_the_water_row(self):
        for name in ("body_man", "body_woman"):
            sheet = png.read_png(palette.ART / "characters" / "parts" / f"{name}.png")
            for row, facing in enumerate(poses.FACINGS):
                first = poses.cell(sheet, poses.SWIM_COLUMNS[0], row).crop(0, 0, poses.CELL, WATER_ROW)
                second = poses.cell(sheet, poses.SWIM_COLUMNS[1], row).crop(0, 0, poses.CELL, WATER_ROW)
                self.assertNotEqual(first.pixels, second.pixels, f"{name} swim {facing}: the two frames differ above the line")


class LyingPoseTest(unittest.TestCase):
    """art-sprite-polish D8 (C25, SP9): a downed or dead body lies along the ground, face upright."""

    def test_every_head_row_stays_one_row_so_the_eyes_stay_side_by_side(self):
        for y in range(poses.NECK_ROW):
            self.assertEqual(len({poses.LIE.mapping(x, y)[1] for x in range(poses.CELL)}), 1, f"head row {y}")
            self.assertEqual([poses.LIE.mapping(x, y)[0] - x for x in range(poses.CELL)], [poses.HEAD_SHIFT[0]] * poses.CELL)

    def test_the_neck_and_shoulder_rows_are_left_out_and_the_head_meets_the_body(self):
        self.assertEqual(poses.LIE.deleted_rows, poses.LIE_DELETED_ROWS)
        for y in poses.LIE_DELETED_ROWS:
            self.assertTrue(all(poses.LIE.mapping(x, y) is None for x in range(poses.CELL)), f"row {y}")
        body_end = poses.CELL - 1 - (max(poses.LIE_DELETED_ROWS) + 1)
        # se-te-ve-en-el-cuerpo: measured on the heads there are; the 7 that stood here was the hair's.
        for name in ("body_man", "body_woman"):
            standing = poses.cell(png.read_png(palette.ART / "characters" / "parts" / f"{name}.png"), 0, 0)
            head_left = min(x for y in range(poses.NECK_ROW) for x in range(poses.CELL) if standing.alpha(x, y))
            self.assertEqual(head_left, poses.HEAD_LEFT, name)
        self.assertEqual(poses.HEAD_LEFT + poses.HEAD_SHIFT[0], body_end + 1, "the head starts on the column after the body")

    def test_no_worn_figure_has_a_gap_between_its_head_and_its_shoulders(self):
        parts = palette.ART / "characters" / "parts"
        for name in poses.BODY_FIGURES:
            sheet = png.read_png(parts / f"{name}.png")
            for column in (*poses.DOWNED_COLUMNS, poses.DEAD_COLUMN):
                cell = poses.cell(sheet, column, poses.DOWNED_ROW)
                drawn = {x for y in range(poses.CELL) for x in range(poses.CELL) if cell.alpha(x, y)}
                self.assertEqual(drawn, set(range(min(drawn), max(drawn) + 1)), f"{name}, column {column}")

    def test_downed_breath_and_dead_are_made_by_the_lying_rule(self):
        rules = {(m.column, m.row): m.rules for m in poses.MADE_CELLS}
        self.assertEqual(rules[(poses.DOWNED_COLUMNS[0], poses.DOWNED_ROW)], (poses.LIE,))
        self.assertEqual(rules[(poses.DOWNED_COLUMNS[1], poses.DOWNED_ROW)], (poses.LIE_BREATH,))
        self.assertEqual(rules[(poses.DEAD_COLUMN, poses.DOWNED_ROW)], (poses.LIE,))

    def test_a_breath_lifts_the_chest_and_no_hat(self):
        # se-te-ve-en-el-cuerpo: a brim that lies over the shirt (column 11) stays when the shirt goes up.
        self.assertEqual(poses.LIE_BREATH.mapping(8, 12), poses.LIE.mapping(8, 12))
        self.assertEqual(poses.LIE.mapping(8, 12), (11, 25))
        self.assertEqual(poses.LIE_BREATH.mapping(12, 20), (11, 19))
        self.assertEqual(poses.LIE_BREATH.mapping(12, 30), poses.LIE.mapping(12, 30), "nor the feet")

    def test_the_tracked_lying_figures_are_wider_than_tall_on_the_same_feet_line(self):
        for name in ("body_man", "body_woman"):
            sheet = png.read_png(palette.ART / "characters" / "parts" / f"{name}.png")
            for column in (poses.DOWNED_COLUMNS[0], poses.DEAD_COLUMN):
                cell = poses.cell(sheet, column, poses.DOWNED_ROW)
                xs = [x for y in range(32) for x in range(32) if cell.alpha(x, y)]
                ys = [y for y in range(32) for x in range(32) if cell.alpha(x, y)]
                self.assertGreater(max(xs) - min(xs), max(ys) - min(ys), f"{name} column {column} lies wider than tall")
                self.assertEqual(max(ys), 30, f"{name} column {column}: the feet line, row 30, is kept")


class CompositeTest(unittest.TestCase):
    def test_each_rule_per_layer_then_composited_equals_the_rule_on_the_composite(self):
        body = walk_set(lambda seed: figure(seed))
        top = walk_set(shirt)
        head = walk_set(hair)
        per_layer = png.over(png.over(poses.build_sheet(body, "body"), poses.build_sheet(top, "shirt")), poses.build_sheet(head, "hair"))
        composite = {facing: [png.over(png.over(body[facing][i], top[facing][i]), head[facing][i]) for i in range(poses.WALK_FRAMES)] for facing in poses.FACINGS}
        self.assertEqual(per_layer, poses.build_sheet(composite, "composite"))


class InvariantAfterRimTest(unittest.TestCase):
    def setUp(self):
        self.body = rim.rim(poses.build_sheet(walk_set(lambda seed: figure(seed)), "body_fixture"), OUTLINE_SET, cell=32, outline=BLACK)
        self.overlay_raw = poses.build_sheet(walk_set(shirt), "shirt_fixture")
        self.overlay = rim.rim(self.overlay_raw, OUTLINE_SET, cell=32, over=self.body, outline=BLACK)

    def test_every_made_cell_keeps_the_rule_applied_to_its_walk_mask(self):
        for sheet in (self.body, self.overlay):
            for made in poses.MADE_CELLS:
                walk_cell = poses.cell(sheet, made.source_column, made.source_row)
                expected = poses.apply_rules(made.rules, walk_cell, "fixture", (made.column, made.row))
                self.assertEqual(mask(poses.cell(sheet, made.column, made.row)), mask(expected), f"cell ({made.column}, {made.row})")

    def test_the_invariant_holds_for_the_body_and_the_overlay_over_it(self):
        self.assertEqual(poses.invariant_problems(self.body, "body_fixture", OUTLINE_SET), [])
        self.assertEqual(poses.invariant_problems(self.overlay, "shirt_fixture", OUTLINE_SET, over=self.body), [])

    def test_a_crouch_cut_leaves_a_covered_edge_pixel_that_keeps_the_rules_colour(self):
        covered = []
        for made in poses.MADE_CELLS:
            if made.rules != (poses.CROUCH,):
                continue
            rect = poses.cell_rect(made.column, made.row)
            rimmed = poses.cell(self.overlay, made.column, made.row)
            raw = poses.cell(self.overlay_raw, made.column, made.row)
            body = poses.cell(self.body, made.column, made.row)
            for (x, y) in poses.edge_pixels(rimmed):
                if poses.is_covered(rimmed, body, x, y):
                    covered.append((rect, x, y))
                    self.assertEqual(rimmed.get(x, y), raw.get(x, y), "a covered edge keeps the rule's colour")
                else:
                    self.assertEqual(rimmed.get(x, y)[:3], BLACK)
        self.assertTrue(covered, "the fixture's crouch cut leaves covered edge pixels")

    def test_without_over_the_same_pixels_would_be_rimmed(self):
        alone = rim.rim(self.overlay_raw, OUTLINE_SET, cell=32, outline=BLACK)
        problems = poses.invariant_problems(alone, "shirt_fixture", OUTLINE_SET)
        self.assertEqual(problems, [])
        self.assertNotEqual(alone, self.overlay)

    def test_an_edge_pixel_that_is_not_an_outline_colour_is_reported(self):
        broken = self.body.copy()
        rect = poses.cell_rect(6, 0)
        x, y = poses.edge_pixels(poses.cell(self.body, 6, 0))[0]
        broken.set(rect[0] + x, rect[1] + y, (0xD9, 0xA0, 0x66, 255))
        problems = poses.invariant_problems(broken, "body_fixture", OUTLINE_SET)
        self.assertEqual(len(problems), 1)
        self.assertIn("body_fixture", problems[0])
        self.assertIn("(6, 0)", problems[0])


if __name__ == "__main__":
    unittest.main()


class BoyFigureTest(unittest.TestCase):
    """el-chama: the boy's figure is the grown one with three torso rows out, and his pose rules are
    the grown ones moved to his rows."""

    def _rows(self, rule, rows=range(32)):
        return {y: rule.mapping(0, y) for y in rows}

    def test_the_shrink_takes_three_torso_rows_out_one_higher_on_a_raised_frame(self):
        rest, raised = poses.SHRINKS[0], poses.SHRINKS[-1]
        self.assertEqual(poses.BOY_SHRINK_ROWS, frozenset({19, 21, 23}))
        self.assertEqual(rest.deleted_rows, frozenset({19, 21, 23}))
        self.assertEqual(raised.deleted_rows, frozenset({18, 20, 22}))
        self.assertEqual(rest.mapping(5, 3), (5, 6), "the head moves down 3 px")
        self.assertEqual(rest.mapping(5, 20), (5, 22))
        self.assertEqual(rest.mapping(5, 22), (5, 23))
        self.assertEqual(rest.mapping(5, 24), (5, 24), "the hem and below stay")
        self.assertEqual(rest.mapping(5, 30), (5, 30), "the feet stay")
        self.assertEqual(raised.mapping(5, 19), (5, 21))
        self.assertEqual(raised.mapping(5, 23), (5, 23))
        self.assertEqual(poses.WALK_BOBS, (0, -1, -1, 0, -1, -1))

    def test_his_crouch_deletes_his_lower_torso_row_and_the_grown_shorts_and_leg_rows(self):
        mapping = self._rows(poses.CROUCH_BOY)
        self.assertEqual({y for y, to in mapping.items() if to is None}, {23, 27, 28, 29})
        self.assertEqual(mapping[6], (0, 10), "his head goes down 4 px")
        self.assertEqual(mapping[22], (0, 26))
        self.assertEqual([mapping[y] for y in (24, 25, 26)], [(0, 27), (0, 28), (0, 29)])
        self.assertEqual(mapping[30], (0, 30), "on the same feet")

    def test_lying_his_head_block_moves_unturned_and_his_shorter_body_turns_to_meet_it(self):
        self.assertEqual(poses.BOY_NECK_ROW, 21)
        self.assertEqual(poses.LIE_BOY.mapping(12, 20), (15, 30), "his neck row lies on the feet line, as a grown one's")
        self.assertEqual(poses.LIE.mapping(12, 17), (15, 30))
        self.assertIsNone(poses.LIE_BOY.mapping(12, 21), "his shoulder row is left out")
        self.assertEqual(poses.LIE_BOY.mapping(12, 22), (11, 20), "his shoulders meet the head where a grown body's do")
        self.assertEqual(poses.LIE.mapping(12, 20), (11, 20))
        self.assertEqual(poses.LIE_BOY.mapping(12, 30), (3, 20), "his feet lie 2 px nearer the head")
        self.assertEqual(poses.LIE.mapping(12, 30), (1, 20))
        self.assertEqual(list(poses.BOY_CHEST_COLUMNS), [9, 10, 11])

    def test_each_figure_has_its_made_cells_and_an_unknown_one_is_refused(self):
        self.assertIs(poses.made_cells(), poses.MADE_CELLS)
        boy = poses.made_cells("boy")
        self.assertEqual([(m.column, m.row) for m in boy], [(m.column, m.row) for m in poses.MADE_CELLS])
        self.assertIn(poses.CROUCH_BOY, {rule for m in boy for rule in m.rules})
        self.assertNotIn(poses.CROUCH, {rule for m in boy for rule in m.rules})
        self.assertEqual(poses.BODY_FIGURES, {"body_man": "", "body_woman": "", "body_boy": "boy", "body_woman_panza": "panza"})
        with self.assertRaises(poses.PoseError):
            poses.made_cells("giant")

    def test_his_sheet_from_shrunk_grown_frames_keeps_his_invariant_and_not_the_grown_one(self):
        walk = {facing: [figure(i + 7 * row) for i in range(poses.WALK_FRAMES)] for row, facing in enumerate(poses.FACINGS)}
        boy_walk = poses.shrink_walk(walk, "fixture")
        sheet = rim.rim(poses.build_sheet(boy_walk, "fixture", "boy"), OUTLINE_SET, cell=poses.CELL, outline=BLACK)
        self.assertEqual(poses.invariant_problems(sheet, "fixture", OUTLINE_SET, figure="boy"), [])
        self.assertNotEqual(poses.invariant_problems(sheet, "fixture", OUTLINE_SET), [])
        top = next(y for y in range(32) if boy_walk["down"][0].alpha(15, y))
        self.assertEqual(top, 6, "the fixture's top row 3 is 3 px lower")


class PanzaFigureTest(unittest.TestCase):
    """la-panza: the panza figure is the grown one with a belly laid on its walk frames; her crouch
    keeps the belly on her lap, and she lies and breathes by the grown rules."""

    SKIN = (0xEE, 0xC3, 0x9A, 255)
    BELLY = (0x5E, 0xF0, 0xBC, 255)
    LINE = BLACK + (255,)

    def _walk(self, make=None):
        return {facing: [make(index) if make else png.blank(32, 32) for index in range(poses.WALK_FRAMES)] for facing in poses.FACINGS}

    def test_her_crouch_deletes_her_chest_rows_so_the_belly_rests_on_her_lap(self):
        mapping = {y: poses.CROUCH_PANZA.mapping(0, y) for y in range(32)}
        self.assertEqual(poses.PANZA_CROUCH_DELETED_ROWS, frozenset({19, 20, 21, 27, 28, 29}))
        self.assertEqual({y for y, to in mapping.items() if to is None}, {19, 20, 21, 27, 28, 29})
        self.assertEqual(mapping[6], (0, 12), "her head goes down 6 px")
        self.assertEqual(poses.CROUCH.mapping(0, 6), (0, 12), "as a grown one's")
        self.assertEqual(mapping[18], (0, 24))
        self.assertEqual([mapping[y] for y in (22, 23)], [(0, 25), (0, 26)], "the belly's top rows stay, on her lap")
        self.assertIsNone(poses.CROUCH.mapping(0, 22), "where a grown crouch drops them")
        self.assertEqual([mapping[y] for y in (24, 25, 26)], [poses.CROUCH.mapping(0, y) for y in (24, 25, 26)], "her knees come from the grown rows")
        self.assertEqual(mapping[30], (0, 30), "on the same feet")

    def test_she_lies_and_breathes_by_the_grown_rules(self):
        panza = poses.made_cells("panza")
        self.assertEqual([(m.column, m.row) for m in panza], [(m.column, m.row) for m in poses.MADE_CELLS])
        rules = {rule for m in panza for rule in m.rules}
        self.assertIn(poses.CROUCH_PANZA, rules)
        self.assertNotIn(poses.CROUCH, rules)
        self.assertIn(poses.LIE, rules)
        self.assertIn(poses.LIE_BREATH, rules)
        self.assertEqual(poses.BODY_FIGURES["body_woman_panza"], poses.PANZA)

    def test_an_around_bump_goes_round_an_arm_and_over_the_grown_outline(self):
        def body(index):
            frame = png.blank(32, 32)
            frame.set(19, 22 + poses.WALK_BOBS[index], self.LINE)
            frame.set(20, 22 + poses.WALK_BOBS[index], self.SKIN)
            return frame
        walk = self._walk()
        bump = {"side": ("around", [(19, 22, self.BELLY), (20, 22, self.BELLY), (21, 22, self.BELLY)])}
        made = poses.bump_walk(walk, "fixture", bump, self._walk(body), OUTLINE_SET)
        for index, frame in enumerate(made["side"]):
            y = 22 + poses.WALK_BOBS[index]
            with self.subTest(frame=index):
                self.assertEqual(frame.get(19, y), self.BELLY, "over the grown front's outline")
                self.assertEqual(frame.get(20, y)[3], 0, "never over an arm swung in front")
                self.assertEqual(frame.get(21, y), self.BELLY, "out in the open")
        self.assertEqual(made["down"], walk["down"], "a facing with no bump is the grown one")

    def test_an_around_bump_never_covers_the_parts_own_drawing(self):
        sleeve = (0x2B, 0xB8, 0x8A, 255)
        def part(index):
            frame = png.blank(32, 32)
            frame.set(19, 23 + poses.WALK_BOBS[index], sleeve)
            return frame
        made = poses.bump_walk(self._walk(part), "fixture", {"side": ("around", [(19, 23, self.BELLY)])}, self._walk(), OUTLINE_SET)
        for index, frame in enumerate(made["side"]):
            self.assertEqual(frame.get(19, 23 + poses.WALK_BOBS[index]), sleeve, f"frame {index}")

    def test_an_over_bump_lays_every_pixel_and_rides_each_frames_bob(self):
        shorts, hem = (0x8A, 0x6F, 0x30, 255), (0x15, 0x7A, 0x5C, 255)
        def part(index):
            frame = png.blank(32, 32)
            for y in (24, 25, 26):
                for x in range(14, 18):
                    frame.set(x, y, shorts)
            return frame
        made = poses.bump_walk(self._walk(part), "fixture", {"down": ("over", [(x, 25, hem) for x in range(14, 18)])}, self._walk(part), OUTLINE_SET)
        for index, frame in enumerate(made["down"]):
            y = 25 + poses.WALK_BOBS[index]
            with self.subTest(frame=index):
                self.assertEqual([frame.get(x, y) for x in range(14, 18)], [hem] * 4)
                self.assertEqual([frame.get(14, row) for row in (24, 25, 26) if row != y], [shorts, shorts])

    def test_a_bump_of_an_unknown_mode_or_off_the_frame_is_refused(self):
        with self.assertRaises(poses.PoseError):
            poses.bump_walk(self._walk(), "fixture", {"side": ("under", [(5, 5, self.LINE)])}, self._walk(), OUTLINE_SET)
        with self.assertRaises(poses.PoseError):
            poses.bump_walk(self._walk(), "fixture", {"side": ("over", [(5, 0, self.LINE)])}, self._walk(), OUTLINE_SET)

    def test_her_sheet_from_bumped_grown_frames_keeps_her_invariant_and_not_the_grown_one(self):
        walk = {facing: [figure(i + 7 * row) for i in range(poses.WALK_FRAMES)] for row, facing in enumerate(poses.FACINGS)}
        bumped = poses.bump_walk(walk, "fixture", {"side": ("around", [(22, 22, self.SKIN), (23, 22, self.LINE)])}, walk, OUTLINE_SET)
        sheet = rim.rim(poses.build_sheet(bumped, "fixture", "panza"), OUTLINE_SET, cell=poses.CELL, outline=BLACK)
        self.assertEqual(poses.invariant_problems(sheet, "fixture", OUTLINE_SET, figure="panza"), [])
        self.assertNotEqual(poses.invariant_problems(sheet, "fixture", OUTLINE_SET), [], "not the grown rules")
