class_name PoseRules
extends RefCounted
## Test helper: the frame layout and the pose rules of design.md C1, copied from tools/art/poses.py
## so CI checks the made part sheets without the packs (task 5.3).
##
## The frame layout is a 320x128 sheet of 10x4 cells of 32x32. Rows 0-2 are the down, side
## (facing right) and up facings, with walk in columns 0-5 (idle is column 0), crouch in 6-7 and
## swim in 8-9; row 3 holds downed in columns 0-1 and dead in column 2. Each made cell comes from a
## walk cell by its rules:
## - crouch, from walk frames 0 and 1: frame rows 21-23 and 27-29 deleted, rows above 21 down
##   6 px, rows 24-26 down 3 px, the feet row 30 kept;
## - swim: copies of walk frames 1 and 3 (art-sprite-polish D1: a 1 px bob above the line);
## - downed (art-sprite-polish D8, LIE): from the down-facing walk frame 0, the rows below the
##   shoulders (20 on) turned 90 degrees clockwise ((x, y) -> (31 - y, x)) and moved 8 px down, the
##   head block with its neck row (rows 0-17) moved by (3, 13) unturned, and the shoulder rows 18-19
##   left out; its second frame lifts the turned body's columns 7-11 (the chest) by 1 px, not the hair or the
##   hat over them (se-te-ve-en-el-cuerpo);
## - dead: downed frame 0.

const CELL: int = 32
const SHEET_SIZE: Vector2i = Vector2i(320, 128)
const FACING_ROWS: int = 3
const WALK_FRAMES: int = 6
const CROUCH_DELETED_ROWS: Array[int] = [21, 22, 23, 27, 28, 29]
const DOWNED_DROP: int = 8
const NECK_ROW: int = 18
const LIE_DELETED_ROWS: Array[int] = [18, 19]
const HEAD_SHIFT: Vector2i = Vector2i(3, 13)
const CHEST_FIRST: int = 7
const CHEST_LAST: int = 11
const NEIGHBOURS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Pose family -> its cells (column, row) on the layout.
const FAMILIES: Array[StringName] = [&"walk", &"crouch", &"swim", &"downed", &"dead"]
## el-chama: the boy's figure (Yunior's), copied from tools/art/poses.py. His walk frames are a grown
## part's with three torso rows taken out (BOY_SHRINK_ROWS on a frame at rest, one row higher on a
## raised one, WALK_BOBS), everything above them down; his pose rules are the grown ones moved to his
## rows: the crouch deletes rows 23 and 27-29, rows above 23 down 4 px and rows 24-26 down 3 px; lying,
## his head block (rows 0-20) moves by (3, 10) unturned, his neck row 21 is left out, and the rows
## below turn to (33 - y, x + 8); the breath frame lifts columns 9-11.
const BOY: StringName = &"boy"
const WALK_BOBS: Array[int] = [0, -1, -1, 0, -1, -1]
const BOY_SHRINK_ROWS: Array[int] = [19, 21, 23]
const BOY_CROUCH_DELETED_ROWS: Array[int] = [23, 27, 28, 29]
const BOY_NECK_ROW: int = 21
const BOY_LIE_DELETED_ROWS: Array[int] = [21]
const BOY_HEAD_SHIFT: Vector2i = Vector2i(3, 10)
const BOY_TURN_END: int = 33
const BOY_CHEST_FIRST: int = 9
const BOY_CHEST_LAST: int = 11
## la-panza: the figure of a woman seven months pregnant (Marisol's), copied from tools/art/poses.py.
## Her walk frames are a grown part's with the recipe's belly laid on (moved by each frame's bob); her
## rules are the grown ones but for the crouch, which deletes the chest rows 19-21 and 27-29, moves
## rows above 19 down 6 px and rows 22-26 down 3 px, so she sits with her belly on her lap.
const PANZA: StringName = &"panza"
const PANZA_CROUCH_DELETED_ROWS: Array[int] = [19, 20, 21, 27, 28, 29]

enum Rule { CROUCH, TURN_DOWN, LIE_BREATH, LIE, CROUCH_BOY, LIE_BOY, LIE_BREATH_BOY, SHRINK_REST, SHRINK_RAISED, CROUCH_PANZA }


## The cells of a pose family on the frame layout.
static func cells(family: StringName) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	match family:
		&"walk":
			for row: int in FACING_ROWS:
				for column: int in WALK_FRAMES:
					found.append(Vector2i(column, row))
		&"crouch":
			for row: int in FACING_ROWS:
				found.append_array([Vector2i(6, row), Vector2i(7, row)] as Array[Vector2i])
		&"swim":
			for row: int in FACING_ROWS:
				found.append_array([Vector2i(8, row), Vector2i(9, row)] as Array[Vector2i])
		&"downed":
			found.append_array([Vector2i(0, 3), Vector2i(1, 3)] as Array[Vector2i])
		&"dead":
			found.append(Vector2i(2, 3))
	return found


## Every used cell (33).
static func used_cells() -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for family: StringName in FAMILIES:
		found.append_array(cells(family))
	return found


## Each rule-made cell of a figure: {cell, source (the walk cell), rules}. Empty `figure` is the
## grown one; BOY is the boy's (el-chama); PANZA keeps the grown rules but its own crouch (la-panza).
static func made_cells(figure: StringName = &"") -> Array[Dictionary]:
	var crouch: Rule = Rule.CROUCH_BOY if figure == BOY else (Rule.CROUCH_PANZA if figure == PANZA else Rule.CROUCH)
	var lie: Rule = Rule.LIE_BOY if figure == BOY else Rule.LIE
	var breath: Rule = Rule.LIE_BREATH_BOY if figure == BOY else Rule.LIE_BREATH
	var made: Array[Dictionary] = []
	for row: int in FACING_ROWS:
		made.append({"cell": Vector2i(6, row), "source": Vector2i(0, row), "rules": [crouch]})
		made.append({"cell": Vector2i(7, row), "source": Vector2i(1, row), "rules": [crouch]})
		made.append({"cell": Vector2i(8, row), "source": Vector2i(1, row), "rules": []})
		made.append({"cell": Vector2i(9, row), "source": Vector2i(3, row), "rules": []})
	made.append({"cell": Vector2i(0, 3), "source": Vector2i(0, 0), "rules": [lie]})
	made.append({"cell": Vector2i(1, 3), "source": Vector2i(0, 0), "rules": [breath]})
	made.append({"cell": Vector2i(2, 3), "source": Vector2i(0, 0), "rules": [lie]})
	return made


## Where a rule sends the pixel at `at` of a 32x32 cell; (-1, -1) for a deleted row.
static func map_pixel(rule: Rule, at: Vector2i) -> Vector2i:
	match rule:
		Rule.CROUCH:
			if CROUCH_DELETED_ROWS.has(at.y):
				return Vector2i(-1, -1)
			if at.y < 21:
				return at + Vector2i(0, 6)
			if at.y < 27:
				return at + Vector2i(0, 3)
			return at
		Rule.TURN_DOWN:
			return Vector2i(CELL - 1 - at.y, at.x + DOWNED_DROP)
		Rule.LIE_BREATH:
			var laid: Vector2i = map_pixel(Rule.LIE, at)
			return laid + Vector2i(0, -1) if at.y >= NECK_ROW and laid.x >= CHEST_FIRST and laid.x <= CHEST_LAST else laid
		Rule.LIE:
			if LIE_DELETED_ROWS.has(at.y):
				return Vector2i(-1, -1)
			if at.y < NECK_ROW:
				return at + HEAD_SHIFT
			return Vector2i(CELL - 1 - at.y, at.x + DOWNED_DROP)
		Rule.CROUCH_BOY:
			if BOY_CROUCH_DELETED_ROWS.has(at.y):
				return Vector2i(-1, -1)
			if at.y < 23:
				return at + Vector2i(0, 4)
			if at.y < 27:
				return at + Vector2i(0, 3)
			return at
		Rule.LIE_BOY:
			if BOY_LIE_DELETED_ROWS.has(at.y):
				return Vector2i(-1, -1)
			if at.y < BOY_NECK_ROW:
				return at + BOY_HEAD_SHIFT
			return Vector2i(BOY_TURN_END - at.y, at.x + DOWNED_DROP)
		Rule.LIE_BREATH_BOY:
			var laid_boy: Vector2i = map_pixel(Rule.LIE_BOY, at)
			return laid_boy + Vector2i(0, -1) if at.y >= BOY_NECK_ROW and laid_boy.x >= BOY_CHEST_FIRST and laid_boy.x <= BOY_CHEST_LAST else laid_boy
		Rule.CROUCH_PANZA:
			if PANZA_CROUCH_DELETED_ROWS.has(at.y):
				return Vector2i(-1, -1)
			if at.y < 19:
				return at + Vector2i(0, 6)
			if at.y < 27:
				return at + Vector2i(0, 3)
			return at
		Rule.SHRINK_REST, Rule.SHRINK_RAISED:
			var bob: int = 0 if rule == Rule.SHRINK_REST else -1
			var below: int = 0
			for row: int in BOY_SHRINK_ROWS:
				if at.y == row + bob:
					return Vector2i(-1, -1)
				if row + bob > at.y:
					below += 1
			return at + Vector2i(0, below)
	return at


## A 32x32 cell with `rules` applied in turn (a pixel pushed out of the cell is dropped; the
## Python builder refuses such a part).
static func apply(rules: Array, frame: Image) -> Image:
	var current: Image = frame
	for rule: Rule in rules:
		var out: Image = Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
		for y: int in CELL:
			for x: int in CELL:
				var pixel: Color = current.get_pixel(x, y)
				if pixel.a8 == 0:
					continue
				var to: Vector2i = map_pixel(rule, Vector2i(x, y))
				if to.x >= 0 and to.x < CELL and to.y >= 0 and to.y < CELL:
					out.set_pixelv(to, pixel)
		current = out
	return current


static func cell_image(sheet: Image, cell: Vector2i) -> Image:
	var region: Image = sheet.get_region(Rect2i(cell * CELL, Vector2i(CELL, CELL)))
	if region.get_format() != Image.FORMAT_RGBA8:
		region.convert(Image.FORMAT_RGBA8)
	return region


## Opaque pixels of a 32x32 frame with a transparent 4-neighbour or one outside the frame.
static func edges(frame: Image) -> Dictionary:
	var found: Dictionary = {}
	for y: int in CELL:
		for x: int in CELL:
			if frame.get_pixel(x, y).a8 > 0 and not open_sides(frame, Vector2i(x, y)).is_empty():
				found[Vector2i(x, y)] = true
	return found


static func open_sides(frame: Image, at: Vector2i) -> Array[Vector2i]:
	var sides: Array[Vector2i] = []
	for step: Vector2i in NEIGHBOURS:
		var next: Vector2i = at + step
		if next.x < 0 or next.y < 0 or next.x >= CELL or next.y >= CELL or frame.get_pixelv(next).a8 == 0:
			sides.append(next)
	return sides


## An overlay's edge pixel whose every open side is opaque in the body frame.
static func is_covered(frame: Image, body: Image, at: Vector2i) -> bool:
	var sides: Array[Vector2i] = open_sides(frame, at)
	if sides.is_empty():
		return false
	for side: Vector2i in sides:
		if side.x < 0 or side.y < 0 or side.x >= CELL or side.y >= CELL or body.get_pixelv(side).a8 == 0:
			return false
	return true


## design.md C1's invariant on a finished part sheet, one line per problem naming the part and
## the cell: each made cell's alpha mask equals its rules applied to its walk cell's mask; a pixel
## interior both in its walk source and in the made cell keeps the rule's colour; every exposed
## edge pixel is an outline colour (`outline`, RGB keys), where, with `body`, an overlay's edge
## pixel whose open sides the body covers is not exposed. `exempt` holds the hand-fix pixels as
## Vector4i(column, row, x, y), skipped by every test.
static func invariant_problems(sheet: Image, part: String, outline: Dictionary, body: Image = null, exempt: Dictionary = {}, figure: StringName = &"") -> PackedStringArray:
	var problems: PackedStringArray = []
	for made: Dictionary in made_cells(figure):
		var at: Vector2i = made["cell"]
		var walk: Image = cell_image(sheet, made["source"])
		var expected: Image = apply(made["rules"], walk)
		var interior: Dictionary = _interior_map(walk, made["rules"])
		var actual: Image = cell_image(sheet, at)
		var under: Image = cell_image(body, at) if body != null else null
		var made_edges: Dictionary = edges(actual)
		for y: int in CELL:
			for x: int in CELL:
				var here: Vector2i = Vector2i(x, y)
				if exempt.has(Vector4i(at.x, at.y, x, y)):
					continue
				var pixel: Color = actual.get_pixelv(here)
				var ruled: Color = expected.get_pixelv(here)
				if (pixel.a8 > 0) != (ruled.a8 > 0):
					problems.append("%s: cell %s pixel %s differs from the rule's mask" % [part, at, here])
					continue
				if pixel.a8 == 0:
					continue
				var exposed: bool = made_edges.has(here) and not (under != null and is_covered(actual, under, here))
				if exposed:
					if not outline.has(ArtChecks.rgb_key(pixel)):
						problems.append("%s: cell %s edge pixel %s %s is not an outline colour" % [part, at, here, ArtChecks.hex(pixel)])
				elif interior.has(here) and pixel.to_rgba32() != ruled.to_rgba32():
					problems.append("%s: cell %s pixel %s is not the rule's colour" % [part, at, here])
	return problems


## el-chama: a boy part's walk cells against the grown part they are shrunk from, one line per
## problem naming the part and the cell: each walk cell's mask equals the grown cell with its frame's
## shrink applied (three torso rows out, one higher on a raised frame); a pixel interior in the grown
## cell and in the boy's keeps the grown colour; every exposed edge pixel is an outline colour, where,
## with `body` (the boy's body), an overlay's edge pixel whose open sides the body covers is not
## exposed.
static func shrink_problems(boy_sheet: Image, grown_sheet: Image, part: String, outline: Dictionary, body: Image = null) -> PackedStringArray:
	var problems: PackedStringArray = []
	for row: int in FACING_ROWS:
		for column: int in WALK_FRAMES:
			var at: Vector2i = Vector2i(column, row)
			var rules: Array = [Rule.SHRINK_REST if WALK_BOBS[column] == 0 else Rule.SHRINK_RAISED]
			var grown: Image = cell_image(grown_sheet, at)
			var expected: Image = apply(rules, grown)
			var interior: Dictionary = _interior_map(grown, rules)
			var actual: Image = cell_image(boy_sheet, at)
			var under: Image = cell_image(body, at) if body != null else null
			var made_edges: Dictionary = edges(actual)
			for y: int in CELL:
				for x: int in CELL:
					var here: Vector2i = Vector2i(x, y)
					var pixel: Color = actual.get_pixelv(here)
					var shrunk: Color = expected.get_pixelv(here)
					if (pixel.a8 > 0) != (shrunk.a8 > 0):
						problems.append("%s: walk cell %s pixel %s differs from the shrunk grown mask" % [part, at, here])
						continue
					if pixel.a8 == 0:
						continue
					var exposed: bool = made_edges.has(here) and not (under != null and is_covered(actual, under, here))
					if exposed:
						if not outline.has(ArtChecks.rgb_key(pixel)):
							problems.append("%s: walk cell %s edge pixel %s %s is not an outline colour" % [part, at, here, ArtChecks.hex(pixel)])
					elif interior.has(here) and pixel.to_rgba32() != shrunk.to_rgba32():
						problems.append("%s: walk cell %s pixel %s is not the grown part's colour" % [part, at, here])
	return problems


# The made-cell positions whose source pixel is interior in the walk cell.
static func _interior_map(walk: Image, rules: Array) -> Dictionary:
	var marker: Image = Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	var walk_edges: Dictionary = edges(walk)
	for y: int in CELL:
		for x: int in CELL:
			if walk.get_pixel(x, y).a8 == 0:
				continue
			marker.set_pixel(x, y, Color.WHITE if not walk_edges.has(Vector2i(x, y)) else Color(0, 0, 0, 0.5))
	var moved: Image = apply(rules, marker)
	var found: Dictionary = {}
	for y: int in CELL:
		for x: int in CELL:
			if moved.get_pixel(x, y) == Color.WHITE:
				found[Vector2i(x, y)] = true
	return found


## The hand-fix pixels of tools/art/fixes/<part>.png (opaque texels), as Vector4i(column, row, x,
## y); empty when the part has no overlay. Read from the repository beside the game folder, which
## CI checks out too; the game never reads it.
static func fix_pixels(part: String) -> Dictionary:
	var found: Dictionary = {}
	var path: String = ProjectSettings.globalize_path("res://").path_join("../tools/art/fixes/%s.png" % part).simplify_path()
	if not FileAccess.file_exists(path):
		return found
	var fix: Image = Image.load_from_file(path)
	if fix == null:
		return found
	for y: int in fix.get_height():
		for x: int in fix.get_width():
			if fix.get_pixel(x, y).a8 > 0:
				found[Vector4i(x / CELL, y / CELL, x % CELL, y % CELL)] = true
	return found


## la-panza: the belly the art recipe (tools/art/companions.json, beside the game folder) lays on the
## figure part `part`: {facing row: {"mode": "around" or "over", "pixels": {Vector2i: Color}}}, frame
## 0's pixels; empty when the recipe gives the part none.
static func bump_of(part: String) -> Dictionary:
	var found: Dictionary = {}
	var path: String = ProjectSettings.globalize_path("res://").path_join("../tools/art/companions.json").simplify_path()
	if not FileAccess.file_exists(path):
		return found
	var recipe: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not recipe is Dictionary:
		return found
	for entry: Variant in (recipe as Dictionary).get("figures", []):
		if not entry is Dictionary or String((entry as Dictionary).get("id", "")) != part:
			continue
		var bump: Dictionary = (entry as Dictionary).get("bump", {})
		for row: int in FACING_ROWS:
			var facing: String = ["down", "side", "up"][row]
			if not bump.has(facing):
				continue
			var drawing: Dictionary = bump[facing]
			var legend: Dictionary = drawing.get("legend", {})
			var pixels: Dictionary = {}
			var rows: Array = drawing.get("rows", [])
			for y: int in rows.size():
				var line: String = rows[y]
				for x: int in line.length():
					var key: String = line[x]
					if key != "." and legend.has(key):
						pixels[Vector2i(x, y)] = Color.html(String(legend[key]))
			found[row] = {"mode": String(drawing.get("mode", "")), "pixels": pixels}
	return found


## la-panza: a panza part's walk cells against the grown part they come from, one line per problem
## naming the part and the cell. A pixel that differs is a pixel of its facing's `bump` (bump_of)
## moved by the frame's bob, in the bump's colour or an outline colour; an "around" bump pixel lies
## only where the grown body `grown_body` and the grown part leave room (transparent or an outline
## colour of `outline`), so an arm swung forward stays in front of the belly; every other pixel is
## the grown part's.
static func bump_problems(panza_sheet: Image, grown_sheet: Image, grown_body: Image, part: String, outline: Dictionary, bump: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = []
	for row: int in FACING_ROWS:
		var drawing: Dictionary = bump.get(row, {})
		var pixels: Dictionary = drawing.get("pixels", {})
		var around: bool = drawing.get("mode", "") == "around"
		for column: int in WALK_FRAMES:
			var at: Vector2i = Vector2i(column, row)
			var grown: Image = cell_image(grown_sheet, at)
			var body: Image = cell_image(grown_body, at)
			var made: Image = cell_image(panza_sheet, at)
			for y: int in CELL:
				for x: int in CELL:
					var here: Vector2i = Vector2i(x, y)
					var was: Color = grown.get_pixelv(here)
					var now: Color = made.get_pixelv(here)
					var drawn: Vector2i = Vector2i(x, y - WALK_BOBS[column])
					var lays: bool = pixels.has(drawn)
					if lays and around:
						lays = _has_room(body, here, outline) and _has_room(grown, here, outline)
					if not lays:
						if not same_pixel(now, was):
							problems.append("%s: walk cell %s pixel %s is not the grown part's" % [part, at, here])
						continue
					var colour: Color = pixels[drawn]
					if now.a8 == 0 or (ArtChecks.rgb_key(now) != ArtChecks.rgb_key(colour) and not outline.has(ArtChecks.rgb_key(now))):
						problems.append("%s: walk cell %s pixel %s is not the belly's colour" % [part, at, here])
	return problems


## Two pixels of imported sheets that draw the same: both transparent (the import's alpha-border fix
## colours transparent pixels after their neighbours, so their colour says nothing), or one colour.
static func same_pixel(a: Color, b: Color) -> bool:
	return (a.a8 == 0 and b.a8 == 0) or a.to_rgba32() == b.to_rgba32()


static func _has_room(frame: Image, at: Vector2i, outline: Dictionary) -> bool:
	var pixel: Color = frame.get_pixelv(at)
	return pixel.a8 == 0 or outline.has(ArtChecks.rgb_key(pixel))
