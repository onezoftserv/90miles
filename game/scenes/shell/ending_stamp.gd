class_name EndingStamp
extends Control
## las-estampas-guardadas: the picture of one ending on the "Finales" side of the Recuerdos page. A read
## ending shows its place, the player's own look standing in it, with the company its data names for the
## album (EndingArtData "Album": who arrived and who left a chair is each run's own, and is not kept). One
## not read yet shows an empty page, so the picture never tells what the hint keeps back. Each picture is
## built the first time it is asked for and only the one on show is drawn. Drawing only, and the same with
## exactly one player offline.

const EMPTY_TEXT: String = "¿?"

## The look the player picked (Pinta), "" for the slot's own.
var pinta: String = ""
var slot: int = 0
## The ending on show, or &"" for the empty page.
var shown_id: StringName = &""

# Ending id -> the frame its picture is drawn in, one viewport each.
var _frames: Dictionary[StringName, SubViewportContainer] = {}

@onready var blank: ColorRect = %Blank
## la-vitrina: the corners that hold the picture on the page.
@onready var mount: PhotoMount = %Mount
@onready var _question: Label = %Question
@onready var _pictures: Control = %Pictures


func _ready() -> void:
	_question.text = EMPTY_TEXT


## Shows ending `id`'s picture, or the empty page when it is not `read` or has none.
func show_ending(id: StringName, read: bool) -> void:
	shown_id = id if read and _build(id) else &""
	blank.visible = shown_id.is_empty()
	mount.empty = shown_id.is_empty()
	for built: StringName in _frames:
		_frames[built].visible = built == shown_id


## The picture on show, or null for the empty page.
func picture() -> EndingPicture:
	if not _frames.has(shown_id):
		return null
	return _frames[shown_id].get_child(0).get_child(0) as EndingPicture


func _build(id: StringName) -> bool:
	if _frames.has(id):
		return true
	var made: EndingPicture = EndingPicture.for_album(id, pinta, GameState.content, slot)
	if made == null:
		return false
	var frame := SubViewportContainer.new()
	frame.name = String(id)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.stretch = true
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	var view := SubViewport.new()
	view.handle_input_locally = false
	view.snap_2d_transforms_to_pixel = true
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	view.add_child(made)
	frame.add_child(view)
	_pictures.add_child(frame)
	_frames[id] = frame
	return true
