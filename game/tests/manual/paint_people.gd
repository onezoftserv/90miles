extends Node
## quien-es-quien: writes the sheet of everybody a run may meet (assets/art/ui/vitrina_people.png), a column each in
## the order of VitrinaArt.person_ids, as they stand in the world, from their own looks (NpcBody.portrait_of), each
## colour the nearest of the master palette, as in the postcards. Run it after a look changes or somebody new is in
## the list; test_quien_es_quien_solo.gd says when it is out of date:
##   godot --headless --path game res://tests/manual/paint_people.tscn

const SHEET_PATH: String = "res://assets/art/ui/vitrina_people.png"
const POSTALES: GDScript = preload("res://tests/manual/capture_postales.gd")


func _ready() -> void:
	var ids: Array[StringName] = (load(VitrinaArt.STANDARD_PATH) as VitrinaArt).person_ids
	print("%d people: %s" % [ids.size(), error_string(sheet_of(ids).save_png(SHEET_PATH))])
	get_tree().quit()


## The sheet of the people `ids`.
static func sheet_of(ids: Array[StringName]) -> Image:
	var cell := Vector2i(VitrinaArt.FIGURE)
	var drawn := Image.create_empty(cell.x * ids.size(), cell.y, false, Image.FORMAT_RGBA8)
	for i: int in ids.size():
		var npc := GameState.content.get_entry(&"npcs", ids[i]) as NpcData
		var figure: Image = NpcBody.portrait_of(npc).get_image()
		figure.convert(Image.FORMAT_RGBA8)
		drawn.blit_rect(figure, Rect2i(Vector2i.ZERO, cell), Vector2i(i * cell.x, 0))
	var held := POSTALES.call(&"in_palette", drawn) as Image
	held.convert(Image.FORMAT_RGBA8)
	var sheet := Image.create_empty(drawn.get_width(), drawn.get_height(), false, Image.FORMAT_RGBA8)
	# What is clear stays clear.
	sheet.blit_rect_mask(held, drawn, Rect2i(Vector2i.ZERO, drawn.get_size()), Vector2i.ZERO)
	return sheet
