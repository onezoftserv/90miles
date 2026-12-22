class_name MakingLook
extends Node2D
## las-manos-en-la-obra D6 (art-pass "What is made shows on the bench"): on the bench a body crafts at,
## what it is making: a sheet with the dark shape of the thing, which fills with the thing itself from the
## bottom as the work goes, a row of pixels at a time, and gives a pixel under each stroke. Every peer sees every player's
## (`BodyTask.recipe_id`). Drawing only.

## The middle of the picture, from the bench's place: on its top, beside the head of whoever stands before it
## and clear of the prompt's mark.
const OVER_PX: Vector2 = Vector2(14.0, -17.0)
const OVER_Z: int = 3
## Where the sheets of a second, third and fourth player at the same bench go, from the first one's place.
const PLACES: Array[Vector2] = [Vector2.ZERO, Vector2(-28.0, 0.0), Vector2(0.0, -22.0), Vector2(-28.0, -22.0)]
const GROUP: StringName = &"making_looks"
## The shape not made yet: the picture in black, this much of it.
const UNMADE: Color = Color(0.0, 0.0, 0.0, 0.35)
## The sheet of paper it is drawn on, so it reads over the bench's clutter: how far past the picture it goes,
## its edge, its face and the shade along its foot.
const SHEET_PX: float = 2.0
const EDGE: Color = Color("45283c")
const FACE: Color = Color("f6dcb4")
const FOOT: Color = Color("dca68d")

## What is being made (null: nothing), and how many of its rows are done.
var texture: Texture2D = null
var rows: int = 0
## The bench it is over (INF: none), and which of its PLACES is this sheet's.
var bench_at: Vector2 = Vector2.INF
var place: int = 0
var _recipe_id: StringName = &""
var _struck: bool = false


func _init() -> void:
	z_index = OVER_Z
	visible = false
	add_to_group(GROUP)


## Follows `task` (null, or not a craft at a bench: nothing is shown).
func follow(task: BodyTask) -> void:
	var recipe_id: StringName = task.recipe_id if task != null and task.prompt_id == BodyTask.BENCH else &""
	if recipe_id != _recipe_id:
		_recipe_id = recipe_id
		texture = _picture_of(recipe_id)
		queue_redraw()
	visible = texture != null
	if texture == null:
		bench_at = Vector2.INF
		return
	if task.at != bench_at:
		bench_at = task.at
		place = _free_place()
	global_position = (task.at + OVER_PX + PLACES[place]).round()
	var done: int = clampi(floori(task.fraction * texture.get_height()), 0, texture.get_height())
	if done != rows:
		rows = done
		queue_redraw()


## Whether the hands are down on it now, and whether the body stands before it.
func beat(struck: bool, show_behind: bool) -> void:
	# A worker facing it stands before it; one beside it or behind it does not cover it.
	z_index = 0 if show_behind else OVER_Z
	if struck != _struck:
		_struck = struck
		if visible:
			queue_redraw()


# The first place over this bench no other maker's sheet has.
func _free_place() -> int:
	var taken: Dictionary[int, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(GROUP) if is_inside_tree() else []:
		var other := node as MakingLook
		if other != null and other != self and other.bench_at == bench_at and other.multiplayer == multiplayer:
			taken[other.place] = true
	for index: int in PLACES.size():
		if not taken.has(index):
			return index
	return 0


func _picture_of(recipe_id: StringName) -> Texture2D:
	if recipe_id.is_empty() or GameState.content == null:
		return null
	var recipe := GameState.content.get_entry(&"recipes", recipe_id) as RecipeData
	if recipe == null or recipe.output_item_id.is_empty():
		return null
	var item := GameState.content.get_entry(&"items", recipe.output_item_id) as ItemData
	return PlantLooks.shown_icon(item, self) if item != null else null


func _draw() -> void:
	if texture == null:
		return
	var size: Vector2 = texture.get_size()
	var at: Vector2 = (-size / 2.0).round() + Vector2(0.0, 1.0 if _struck else 0.0)
	var sheet: Rect2 = Rect2(at, size).grow(SHEET_PX)
	# Its corners are cut: two bars crossed make the edge.
	draw_rect(sheet.grow_individual(0.0, -1.0, 0.0, -1.0), EDGE)
	draw_rect(sheet.grow_individual(-1.0, 0.0, -1.0, 0.0), EDGE)
	draw_rect(sheet.grow(-1.0), FACE)
	draw_rect(Rect2(sheet.position + Vector2(1.0, sheet.size.y - 2.0), Vector2(sheet.size.x - 2.0, 1.0)), FOOT)
	draw_texture(texture, at, UNMADE)
	if rows > 0:
		var made := Rect2(0.0, size.y - rows, size.x, rows)
		draw_texture_rect_region(texture, Rect2(at + made.position, made.size), made)
