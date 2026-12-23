class_name RainCatcher
extends Node2D
## A rain catcher (crafting-inventory "Water structures"): every tuning.rain_fill_s of continuous
## rain it holds the recipe's yield (1 rain cup) more, up to tuning.rain_max_cups (agua-dulce: a
## whole squall fills it, not once per squall), until a player takes them. Rain that stops restarts
## the count toward the next cup and keeps the cups. Rain is any weather whose data rains, the
## hurricane's too (lo-armado-cumple), or the one its recipe names (produce_on_weather_id), read from the
## ClimateState the sky writes.
## A catcher spawned at a bench carries a synchronizer (`attach_sync`): the host's `cups` reach every
## client, a late joiner included (coop-networking "Structure state on every peer").

## Its synchronizer's node name.
const SYNC_NAME: StringName = &"StateSync"
## el-ciclon: every catcher, so the storm key's hurricane can take them all.
const GROUP: StringName = &"rain_catchers"

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
var climate: ClimateState = null
var recipe: RecipeData = null
## Cups waiting to be taken.
var cups: int = 0

var _rain_s: float = 0.0

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	add_to_group(GROUP)
	if recipe == null:
		recipe = GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData
	interactable.hold_time_s = 0.0
	interactable.interacted.connect(_on_interacted)
	# desbaratar: an empty catcher can be taken down for what its recipe returns (its packed kit).
	Dismantle.attach(self)


## The interact prompt names the item it yields.
func prompt_target(_by: Node, locale: String) -> String:
	var item: ItemData = null
	if recipe != null:
		item = GameState.content.get_entry(&"items", recipe.produces_item_id) as ItemData
	return item.get_display_name(locale) if item != null else ""


## lo-que-espera: the line that says what an empty catcher waits for ("" while it holds water).
func wait_key(_by: Node) -> StringName:
	if cups > 0:
		return &""
	return &"wait_catcher_rain" if raining() else &"wait_catcher_dry"


## Whether rain falls into it now.
func raining() -> bool:
	return climate != null and (climate.rain or (recipe != null and climate.weather_id == recipe.produce_on_weather_id))


## desbaratar: a catcher holding water is not taken down; the water is taken first.
func can_dismantle() -> bool:
	return cups <= 0


## The session's entity spawner adds it to a catcher it spawns: `cups` from the host, with the spawn
## and on each change (structure-state-sync design D3).
func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:cups"])))


func on_built(built_recipe: RecipeData) -> void:
	recipe = built_recipe


func advance(delta: float) -> void:
	# Out of the rain, or full: the count starts over (a full catcher counts again once emptied).
	if not raining() or cups >= tuning.rain_max_cups:
		_rain_s = 0.0
		return
	_rain_s += delta
	var every: float = maxf(tuning.rain_fill_s, 0.001)
	while _rain_s >= every - 0.000001 and cups < tuning.rain_max_cups:
		_rain_s -= every
		cups = mini(cups + maxi(recipe.produce_count, 1), tuning.rain_max_cups)


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)


## no-te-cabe: a cup, while there is one.
func bag_item(_by: Node) -> StringName:
	return recipe.produces_item_id if recipe != null and cups > 0 else &""


func pours() -> bool:
	return true


# The player takes what fits; the rest stays. no-te-cabe: with room for none they drink one there.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or cups <= 0:
		return
	var took: int = player.inventory.add(recipe.produces_item_id, cups)
	if took <= 0 and BagRoom.sip(recipe.produces_item_id, player):
		took = 1
	cups -= took
