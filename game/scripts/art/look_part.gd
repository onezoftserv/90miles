class_name LookPart
extends ContentData
## One layer of a player's look (art-pass "Layered player look"; design.md C1, D25): a body, an
## outfit, a hair or an item, drawn on the frame layout every part and every composed look share.
## Found by folder in res://assets/art/characters/parts/ (`id` equal to the file name), beside its
## sheet, so a new hair is a .tres and a PNG. A part with no frame in a pose it shows in is not
## offered (`problems()`).
##
## The frame layout is a 320x128 sheet of 10x4 cells of 32x32. Rows 0-2 are the down, side (facing
## right) and up facings, with walk in columns 0-5 (idle is column 0), crouch in 6-7 and swim in
## 8-9; row 3 holds downed in columns 0-1 and dead in column 2.

## Back to front: the order the composer blends the layers in. Saved as ints: append only.
enum Layer {
	BODY,
	OUTFIT,
	HAIR,
	ITEM,
}

const SHEET_SIZE: Vector2i = Vector2i(320, 128)
## el-chama: the boy's figure (Yunior's); empty is the grown figure.
const BOY: StringName = &"boy"
## la-panza: the figure of a woman seven months pregnant (Marisol's).
const PANZA: StringName = &"panza"
const FIGURES: Array[StringName] = [&"", BOY, PANZA]
const CELL: Vector2i = Vector2i(32, 32)
## The pose families of the frame layout, each a set of cells.
const POSES: Array[StringName] = [&"walk", &"crouch", &"swim", &"downed", &"dead"]
const FACING_ROWS: int = 3
const WALK_FRAMES: int = 6

@export var layer: Layer = Layer.HAIR
## The part's frames on the frame layout (palette colours, lossless import).
@export var sheet: Texture2D
## Pose families this part is not drawn in; their cells must be empty. None ships this pass.
@export var hidden_in: Array[StringName] = []
## el-chama: the figure the part is drawn on. Empty is the grown MetroCity figure every player,
## soldier and grown companion shares (body_man, body_woman and what goes over them); BOY is the
## boy's, three torso rows shorter with his head 3 px lower over the same feet (body_boy, its outfit
## and Yunior's head). la-panza: PANZA is a woman's seven months pregnant, a belly out in front of
## the torso and a crouch that keeps it on her lap (body_woman_panza, its outfit and Marisol's head).
## A look's outfit, hair and item must be drawn on its body's figure.
@export var figure: StringName = &""

@export_group("Won in a run")
## pelos-ganados: a hair or hat Tu pinta offers only once this install has won it. By wearing: the run
## in which anyone of the party puts on the item with this id wins it for all of them.
@export var won_by_item: StringName = &""
## By a lifetime count: a Perfil count key, or "runs" or "landings", reaching `won_need`.
@export var won_by_count: String = ""
@export var won_need: int = 1


## Whether this part has to be won before a player may pick it.
func is_won() -> bool:
	return not won_by_item.is_empty() or not won_by_count.is_empty()


## The cells (column, row) of a pose family on the frame layout.
static func pose_cells(pose: StringName) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	match pose:
		&"walk":
			for row: int in FACING_ROWS:
				for column: int in WALK_FRAMES:
					cells.append(Vector2i(column, row))
		&"crouch":
			for row: int in FACING_ROWS:
				cells.append_array([Vector2i(6, row), Vector2i(7, row)] as Array[Vector2i])
		&"swim":
			for row: int in FACING_ROWS:
				cells.append_array([Vector2i(8, row), Vector2i(9, row)] as Array[Vector2i])
		&"downed":
			cells.append_array([Vector2i(0, 3), Vector2i(1, 3)] as Array[Vector2i])
		&"dead":
			cells.append(Vector2i(2, 3))
	return cells


## Why this part cannot be offered, one line per pose, naming the part: a sheet off the frame
## layout, a pose it shows in with an empty cell, or a pose it is hidden in with a drawn cell.
## Empty when the part is whole.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if not FIGURES.has(figure):
		found.append("%s is drawn on figure %s, which is not one of %s" % [id, figure, FIGURES])
	if sheet == null:
		found.append("%s has no sheet" % id)
		return found
	var image: Image = sheet.get_image()
	if image == null or Vector2i(image.get_size()) != SHEET_SIZE:
		found.append("%s: its sheet is not the %dx%d frame layout" % [id, SHEET_SIZE.x, SHEET_SIZE.y])
		return found
	for pose: StringName in POSES:
		var hidden: bool = hidden_in.has(pose)
		var wrong: Array[Vector2i] = []
		for cell: Vector2i in pose_cells(pose):
			var empty: bool = image.get_region(Rect2i(cell * CELL, CELL)).is_invisible()
			if empty != hidden:
				wrong.append(cell)
		if wrong.is_empty():
			continue
		if hidden:
			found.append("%s is hidden in the %s pose but draws in cell(s) %s" % [id, pose, wrong])
		else:
			found.append("%s has no frame in the %s pose at cell(s) %s" % [id, pose, wrong])
	return found
