class_name GesturePainter
extends RefCounted
## Paints a look's gestures from the look's own layers at load time (art-pass "Body gestures";
## la-gente-se-mueve D2): for each frame of `GestureArt`, the legs, the torso and the head (with its hair)
## of the frame-layout cells it names, moved in whole pixels, and its arm drawing in the look's own skin and
## cloth. `LookComposer` calls it once a look and keeps the result with it.

const CELL: int = 32
const COLUMNS: int = 10
## The grown figure's parts by frame row: the head, the torso from TORSO_TOP, the legs from LEGS_TOP.
const TORSO_TOP: int = 18
const LEGS_TOP: int = 25
## A crouched figure's legs start this much lower, and its crouch cells from this column on.
const LOW_LEGS: int = 3
const CROUCH_COLUMN: int = 6
## el-chama: the boy's head is 3 px lower, because his figure has not these rows of the grown one's.
const BOY_DROP: int = 3
const BOY_MISSING_ROWS: Array[int] = [19, 21, 23]
## In the water the boy is drawn this much higher than on his feet, and an arm drawing this much lower than
## on a grown figure, so both show the same of themselves above the line.
const BOY_WET_RISE: int = 2
const BOY_WET_DROP: int = 1
## The columns the body itself stands in; an arm drawing that leaves them above the shoulders is raised.
const BODY_COLUMNS: Vector2i = Vector2i(10, 21)
## The keys of the arm drawings (tools/art/gestures.py LEGEND) that take the look's own colours.
const ERASE_KEY: int = 0x6abe30
const CLOTH_KEYS: Array[int] = [0xb4ffe8, 0x5ef0bc, 0x2bb88a, 0x157a5c]
## The wood and the foam: what the hands hold and what it stirs, no part of the body.
const TOOL_COLORS: Array[Color] = [Color8(0x66, 0x39, 0x31), Color8(0xb5, 0x72, 0x51), Color8(0xd9, 0xa0, 0x66), Color8(0xff, 0xff, 0xff), Color8(0xcb, 0xdb, 0xfc)]
## Where a standing figure facing the player shows its shirt's four shades, light to dark: clear of the
## arms and of every hair. Rows are the grown figure's.
const CLOTH_AT: Array[Vector2i] = [Vector2i(13, 22), Vector2i(15, 22), Vector2i(14, 22), Vector2i(12, 22)]
## The eyes' columns by facing row (down, side), and their three rows: the lid comes down to the middle one.
const EYE_COLUMNS: Array[Array] = [[13, 14, 17, 18], [18, 19]]
const EYE_TOP: int = 14
## A lid's colour: the skin ramp's second shade.
const LID_SHADE: int = 1

# The arm drawings of the shipped sheet, read once: per cell, [x, y, key] triples.
static var _drawings: Array[PackedInt32Array] = []


## The gesture frames of a look, one cell each, ten to a row in the order of `art.gestures`. `clothed` is
## the body in its skin with its outfit, `hair` and `item` their sheets (null: none), `skin` the look's four
## skin shades.
static func paint(art: GestureArt, clothed: Image, hair: Image, item: Image, skin: PackedColorArray, boy: bool) -> Image:
	var count: int = 0
	for name: StringName in art.gestures:
		count += art.gestures[name].size() - GestureArt.FIRST_FRAME
	var sheet: Image = Image.create_empty(COLUMNS * CELL, maxi(ceili(float(count) / COLUMNS), 1) * CELL, false, Image.FORMAT_RGBA8)
	var drawings: Array[PackedInt32Array] = _read_drawings(art)
	var colors: Dictionary[int, Color] = _colors(clothed, skin, boy)
	var index: int = 0
	for name: StringName in art.gestures:
		for frame: PackedInt32Array in art.frames(name):
			var cell: Image = _frame(frame, clothed, hair, item, skin, boy, drawings, colors)
			sheet.blit_rect(cell, Rect2i(0, 0, CELL, CELL), cell_origin(index))
			index += 1
	return sheet


## Where the `index`th gesture frame lies on the painted sheet.
static func cell_origin(index: int) -> Vector2i:
	return Vector2i(index % COLUMNS, floori(float(index) / COLUMNS)) * CELL


## The row a grown figure's row `y` is drawn at on the boy; -1 for one his figure has not.
static func boy_row(y: int) -> int:
	if BOY_MISSING_ROWS.has(y):
		return -1
	var row: int = y + BOY_DROP
	for missing: int in BOY_MISSING_ROWS:
		if y > missing:
			row -= 1
	return row


static func _frame(frame: PackedInt32Array, clothed: Image, hair: Image, item: Image, skin: PackedColorArray, boy: bool, drawings: Array[PackedInt32Array], colors: Dictionary[int, Color]) -> Image:
	var out: Image = Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	# A crouched cell has its head this much lower than the standing one of its facing.
	var low: int = _head_drop(clothed, frame[GestureArt.Field.COLUMN], frame[GestureArt.Field.ROW])
	var torso_top: int = (boy_row(TORSO_TOP) if boy else TORSO_TOP) + low
	var legs_top: int = LEGS_TOP + (LOW_LEGS if low > 0 else 0)
	var torso_from := Vector2i(frame[GestureArt.Field.COLUMN], frame[GestureArt.Field.ROW]) * CELL
	var legs_from := Vector2i(frame[GestureArt.Field.LEGS_COLUMN], frame[GestureArt.Field.LEGS_ROW]) * CELL
	var head_from := Vector2i(frame[GestureArt.Field.HEAD_COLUMN], frame[GestureArt.Field.HEAD_ROW]) * CELL
	var torso_by := Vector2i(frame[GestureArt.Field.TORSO_X], frame[GestureArt.Field.TORSO_Y])
	var legs_by := Vector2i(frame[GestureArt.Field.LEGS_X], frame[GestureArt.Field.LEGS_Y])
	var head_by := Vector2i(frame[GestureArt.Field.HEAD_X], frame[GestureArt.Field.HEAD_Y])
	# The legs, then the torso over them, then what shows under a part that rose off the one below it.
	_lay(out, clothed, legs_from, legs_top, CELL, legs_by)
	for gap: int in range(torso_by.y, legs_by.y):
		_lay(out, clothed, torso_from, legs_top - 1, legs_top, Vector2i(torso_by.x, gap + 1))
	_lay(out, clothed, torso_from, torso_top, legs_top, torso_by)
	for gap: int in range(head_by.y, torso_by.y):
		_lay(out, clothed, torso_from, torso_top, torso_top + 1, Vector2i(torso_by.x, gap))
	if item != null:
		_lay(out, item, torso_from, 0, CELL, torso_by)
	var arms: int = frame[GestureArt.Field.ARMS]
	var behind: bool = frame[GestureArt.Field.BEHIND] != 0
	var drawing: PackedInt32Array = drawings[arms] if arms >= 0 else PackedInt32Array()
	if boy:
		drawing = boy_drawing(drawing, frame[GestureArt.Field.WET] != 0)
	if behind:
		_draw_arms(out, drawing, colors)
	var lids: PackedColorArray = skin if frame[GestureArt.Field.EYES_SHUT] != 0 else PackedColorArray()
	var eye_top: int = EYE_TOP + (BOY_DROP if boy else 0) + low
	var head: Image = _head(clothed, hair, head_from, torso_top, lids, frame[GestureArt.Field.HEAD_ROW], eye_top)
	if frame[GestureArt.Field.HEAD_FLIP] != 0:
		head.flip_x()
	_lay(out, head, Vector2i.ZERO, 0, CELL, head_by)
	if not behind:
		_draw_arms(out, drawing, colors)
	if boy and frame[GestureArt.Field.WET] != 0:
		var risen: Image = Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
		risen.blit_rect(out, Rect2i(0, BOY_WET_RISE, CELL, CELL - BOY_WET_RISE), Vector2i.ZERO)
		return risen
	return out


# How much lower than standing the head of a crouch cell is, from the drawn body itself.
static func _head_drop(clothed: Image, column: int, row: int) -> int:
	if column < CROUCH_COLUMN:
		return 0
	var standing: Rect2i = clothed.get_region(Rect2i(0, row * CELL, CELL, CELL)).get_used_rect()
	var low: Rect2i = clothed.get_region(Rect2i(column * CELL, row * CELL, CELL, CELL)).get_used_rect()
	return maxi(low.position.y - standing.position.y, 0)


# The head of a cell with its hair, its eyes shut when `lids` holds the look's skin.
static func _head(clothed: Image, hair: Image, from: Vector2i, torso_top: int, lids: PackedColorArray, facing_row: int, eye_top: int) -> Image:
	var head: Image = Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	head.blit_rect(clothed, Rect2i(from, Vector2i(CELL, torso_top)), Vector2i.ZERO)
	if not lids.is_empty() and facing_row < EYE_COLUMNS.size():
		for x: int in EYE_COLUMNS[facing_row]:
			head.set_pixel(x, eye_top, lids[LID_SHADE])
			head.set_pixel(x, eye_top + 1, Color.BLACK)
			head.set_pixel(x, eye_top + 2, lids[LID_SHADE])
	if hair != null:
		head.blend_rect(hair, Rect2i(from, Vector2i(CELL, CELL)), Vector2i.ZERO)
	return head


# Rows `top` up to `bottom` of the cell at `from`, blended over `out` moved by `by`.
static func _lay(out: Image, source: Image, from: Vector2i, top: int, bottom: int, by: Vector2i) -> void:
	out.blend_rect(source, Rect2i(from + Vector2i(0, top), Vector2i(CELL, bottom - top)), Vector2i(0, top) + by)


static func _draw_arms(out: Image, drawing: PackedInt32Array, colors: Dictionary[int, Color]) -> void:
	for at: int in range(0, drawing.size(), 3):
		var key: int = drawing[at + 2]
		out.set_pixel(drawing[at], drawing[at + 1], colors[key] if colors.has(key) else PaletteSwap.key_color(key))


## An arm drawing fitted to the boy (el-chama), whose torso has not three of the grown one's rows. In the
## water it only moves with him. A raised arm (one that leaves the body's columns above the shoulders) loses
## the rows his figure has not; a level one keeps its thickness and moves down whole, to his shoulders or
## (one that reaches the face) with his head. What is rubbed out always follows his figure's rows.
static func boy_drawing(drawing: PackedInt32Array, wet: bool) -> PackedInt32Array:
	var top: int = CELL
	var raised: bool = false
	for at: int in range(0, drawing.size(), 3):
		if PaletteSwap.key_color(drawing[at + 2]) in TOOL_COLORS or drawing[at + 2] == ERASE_KEY:
			continue
		top = mini(top, drawing[at + 1])
		if drawing[at + 1] < TORSO_TOP and (drawing[at] < BODY_COLUMNS.x or drawing[at] > BODY_COLUMNS.y):
			raised = true
	var drop: int = BOY_DROP if top < TORSO_TOP else BOY_DROP - 1
	var rubbed: PackedInt32Array = []
	var painted: PackedInt32Array = []
	for at: int in range(0, drawing.size(), 3):
		var key: int = drawing[at + 2]
		var y: int = drawing[at + 1]
		if wet:
			y += BOY_WET_DROP + BOY_WET_RISE
		elif raised or key == ERASE_KEY:
			y = boy_row(y)
		elif PaletteSwap.key_color(key) in TOOL_COLORS:
			y += drop
		elif y < LEGS_TOP:
			y = y + drop if y + drop < LEGS_TOP else -1
		if y < 0 or y >= CELL:
			continue
		if key == ERASE_KEY:
			rubbed.append_array([drawing[at], y, key])
		else:
			painted.append_array([drawing[at], y, key])
	rubbed.append_array(painted)
	return rubbed


# What each key of the arm drawings is painted in: the look's skin and shirt, and nothing where it rubs out.
static func _colors(clothed: Image, skin: PackedColorArray, boy: bool) -> Dictionary[int, Color]:
	var colors: Dictionary[int, Color] = {ERASE_KEY: Color(0.0, 0.0, 0.0, 0.0)}
	var ramps: Image = ArtTuning.standard().skin_ramps.get_image()
	for shade: int in PaletteSwap.SHADES:
		colors[PaletteSwap.rgb_key(ramps.get_pixel(shade, 0))] = skin[shade]
		var at: Vector2i = CLOTH_AT[shade]
		colors[CLOTH_KEYS[shade]] = clothed.get_pixel(at.x, boy_row(at.y) if boy else at.y)
	return colors


static func _read_drawings(art: GestureArt) -> Array[PackedInt32Array]:
	if not _drawings.is_empty():
		return _drawings
	var image: Image = art.arms.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	var data: PackedByteArray = image.get_data()
	var width: int = image.get_width()
	for cell: int in GestureArt.COLUMNS * floori(float(image.get_height()) / CELL):
		var origin: Vector2i = Vector2i(cell % GestureArt.COLUMNS, floori(float(cell) / GestureArt.COLUMNS)) * CELL
		var drawing: PackedInt32Array = []
		for y: int in CELL:
			for x: int in CELL:
				var at: int = ((origin.y + y) * width + origin.x + x) * PaletteSwap.CHANNELS
				if data[at + PaletteSwap.ALPHA] > 0:
					drawing.append_array([x, y, (data[at] << 16) | (data[at + 1] << 8) | data[at + 2]])
		_drawings.append(drawing)
	return _drawings
