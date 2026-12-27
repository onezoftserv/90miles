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
##   wears its meters while the player stands on an island (oficio-cierto: a manía bound to dry
##   land, the Pescador's, pays only with no water within `drain_away_from_water_tiles`);
##   `work_factor` slows its bench and building work or its mends by the background's BUILD_SPEED
##   and REPAIR_SPEED modifiers.
## - The kit (oficio-cierto, `set_background`, host): the background's `starting_items` go into the
##   player's inventory once, as the run sets the background. A second choice, a rejoin or a resumed
##   client sets nothing, so it hands nothing.
## - A loan (el-manual "Te tiro un cabo", `lend`, host: EffectData TEACH_RECIPE with param `lend`
##   and its count): a recipe the player does not know is theirs for that many makes; each one made
##   spends a use (`spend`: from the Crafter for a bench craft, from the Raft when a mend or fitting
##   job opens) and the last one takes the recipe away again. The
##   owning peer's copy rides in the same message as what it has learned, as `id:uses` entries.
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
## el-manual: the EffectData param that makes a TEACH_RECIPE a loan of `count` uses.
const LEND_PARAM: StringName = &"lend"
## A lent recipe in the host's message to the owner: "<recipe id>:<uses left>".
const LENT_MARK: String = ":"
## A sanity bound on the uses one loan can carry.
const MAX_USES: int = 9
## oficio-cierto: how often a water-bound manía looks for water around the player (the tide moves it).
const WATER_LOOK_S: float = 0.5

var body: PlayerBody
# Recipe id -> learned this run. Host state; the owning peer holds a copy.
var _learned: Dictionary[StringName, bool] = {}
# el-manual: recipe id -> uses left of a loan. Host state; the owning peer holds a copy.
var _lent: Dictionary[StringName, int] = {}
## sabor: this player's Sabor meter and songs (it acts only for a Músico). Made in `_ready` on
## every peer.
var sabor: Sabor = null
## la-practica: this player's skills that grow with use. Made in `_ready` on every peer.
var practica: Practica = null
## el-recomendado: on a peer that is neither the host nor this body's owner, the dialogue the host
## said this player speaks from (those peers are never told the background itself).
var told_voice_id: StringName = &""
var _tells_joiners: bool = false
# oficio-cierto: the last look for water around the player, and the seconds until the next.
var _water_near: bool = false
var _water_look_s: float = 0.0


func _ready() -> void:
	sabor = Sabor.new()
	sabor.name = Sabor.NODE_NAME
	sabor.body = body
	add_child(sabor)
	practica = Practica.new()
	practica.name = Practica.NODE_NAME
	practica.body = body
	add_child(practica)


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


## el-recomendado: the dialogue whose lines this player speaks in place of the common ones (the
## meter-voice keys and `quick_chat`): their background's `voice_dialogue_id` where the background
## is known (the host, the owner), else what the host told this peer. Empty: the common lines.
func voice_id() -> StringName:
	var data := background()
	if data != null:
		return data.voice_dialogue_id
	return told_voice_id


## The voice of `player` (see `voice_id`), empty for none.
static func voice_of(player: PlayerBody) -> StringName:
	var oficio := of(player)
	return oficio.voice_id() if oficio != null else &""


## el-recomendado: what `player` says for quick-chat `slot` in `locale` when their background has a
## voice of its own; "" for the common phrase.
static func quick_line(player: PlayerBody, slot: int, locale: String) -> String:
	var voice := voice_of(player)
	if voice.is_empty() or GameState.content == null:
		return ""
	return QuickChatPhrases.from_dialogue(GameState.content.get_entry(QuickChatPhrases.CONTENT_TYPE, voice) as DialogueData).text(slot, locale, player.is_woman())


## A peer that is neither the host nor the owner, from the host (the session checked the sender):
## the dialogue this player speaks from. An id that is no dialogue file is dropped.
func take_voice(id: String) -> void:
	if id.length() > GameSettings.MAX_BACKGROUND_LENGTH:
		return
	var named := StringName(id)
	if not named.is_empty() and (GameState.content == null or not GameState.content.has_entry(QuickChatPhrases.CONTENT_TYPE, named)):
		return
	told_voice_id = named


## Whether this player can make `recipe`: an open recipe, one of their background's, or one the run
## taught them.
func knows(recipe: RecipeData) -> bool:
	if recipe == null:
		return false
	return recipe.open_to(background_id()) or _learned.has(recipe.id) or _lent.get(recipe.id, 0) > 0


## el-manual: the makes left of a recipe somebody lent this player; 0 for none (a recipe they know
## for good has no count).
func uses_left(recipe_id: StringName) -> int:
	return _lent.get(recipe_id, 0)


## The mark a lent recipe carries on the crafting list: " (2)" for two makes left; "" for a recipe
## known for good, or with no oficio (a freed body's).
static func uses_mark(oficio: Oficio, recipe_id: StringName) -> String:
	if oficio == null or not is_instance_valid(oficio) or oficio.uses_left(recipe_id) <= 0:
		return ""
	return " (%d)" % oficio.uses_left(recipe_id)


## Whether this player has `recipe_id` for good (their oficio's, or learned): there is nothing to lend
## or teach them.
func knows_for_good(recipe_id: StringName) -> bool:
	var recipe := body.crafter.recipe_for(recipe_id, false) if body != null else null
	return recipe != null and (recipe.open_to(background_id()) or _learned.has(recipe_id))


## Host: somebody lends this player `recipe_id` for `uses` makes. False, changing nothing, for an id
## that is no recipe, one they already know for good, or no uses; a second loan of the same recipe
## adds its uses (up to MAX_USES). The owning peer is told.
func lend(recipe_id: StringName, uses: int) -> bool:
	var session := CoopSession.of(body) if body != null and is_inside_tree() else null
	if session != null and not session.multiplayer.is_server():
		return false
	var recipe := body.crafter.recipe_for(recipe_id, false) if body != null else null
	if recipe == null or uses <= 0 or knows_for_good(recipe_id):
		return false
	_lent[recipe_id] = mini(_lent.get(recipe_id, 0) + uses, MAX_USES)
	_changed()
	_tell_owner()
	return true


## Host: this player made `recipe_id` once. A lent recipe loses a use, and with the last one the
## recipe itself. Returns whether a use was spent.
func spend(recipe_id: StringName) -> bool:
	if not _lent.has(recipe_id):
		return false
	var session := CoopSession.of(body) if body != null and is_inside_tree() else null
	if session != null and not session.multiplayer.is_server():
		return false
	_lent[recipe_id] -= 1
	if _lent[recipe_id] <= 0:
		_lent.erase(recipe_id)
	_changed()
	_tell_owner()
	return true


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


## What the host tells the owning peer: the learned ids, then each loan as "<id>:<uses>", sorted.
func state_list() -> PackedStringArray:
	var entries: PackedStringArray = learned_ids()
	var loans := PackedStringArray()
	for id: StringName in _lent:
		loans.append("%s%s%d" % [id, LENT_MARK, _lent[id]])
	loans.sort()
	entries.append_array(loans)
	return entries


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
	# oficio-cierto: the kit goes in before anyone hears of the change, so the crafting list and
	# the inventory a client is told about agree.
	_hand_kit()
	_changed()
	_tell_voice()
	# la-practica: the background's own skills start at their level.
	if practica != null:
		practica.seed_own()
	return true


## oficio-cierto: the item ids and counts this player's background starts a run with, in the data's
## order; empty with no background or no kit.
func kit() -> Dictionary[StringName, int]:
	var data := background()
	var found: Dictionary[StringName, int] = {}
	if data == null:
		return found
	for id: StringName in data.starting_items:
		if data.starting_items[id] > 0:
			found[id] = data.starting_items[id]
	return found


# oficio-cierto, host (or offline): the background's kit goes into the inventory, unit by unit, as
# far as the bags and the weight limit allow.
func _hand_kit() -> void:
	if body == null or body.inventory == null:
		return
	var items: Dictionary[StringName, int] = kit()
	for id: StringName in items:
		body.inventory.add(id, items[id])
	# el-cinto: a wearable in the kit starts on (the Ex-militar's belt round the waist), one per place.
	for id: StringName in items:
		var item := body.inventory.item_for(id)
		if item == null or item.equip_slot == ItemData.EquipSlot.NONE or body.inventory.worn_slot(item.equip_slot) >= 0:
			continue
		for i: int in body.inventory.slots.size():
			if body.inventory.slots[i].item_id == id:
				body.inventory.wear(i)
				break


## Host: the run teaches this player `recipe_id` (a recipe file's id). False, changing nothing, for
## an id that is no recipe or one they already make; the owning peer is told.
func learn(recipe_id: StringName) -> bool:
	var session := CoopSession.of(body) if body != null and is_inside_tree() else null
	if session != null and not session.multiplayer.is_server():
		return false
	var recipe := body.crafter.recipe_for(recipe_id, false) if body != null else null
	# el-manual: a recipe only on loan is still learned for good.
	if recipe == null or recipe.open_to(background_id()) or _learned.has(recipe_id):
		return false
	_learned[recipe_id] = true
	# What is known for good needs no loan.
	_lent.erase(recipe_id)
	_changed()
	learned.emit(recipe_id)
	_tell_owner()
	return true


## Host, each step the player is on an island: the manía's meter wear. A player who is down, dead,
## captive or taken pays nothing. el-aire-de-todos: it is wear and not an effort, so an oficio that
## tires sooner still gets its breath back standing still.
func tick(delta: float) -> void:
	if body == null or delta <= 0.0 or body.downed or body.captive or body.taken or body.meters.dead:
		return
	var data := background()
	if data == null:
		return
	if data.drain_away_from_water_tiles > 0 and _by_the_water(data.drain_away_from_water_tiles, delta):
		return
	for meter: DataEnums.Meter in data.meter_drain_per_min:
		var per_min: float = data.meter_drain_per_min[meter]
		if per_min > 0.0 and not _looked_after(meter):
			body.meters.wear(meter, per_min * delta / SECONDS_PER_MINUTE)


## al-despertar: what the manía wears off each meter where the player stands now, points a second. Every peer that
## knows the background.
func wear_per_s() -> Dictionary[DataEnums.Meter, float]:
	var wears: Dictionary[DataEnums.Meter, float] = {}
	var data := background()
	if data == null or (data.drain_away_from_water_tiles > 0 and water_within(body, data.drain_away_from_water_tiles)):
		return wears
	for meter: DataEnums.Meter in data.meter_drain_per_min:
		wears[meter] = 0.0 if _looked_after(meter) else maxf(data.meter_drain_per_min[meter], 0.0) / SECONDS_PER_MINUTE
	return wears


# lo-que-dice-la-regla: in the family's bed the house sees to thirst and hunger (la-cama), the manía's too.
func _looked_after(meter: DataEnums.Meter) -> bool:
	return body.rest_state == PlayerBody.REST_BED and (meter == DataEnums.Meter.THIRST or meter == DataEnums.Meter.HUNGER)


# oficio-cierto: whether a water cell lies within `tiles` of the player's cell (their own included),
# looked at again every WATER_LOOK_S, so a tide that comes in or goes out is noticed.
func _by_the_water(tiles: int, delta: float) -> bool:
	_water_look_s -= delta
	if _water_look_s > 0.0:
		return _water_near
	_water_look_s = WATER_LOOK_S
	_water_near = water_within(body, tiles)
	return _water_near


## oficio-cierto: whether `player` stands within `tiles` of a water cell (deep, shallows or brackish),
## by the ground they read; false with no player.
static func water_within(player: PlayerBody, tiles: int) -> bool:
	if player == null or player.terrain == null:
		return false
	var here: Vector2i = player.cell()
	for dy: int in range(-tiles, tiles + 1):
		for dx: int in range(-tiles, tiles + 1):
			if TerrainQuery.is_water(player.terrain.terrain_at(here + Vector2i(dx, dy))):
				return true
	return false


## How fast this player works `recipe` beside its own speed: the background's REPAIR_SPEED for a
## mend, its BUILD_SPEED for anything else (1 with no background), times what they carry and wear,
## times the work factor of a song they hear (sabor; 1 with none).
func work_factor(recipe: RecipeData) -> float:
	var data := background()
	if recipe == null:
		return song_factor()
	var repair: bool = recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR
	var stat: ModifierData.Stat = ModifierData.Stat.REPAIR_SPEED if repair else ModifierData.Stat.BUILD_SPEED
	# los-recuerdos: a keepsake the player carries works too (the almendrón key: building x1.2);
	# equipment: so does a tool (the pliers: building x1.5), each item once.
	var kept: float = Equipo.factor(body, stat, ModifierData.Context.ON_LAND)
	if data == null:
		return kept * song_factor()
	var factor: float = data.factor(stat)
	return (factor if factor > 0.0 else 1.0) * kept * song_factor()


## sabor: `work_factor` times what a song this player hears adds to their work (1 with none).
func song_factor() -> float:
	return Sabor.work_boost(body)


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
	var loans: Dictionary[StringName, int] = {}
	for entry: String in learned_list:
		# el-manual: a loan is "<id>:<uses>"; anything else after the mark is dropped.
		var parts: PackedStringArray = entry.split(LENT_MARK)
		var recipe_id := StringName(parts[0])
		if GameState.content == null or not GameState.content.has_entry(RECIPES, recipe_id):
			continue
		if parts.size() > 1:
			if parts.size() == 2 and parts[1].is_valid_int() and parts[1].to_int() > 0:
				loans[recipe_id] = mini(parts[1].to_int(), MAX_USES)
			continue
		now[recipe_id] = true
		if not _learned.has(recipe_id):
			fresh.append(recipe_id)
	_learned = now
	_lent = loans
	_changed()
	for recipe_id: StringName in fresh:
		learned.emit(recipe_id)


# el-recomendado, host: every other peer hears which dialogue this player speaks from, now and
# whenever a peer joins. Nothing for a background with the common voice, or outside a session.
func _tell_voice(_joiner: int = 0) -> void:
	if not is_inside_tree() or body == null or not is_instance_valid(body):
		return
	var data := background()
	var session := CoopSession.of(body)
	if data == null or data.voice_dialogue_id.is_empty() or session == null:
		return
	if not _tells_joiners:
		_tells_joiners = true
		session.join_state_sent.connect(_tell_voice)
	session.tell_voice(session.peer_of(body), String(data.voice_dialogue_id))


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
		session.tell_background(session.peer_of(body), String(body.background_id), state_list())
