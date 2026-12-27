class_name SolarStill
extends Node2D
## The solar still (destilador, agua-dulce, crafting-inventory "The solar still"): a plastic jug with
## a nailon stretched over it, made on the ground with either in hand. It counts sun: daylight
## (dawn, day or dusk), no rain falling (ClimateState.rain), no norte's grey sky (el-norte) and no
## shade over its cell (the session's terrain); every `tuning.still_sun_s` of it drips one still
## cup into it, up to `tuning.still_max_cups`, which wait there until a player takes them. Night,
## rain, the grey sky and shade pause the count and keep it. An empty still is taken down
## (Dismantle) for the jug; the nailon tears. Host state; `cups` and `dripping` reach every client
## (`attach_sync`). art-destilador: it draws its look from its frames (`look()`), like the other
## props that draw themselves.

## Its synchronizer's node name.
const SYNC_NAME: StringName = &"StateSync"
## Every still standing joins it (the meter voices ask whether one is up).
const GROUP: StringName = &"solar_stills"
## art-destilador: its looks, `empty`, `one` and `two` by the cups waiting, the first two with a
## `_drip` while it counts sun (a full still counts none).
const ART: SpriteFrames = preload("res://assets/art/structures/destilador_frames.tres")
const ART_FOOT_PX: float = 1.0
const LOOKS: Array[StringName] = [&"empty", &"one", &"two"]
const DRIP_SUFFIX: String = "_drip"

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
## el-norte: whose grey sky stops the count (NorteTuning.clouds).
var norte: NorteTuning = NorteTuning.standard()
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
	add_child(StillDrip.new())


## The interact prompt names the item it yields.
func prompt_target(_by: Node, locale: String) -> String:
	var item: ItemData = null
	if recipe != null:
		item = GameState.content.get_entry(&"items", recipe.produces_item_id) as ItemData
	return item.get_display_name(locale) if item != null else ""


## lo-que-espera: the line that says what an empty still waits for ("" while it holds water).
func wait_key(_by: Node) -> StringName:
	if cups > 0:
		return &""
	return &"wait_still_drips" if dripping else &"wait_still_dark"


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
## falling, no fog (la-neblina: WeatherData.direct_sun), no norte's grey sky (el-norte: from its cloud level on) and no shade over its cell.
func sunny() -> bool:
	if not sun_out(climate, _norte_level(), norte):
		return false
	var ground: TerrainQuery = _ground()
	return ground == null or not ground.is_shaded(cell())


## Whether the sky `now`, with the norte at `level`, gives sun to a still in the open: what `sunny` asks before
## the shade, and what the tip about a still waits for (MeterVoices, el-destilador-a-su-hora).
static func sun_out(now: ClimateState, level: int, clouds: NorteTuning) -> bool:
	return now != null and now.phase != DataEnums.DayPhase.NIGHT and not now.rain and now.direct_sun and not clouds.clouds(level)


# el-norte: the island's norte level on the session's sky (0 with none).
func _norte_level() -> int:
	var session: CoopSession = CoopSession.of(self) if is_inside_tree() else null
	if session == null or session.sky == null:
		return 0
	return session.sky.norte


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
	# la-candela-viva: the drop is StillDrip's, which lets it fall; what is under it is the still's own look.
	PropLook.draw(self, ART, StringName(String(look()).trim_suffix(DRIP_SUFFIX)), ART_FOOT_PX)


## art-destilador: the stones, the jug and the sheet, the water in the jug by the cups waiting (the
## last look for any more), and a drop under the sheet while it counts sun.
func look() -> StringName:
	var shown: StringName = LOOKS[clampi(cups, 0, LOOKS.size() - 1)]
	var drip := StringName(String(shown) + DRIP_SUFFIX)
	return drip if dripping and ART.has_animation(drip) else shown


func _ground() -> TerrainQuery:
	if terrain != null:
		return terrain
	var session: CoopSession = CoopSession.of(self) if is_inside_tree() else null
	return session.terrain if session != null else null


## no-te-cabe: a cup, while there is one.
func bag_item(_by: Node) -> StringName:
	return recipe.produces_item_id if recipe != null and cups > 0 else &""


func pours() -> bool:
	return true


# The player takes what fits; the rest stays. no-te-cabe: with room for none they drink one there.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or cups <= 0 or not multiplayer.is_server():
		return
	var took: int = player.inventory.add(recipe.produces_item_id, cups)
	if took <= 0 and BagRoom.sip(recipe.produces_item_id, player):
		took = 1
	cups -= took
