class_name Oficio
extends Node
## A player's oficio (recetas-de-oficio): the background they play, the recipes it lets them make,
## the ones this run taught them, and the background's manía. A child of the player's Crafter. It
## sends nothing itself: its two messages travel through the session (`CoopSession.request_background`
## and `receive_background`), whose path exists on every peer for the whole connection. A player's
## body does not: one peer can still hold it while the other has ended the run (a rematch), and a
## message addressed to a node the receiver has freed is an engine error there.
## - The owning peer asks once, when its body appears (`choose`, from the shell with the install's
##   saved background). The host checks the sender owns this body and the id is a background file,
##   keeps the first choice of the run (`PlayerBody.background_id`, host state) and answers that
##   peer alone with what its player is and has learned (`receive_state`), so its crafting list
##   shows what it can make. A second choice changes nothing and is answered the same way (a
##   reconnect).
## - `knows(recipe)`: a recipe with no `backgrounds` is everyone's; one with them is known to those
##   backgrounds, and to a player the run taught (`learn`, host: an NPC's favour or a found text,
##   through EffectData TEACH_RECIPE). The Crafter lists and starts only known recipes, so the host
##   refuses a craft the player does not know whatever the client asked.
## - The manía (`tick`, host, from the Crafter's step): the background's `meter_drain_per_min`
##   wears its meters while the player stands on an island; `work_factor` slows its bench and
##   building work or its mends by the background's BUILD_SPEED and REPAIR_SPEED modifiers.
## Nothing is kept between runs. The same with exactly one player offline: the peer is the host,
## `choose` sets the background at once and nothing is sent.

## This peer's copy changed: the background was set, or a recipe was learned.
signal changed
## This peer's player learned `recipe_id` this run (host, and the owning peer).
signal learned(recipe_id: StringName)

const NODE_NAME: StringName = &"Oficio"
const CONTENT_TYPE: StringName = &"backgrounds"
const RECIPES: StringName = &"recipes"
## A sanity bound on a host message: the recipes one player can have learned.
const MAX_LEARNED: int = 64
const SECONDS_PER_MINUTE: float = 60.0

var body: PlayerBody
# Recipe id -> learned this run. Host state; the owning peer holds a copy.
var _learned: Dictionary[StringName, bool] = {}


## The oficio of `player`, or null (a body with no crafter).
static func of(player: PlayerBody) -> Oficio:
	if player == null or not is_instance_valid(player) or player.crafter == null:
		return null
	return player.crafter.oficio


## The background this player plays; empty before a choice.
func background_id() -> StringName:
	return body.background_id if body != null else &""


## The background's file, or null with none (or with content that has no such file).
func background() -> BackgroundData:
	var id := background_id()
	if id.is_empty() or GameState.content == null:
		return null
	return GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData


## Whether this player can make `recipe`: an open recipe, one of their background's, or one the run
## taught them.
func knows(recipe: RecipeData) -> bool:
	if recipe == null:
		return false
	return recipe.open_to(background_id()) or _learned.has(recipe.id)


## Whether the run taught this player `recipe_id`.
func has_learned(recipe_id: StringName) -> bool:
	return _learned.has(recipe_id)


## The recipes the run taught this player, sorted by id.
func learned_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for id: StringName in _learned:
		ids.append(String(id))
	ids.sort()
	return ids


## The owning peer: this player plays `id`. The host (or solo) sets it at once; a client asks the host.
func choose(id: StringName) -> void:
	var session := CoopSession.of(body) if body != null and is_inside_tree() else null
	if session == null or session.multiplayer.is_server():
		set_background(id)
	else:
		session.ask_background(id)


## Host: sets the background if `id` names a background file and none is set yet. Returns whether it
## was set now.
func set_background(id: StringName) -> bool:
	if body == null or not body.background_id.is_empty() or id.is_empty():
		return false
	if GameState.content == null or not GameState.content.has_entry(CONTENT_TYPE, id):
		return false
	body.background_id = id
	_changed()
	return true


## Host: the run teaches this player `recipe_id` (a recipe file's id). False, changing nothing, for
## an id that is no recipe or one they already make; the owning peer is told.
func learn(recipe_id: StringName) -> bool:
	var session := CoopSession.of(body) if body != null and is_inside_tree() else null
	if session != null and not session.multiplayer.is_server():
		return false
	var recipe := body.crafter.recipe_for(recipe_id, false) if body != null else null
	if recipe == null or knows(recipe):
		return false
	_learned[recipe_id] = true
	_changed()
	learned.emit(recipe_id)
	_tell_owner()
	return true


## Host, each step the player is on an island: the manía's meter wear. A player who is down, dead,
## captive or taken pays nothing.
func tick(delta: float) -> void:
	if body == null or delta <= 0.0 or body.downed or body.captive or body.taken or body.meters.dead:
		return
	var data := background()
	if data == null:
		return
	for meter: DataEnums.Meter in data.meter_drain_per_min:
		var per_min: float = data.meter_drain_per_min[meter]
		if per_min > 0.0:
			body.meters.add(meter, -per_min * delta / SECONDS_PER_MINUTE)


## How fast this player works `recipe` beside its own speed: the background's REPAIR_SPEED for a
## mend, its BUILD_SPEED for anything else. 1 with no background.
func work_factor(recipe: RecipeData) -> float:
	var data := background()
	if data == null or recipe == null:
		return 1.0
	var repair: bool = recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR
	var factor: float = data.factor(ModifierData.Stat.REPAIR_SPEED if repair else ModifierData.Stat.BUILD_SPEED)
	return factor if factor > 0.0 else 1.0


## The host, for the peer that owns this body (the session resolved the sender to it): it plays
## `id`. The answer is what the host holds, whether or not this changed it.
func asked(id: String) -> void:
	if body == null or id.length() > GameSettings.MAX_BACKGROUND_LENGTH:
		return
	set_background(StringName(id))
	_tell_owner()


## The owning peer, from the host (the session checked the sender): its player's background and
## what the run taught them. Anything malformed is dropped.
func take_state(id: String, learned_list: PackedStringArray) -> void:
	if body == null or learned_list.size() > MAX_LEARNED:
		return
	var background_name := StringName(id)
	if not background_name.is_empty() and (GameState.content == null or not GameState.content.has_entry(CONTENT_TYPE, background_name)):
		return
	body.background_id = background_name
	var fresh: Array[StringName] = []
	var now: Dictionary[StringName, bool] = {}
	for entry: String in learned_list:
		var recipe_id := StringName(entry)
		if GameState.content == null or not GameState.content.has_entry(RECIPES, recipe_id):
			continue
		now[recipe_id] = true
		if not _learned.has(recipe_id):
			fresh.append(recipe_id)
	_learned = now
	_changed()
	for recipe_id: StringName in fresh:
		learned.emit(recipe_id)


func _changed() -> void:
	if body != null and body.crafter != null:
		body.crafter.forget_ground()
	changed.emit()


# Host: the peer that owns this body hears its state, unless that peer is the host itself, has
# dropped or there is no session.
func _tell_owner() -> void:
	if not is_inside_tree() or body == null:
		return
	var session := CoopSession.of(body)
	if session != null:
		session.tell_background(session.peer_of(body), String(body.background_id), learned_ids())
