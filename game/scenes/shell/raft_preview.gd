class_name RaftPreview
extends Control
## la-balsa-con-nombre: the game's own raft on a patch of sea, with a thing on its pole and its name on a board
## under it, for the raft's page. Drawing only.

const SEA: Color = Color("#2670a8")
const SEA_LIGHT: Color = Color("#45a9cf")
const EDGE: Color = Color("#45283c")
const BOARD: Color = Color("#d9a066")
const PAINT: Color = Color("#45283c")
const BOARD_HEIGHT: float = 17.0
## Short streaks of light on the water: x, y and length.
const STREAKS: Array[Vector3i] = [Vector3i(10, 12, 9), Vector3i(152, 18, 12), Vector3i(22, 58, 12), Vector3i(140, 66, 9), Vector3i(166, 44, 7), Vector3i(6, 36, 6)]

var raft_name: String = ""

var _flags: RaftFlagsLook = RaftFlagsLook.create()


func _ready() -> void:
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_flags.held = true
	add_child(_flags)


## `called` on the board and `look` on the pole; "" for neither.
func show_raft(called: String, look: StringName) -> void:
	raft_name = called
	_flags.fly([look] as Array[StringName])
	queue_redraw()


## The look on the pole, "" for none.
func flown() -> StringName:
	return _flags.shown()[0] if not _flags.shown().is_empty() else &""


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), SEA)
	for streak: Vector3i in STREAKS:
		if streak.x + streak.z < size.x - 2.0 and streak.y < size.y - BOARD_HEIGHT:
			draw_rect(Rect2(streak.x, streak.y, streak.z, 1.0), SEA_LIGHT)
	var raft: Texture2D = StructureArtData.standard().raft.get_frame_texture(StructureArt.RAFT_WHOLE, 0)
	var middle := Vector2(size.x / 2.0, (size.y - BOARD_HEIGHT) / 2.0 + 6.0).floor()
	draw_texture(raft, (middle - raft.get_size() / 2.0).floor())
	_flags.position = middle
	if not raft_name.is_empty():
		var font: Font = get_theme_font(&"font", &"Label")
		var px: int = get_theme_font_size(&"font_size", &"Label")
		var wide: float = font.get_string_size(raft_name, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var board := Rect2(floorf((size.x - wide) / 2.0) - 7.0, size.y - BOARD_HEIGHT - 3.0, wide + 14.0, BOARD_HEIGHT)
		draw_rect(board.grow(1.0), EDGE)
		draw_rect(board, BOARD)
		draw_string(font, Vector2(board.position.x + 7.0, board.position.y + floorf((BOARD_HEIGHT + font.get_ascent(px) - font.get_descent(px)) / 2.0)), raft_name, HORIZONTAL_ALIGNMENT_LEFT, -1, px, PAINT)
	draw_rect(Rect2(Vector2.ZERO, size), EDGE, false, 2.0)
