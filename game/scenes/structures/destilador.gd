class_name SolarStill
extends Node2D
## The solar still (destilador, agua-dulce, crafting-inventory "The solar still"): a plastic jug with
## a nailon stretched over it, made on the ground with either in hand. It counts day sun: the day
## phase, no rain falling (ClimateState.rain) and no shade over its cell (the session's terrain);
## every `tuning.still_sun_s` of it drips one still cup into it, up to `tuning.still_max_cups`, which
## wait there until a player takes them. Night, rain and shade pause the count and keep it. An empty
## still is taken down (Dismantle) for the jug; the nailon tears. Host state; `cups` and `dripping`
## reach every client (`attach_sync`). It draws itself, like the drying rack.

## Its synchronizer's node name.
const SYNC_NAME: StringName = &"StateSync"
## Every still standing joins it (the meter voices ask whether one is up).
const GROUP: StringName = &"solar_stills"
const JUG: Color = Color(0.8, 0.86, 0.99)
const JUG_DARK: Color = Color(0.61, 0.68, 0.72)
const SHEET: Color = Color(1.0, 1.0, 1.0, 0.75)
const STONE: Color = Color(0.35, 0.34, 0.32)
const DROP: Color = Color(0.56, 0.88, 0.94)
const OUTLINE: Color = Color(0.0, 0.0, 0.0)

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
var climate: ClimateState = null
var recipe: RecipeData = null
## The ground it reads shade from: the session's terrain when left null (tests set their own).
var terrain: TerrainQuery = null
## Cups waiting to be taken.
var cups: int = 0
## Counting sun now (its look shows drops); the host's, synced.
var dripping: bool = false
## Host: seconds of sun counted toward the next cup.
var sun_s: float = 0.0

var _drawn: Array = []

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	add_to_group(GROUP)
	if recipe == null:
		recipe = GameState.content.get_entry(&"recipes", &"destilador") as RecipeData
	interactable.hold_time_s = 0.0
	interactable.interacted.connect(_on_interacted)
	# An empty still is taken down for its jug (desbaratar); the nailon tears.
	Dismantle.attach(self)


## The interact prompt names the item it yields.
func prompt_target(_by: Node, locale: String) -> String:
	var item: ItemData = null
	if recipe != null:
		item = GameState.content.get_entry(&"items", recipe.produces_item_id) as ItemData
	return item.get_display_name(locale) if item != null else ""


## A still holding water is not taken down; the water is taken first.
func can_dismantle() -> bool:
	return cups <= 0


## The session's entity spawner adds it to a still it spawns: `cups` and `dripping` from the host,
## with the spawn and on each change.
func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:cups", ".:dripping"])))


func on_built(built_recipe: RecipeData) -> void:
	recipe = built_recipe


## Whether the sun is on it now: daylight (dawn, day or dusk: anything but the night), no rain
## falling and no shade over its cell.
func sunny() -> bool:
	if climate == null or climate.phase == DataEnums.DayPhase.NIGHT or climate.rain:
		return false
	var ground: TerrainQuery = _ground()
	return ground == null or not ground.is_shaded(cell())


## The cell it stands on, in the session's grid.
func cell() -> Vector2i:
	var session: CoopSession = CoopSession.of(self) if is_inside_tree() else null
	var at: Vector2 = session.to_local(global_position) if session != null else position
	return SitePlacer.cell_at(at)


## Host: `delta` seconds pass: the sun on it counts toward the next cup while it has room.
func advance(delta: float) -> void:
	var counting: bool = cups < tuning.still_max_cups and sunny()
	dripping = counting
	if not counting:
		return
	sun_s += delta
	var every: float = maxf(tuning.still_sun_s, 0.001)
	while sun_s >= every - 0.000001 and cups < tuning.still_max_cups:
		sun_s -= every
		cups += maxi(recipe.produce_count if recipe != null else 1, 1)
	if cups >= tuning.still_max_cups:
		cups = tuning.still_max_cups
		sun_s = minf(sun_s, every)


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)
	var now: Array = [cups, dripping]
	if now != _drawn:
		_drawn = now
		queue_redraw()


func _draw() -> void:
	# Stones holding the sheet down, the jug in its pit, the sheet over it, and drops while it counts.
	draw_rect(Rect2(-8.0, -3.0, 3.0, 3.0), OUTLINE)
	draw_rect(Rect2(-7.0, -2.0, 1.0, 1.0), STONE)
	draw_rect(Rect2(5.0, -3.0, 3.0, 3.0), OUTLINE)
	draw_rect(Rect2(6.0, -2.0, 1.0, 1.0), STONE)
	draw_rect(Rect2(-4.0, -9.0, 8.0, 9.0), OUTLINE)
	draw_rect(Rect2(-3.0, -8.0, 6.0, 7.0), JUG)
	draw_rect(Rect2(1.0, -8.0, 2.0, 7.0), JUG_DARK)
	draw_colored_polygon(PackedVector2Array([Vector2(-7.0, -2.0), Vector2(0.0, -12.0), Vector2(7.0, -2.0)]), SHEET)
	draw_polyline(PackedVector2Array([Vector2(-7.0, -2.0), Vector2(0.0, -12.0), Vector2(7.0, -2.0)]), OUTLINE, 1.0)
	for index: int in cups:
		draw_rect(Rect2(-2.0 + index * 3.0, -6.0, 2.0, 3.0), DROP)
	if dripping:
		draw_rect(Rect2(0.0, -10.0, 1.0, 2.0), DROP)


func _ground() -> TerrainQuery:
	if terrain != null:
		return terrain
	var session: CoopSession = CoopSession.of(self) if is_inside_tree() else null
	return session.terrain if session != null else null


# The player takes what fits; the rest stays.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or cups <= 0 or not multiplayer.is_server():
		return
	cups -= player.inventory.add(recipe.produces_item_id, cups)
