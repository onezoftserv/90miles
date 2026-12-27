class_name Fire
extends Node2D
## A placed fire (crafting-inventory "Fire"). Lighting gives every player within the company
## radius the fire-lit morale bonus; while lit it joins the lit_fires group, which keeps lone
## players company at night, and burns for tuning.fire_burn_s. Any player can put it out with a
## held interaction; a fire that is out stays as embers.
## fire-anywhere: a fire built from a ground recipe (`RecipeData.ground_craft`, the fogatica) burns
## for that recipe's `burn_s` and leaves nothing when it goes out. Any lit fire burning low (its last
## `tuning.fire_low_s`) takes one `tuning.fire_feed_item_id` from a player who holds its Feed point,
## for `tuning.fire_feed_s` more; and a fire under a weather that puts fires out (a squall's
## `fire_extinguish_s`) goes out after that long in it.
## A fire spawned at a bench carries a synchronizer (`attach_sync`): the host's `lit` reaches every
## client, a late joiner included, and wherever `lit` is set the fire joins or leaves the lit fires
## and can or cannot be put out (coop-networking "Structure state on every peer").

## Its synchronizer's node name.
const SYNC_NAME: StringName = &"StateSync"

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
## Burning now. Setting it (the host's own changes, or the synchronizer on a client) also sets the
## lit fires and the interaction; the morale and the burn time are the host's (light, advance).
var lit: bool = false:
	set(value):
		lit = value
		if is_node_ready():
			_show_lit()
var burn_left_s: float = 0.0
## Burning its last `tuning.fire_low_s`: it takes wood (the Feed point). The host's, synced like `lit`.
var low: bool = false:
	set(value):
		low = value
		if is_node_ready():
			_show_lit()
## la-misma-noche: the tens of seconds of wood left, rounded down: the host's, synced like `lit`, so that a
## friend's screen knows how long it still burns.
var tens_left: int = 0
## Seconds a lighting burns: the tuning's, or the recipe's own (`on_built`).
var burn_s: float = 0.0
## Goes when it goes out, leaving no embers (a fire made on the ground).
var leaves_nothing: bool = false
## The sky over it (the session sets it on a fire it spawns); null burns in any weather.
var climate: ClimateState = null
# Seconds in a row under a weather that puts fires out.
var _wet_s: float = 0.0

@onready var interactable: Interactable = $Interactable
@onready var feed_point: FireFeed = $Feed
## caldero: the pot that can stand on this fire (made here, or before the spawn by `attach_sync`).
var pot: Caldero = null
## a-la-brasa: the sticks that roast over this fire (made like the pot).
var roast: Asador = null


func _ready() -> void:
	interactable.hold_time_s = tuning.fire_put_out_hold_s
	interactable.interacted.connect(_on_interacted)
	feed_point.hold_time_s = tuning.fire_feed_hold_s
	feed_point.interacted.connect(_on_fed)
	pot = Caldero.attach_to(self)
	roast = Asador.attach_to(self)
	# A fire whose spawn says lit (a client's copy, and the host's own before on_built) burns now.
	if lit:
		_burn()
	_show_lit()


## The session's entity spawner adds it to a fire it spawns: `lit` from the host, with the spawn and
## on each change (structure-state-sync design D3).
func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:lit", ".:low", ".:tens_left"])))
	# caldero: the pot and its state exist on every peer before the spawn's first state lands.
	Caldero.attach_to(self)
	add_child(Caldero.sync_for())
	# a-la-brasa: and the sticks, the same way.
	Asador.attach_to(self)
	add_child(Asador.sync_for())


## Called by a BuildSite or the session when the build completes: a built fire is lit. A recipe with
## a burn time of its own sets it, and a ground recipe's fire leaves nothing behind.
func on_built(recipe: RecipeData) -> void:
	if recipe != null:
		burn_s = recipe.burn_s
		leaves_nothing = recipe.ground_craft
	light()


func light() -> void:
	_burn()
	# Smoke rises on the session's world event bus, on the host only (guardacostas-stealth).
	var bus := WorldEvents.of(self)
	if bus != null:
		bus.raise_smoke(global_position, self)
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		var radius_px: float = player.meters.tuning.company_radius_tiles * PlayerBody.TILE_SIZE
		if player.global_position.distance_to(global_position) <= radius_px:
			player.meters.morale_event(SurvivalMeters.MoraleEvent.FIRE_LIT)


# Burning from now on, for the whole burn time.
func _burn() -> void:
	lit = true
	burn_left_s = burn_s if burn_s > 0.0 else tuning.fire_burn_s
	_wet_s = 0.0
	low = burn_left_s <= tuning.fire_low_s


func put_out() -> void:
	lit = false
	low = false
	burn_left_s = 0.0
	# The host's fire goes for good; the session's spawner takes every client's copy with it.
	if leaves_nothing and is_inside_tree() and multiplayer.is_server():
		# caldero: a pot left on it lies on the ground with what was in it.
		if pot != null:
			pot.spill()
		# a-la-brasa: and what was on the sticks, as it was.
		if roast != null:
			roast.spill()
		queue_free()


## Whether `by` can feed it now: lit, burning low, and carrying the feed item. Read on every peer (the
## prompt); the host checks it again when the hold completes.
func can_feed(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or not lit or not low or tuning.fire_feed_item_id.is_empty():
		return false
	return player.inventory.count_id(tuning.fire_feed_item_id) > 0


## Host: `player` puts one feed item on a fire burning low, for `tuning.fire_feed_s` more. False,
## taking nothing, when it cannot be fed.
func feed(player: PlayerBody) -> bool:
	if not can_feed(player) or not player.inventory.remove_id(tuning.fire_feed_item_id, 1):
		return false
	PutFly.tell(self, player, tuning.fire_feed_item_id, 0)
	burn_left_s += tuning.fire_feed_s
	low = burn_left_s <= tuning.fire_low_s
	return true


## Host (agua-dulce, distilling in the pot): `seconds` of burning go at once. False, taking nothing,
## when it is out or has no more than that left.
func burn_off(seconds: float) -> bool:
	if not lit or burn_left_s <= seconds:
		return false
	burn_left_s -= seconds
	low = burn_left_s <= tuning.fire_low_s
	return true


## Burns down by `delta`; goes out at 0.
func advance(delta: float) -> void:
	if not lit:
		return
	# caldero "A fire at midday": standing by a lit fire under the midday sun is hot.
	FireHeat.warm(self, climate, delta)
	burn_left_s -= delta
	if burn_left_s <= 0.0 or _rained_out(delta):
		put_out()
	elif not low and burn_left_s <= tuning.fire_low_s:
		low = true


## al-despertar: how much longer the rain that falls now takes to put it out, of its `puts_out_s`. Only the host
## counts how long it has been under it; on any other peer it may go out now.
func rain_left_s(puts_out_s: float) -> float:
	return maxf(puts_out_s - _wet_s, 0.0) if multiplayer.is_server() else 0.0


# Under a weather that puts fires out for its `fire_extinguish_s` in a row (weather-daynight: a squall).
func _rained_out(delta: float) -> bool:
	var weather: WeatherData = null
	if climate != null and not climate.weather_id.is_empty():
		weather = GameState.content.get_entry(&"weather", climate.weather_id) as WeatherData
	if weather == null or weather.fire_extinguish_s < 0.0:
		_wet_s = 0.0
		return false
	_wet_s += delta
	return _wet_s >= weather.fire_extinguish_s


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)
		tens_left = floori(burn_left_s / 10.0)


# In the lit fires and interactable while lit (its look reads `lit` too).
func _show_lit() -> void:
	if lit:
		add_to_group(PlayerBody.FIRE_GROUP)
	elif is_in_group(PlayerBody.FIRE_GROUP):
		remove_from_group(PlayerBody.FIRE_GROUP)
	interactable.enabled = lit
	feed_point.enabled = lit and low


func _on_interacted(_by: Node) -> void:
	put_out()


func _on_fed(by: Node) -> void:
	if is_inside_tree() and multiplayer.is_server():
		feed(by as PlayerBody)
