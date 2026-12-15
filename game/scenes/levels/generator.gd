class_name Generator
extends Interactable
## el-apagon (island-generation "The resort's generator", "El apagón"; crafting-inventory "A fixed
## light"; coop-networking "The generator on every peer"): the generator a POI's data names
## (PoiData.generator: the resort's generator shed). PoiFittings stands it on the POI's cell, on every
## peer, under `Generator_<poi id>`.
## - OFF with no fuel (as found): a player carrying the fuel item (a fuel jug) holds interact
##   `start_hold_s` to pour it in whole, `seconds_per_use` of running for each use it had, and it runs;
##   with none the prompt says it needs fuel and a press does nothing. OFF with fuel left (stopped by
##   hand): the same hold starts it, no jug. RUNNING: a short hold stops it, its fuel kept. CUT (the
##   apagón): a hold of `fix_hold_s`, divided by the best repair speed of a companion near it (as the
##   broken well), runs it again on the fuel it had.
## - It burns fuel while it runs, by day too; at none left it stops, and everyone on the island reads so.
## - While it runs it is a fixed light (LightKeeper.FIXED_GROUP): in a lit phase the keeper stands its
##   light kind on the cell of its light's POI (the hotel's anchor), else on the generator.
## - The apagón: when its set piece (`outage_piece_id`) stands this stay (SetPieceSites.rolled, on the run
##   seed and the island's number), the first step it runs in a lit phase with a pack creature hunting a
##   player, or with the piece's trigger holding on the clock (midnight on), the host applies the piece's
##   start effect LIGHTS_OUT: it is cut. Once a stay.
## The host decides everything: every client in the run hears each state with the fuel left (and the
## news, for the line) and counts the fuel down itself, a joiner after its join state. One player
## offline: nothing is sent.

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Generator_"
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
const PROMPT_START: StringName = &"start_generator"
const PROMPT_NO_FUEL: StringName = &"generator_no_fuel"
const PROMPT_STOP: StringName = &"stop_generator"
const PROMPT_FIX: StringName = &"fix_generator"
## HUD text: the running prompt's target with the hours of fuel left, and the lines everyone reads.
const FUEL_LEFT_LINE: StringName = &"generator_fuel_left"
const STARTED_LINE: StringName = &"generator_started"
const EMPTY_LINE: StringName = &"generator_empty"
const CUT_LINE: StringName = &"generator_cut"
const FIXED_LINE: StringName = &"generator_fixed"
## A sanity bound on a client's fuel from a message: this many uses of the fuel item.
const MAX_USES: int = 64

## Append-only: sent.
enum State {
	OFF,
	RUNNING,
	CUT,
}

## What a state message tells, for the line it brings. Append-only: sent.
enum News {
	NONE,
	STARTED,
	STOPPED,
	EMPTY,
	CUT,
	FIXED,
}

var words: HudText = HudText.load_default()
var poi: PoiData = null
var data: GeneratorData = null
## The host's, which every client hears.
var state: int = State.OFF
## Seconds of running left: the host's; a client counts its own down from the host's last message.
var fuel_s: float = 0.0
## The set piece that cuts it this stay (the apagón), or null: rolled the same on every peer, read by
## the host.
var outage: SetPieceData = null
## Host: it was cut this stay.
var cut_done: bool = false
## Tests: 1 reads as a lit phase, 0 as not, -1 asks the session's light keeper.
var dark_override: int = -1
## Host (tests): starts, cuts and fixes made, and state messages sent.
var starts: int = 0
var cuts: int = 0
var fixes: int = 0
var sent_count: int = 0

var _session: CoopSession = null
var _light_local: Vector2 = Vector2.ZERO
var _clock_s: float = 0.0
var _drawn: int = -1


## Every peer, with this node in the session at its POI's cell: follows `of_poi`'s generator; its light
## stands on its light POI's cell in `built` (else here), and its apagón is rolled for the island number
## `journey_index` (1-based) of the session's run. With no session (unit tests) it keeps its state as the
## host and sends nothing.
func setup(session: CoopSession, of_poi: PoiData, built: IslandLayout = null, journey_index: int = 1) -> void:
	_session = session
	poi = of_poi
	data = of_poi.generator if of_poi != null else null
	prompt_id = PROMPT_START
	hold_time_s = data.start_hold_s if data != null else 0.0
	z_index = 1
	_light_local = position
	if data != null and built != null and built.poi_cells.has(data.light_poi_id):
		_light_local = IslandLayout.cell_center(built.poi_cells[data.light_poi_id])
	var seed_value: Variant = session.world_state.get("run_seed", 0) if session != null else 0
	outage = standing_outage(data, seed_value if seed_value is int else 0, journey_index)
	add_to_group(LightKeeper.FIXED_GROUP)
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


## The set piece that cuts `of_data`'s generator on the island `journey_index` of the run `run_seed`,
## when its roll holds there (SetPieceSites.rolled: never at run seed 0), else null.
static func standing_outage(of_data: GeneratorData, run_seed: int, journey_index: int, catalog: ContentCatalog = null) -> SetPieceData:
	if of_data == null or of_data.outage_piece_id.is_empty():
		return null
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var piece := content.get_entry(SET_PIECES, of_data.outage_piece_id) as SetPieceData
	return piece if SetPieceSites.rolled(piece, run_seed, journey_index) else null


func _physics_process(delta: float) -> void:
	advance(delta)


func _process(delta: float) -> void:
	_clock_s += delta
	if state != State.OFF or _drawn != state:
		_drawn = state
		queue_redraw()


## `delta` seconds pass: a running generator burns them; the host stops it at none left and cuts it at
## the apagón's moment.
func advance(delta: float) -> void:
	if state != State.RUNNING:
		return
	fuel_s = maxf(fuel_s - delta, 0.0)
	if not _is_host():
		return
	if fuel_s <= 0.0:
		_set_state(State.OFF, News.EMPTY)
	elif outage != null and not cut_done and is_dark() and outage_due():
		_cut()


## Whether its light is lit now: a lit phase (the light keeper's), or the test's override.
func is_dark() -> bool:
	if dark_override >= 0:
		return dark_override == 1
	var keeper: LightKeeper = LightKeeper.of(_session) if _session != null else null
	return keeper != null and keeper.lit_now()


## Host: whether the apagón's moment has come: a pack creature hunts a player, or every condition of the
## piece's trigger holds on the clock (only clock conditions are read: the night from midnight).
func outage_due() -> bool:
	if outage == null:
		return false
	if pack_hunting(_session):
		return true
	var climate: ClimateState = _session.climate if _session != null else null
	if outage.trigger_conditions.is_empty() or climate == null:
		return false
	for condition: ConditionData in outage.trigger_conditions:
		if condition == null or not ConditionCheck.clock_holds(condition, climate):
			return false
	return true


## Whether a creature of the island's pack (a pack-hunt brain) hunts a player now in `session`.
static func pack_hunting(session: CoopSession) -> bool:
	if session == null or session.entities == null:
		return false
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or not creature.brain is PackHunt:
			continue
		var brain := creature.brain as PackHunt
		if brain.chase_target != null and is_instance_valid(brain.chase_target) and brain.hunts(brain.chase_target):
			return true
	return false


## The light it gives now for the light keeper: its kind while it runs, else null (the keeper stands it
## only in a lit phase).
func light_kind_now() -> LightKind:
	return data.light if data != null and state == State.RUNNING else null


## Where its light stands, in global pixels: on its light POI's cell, else on the generator.
func light_point() -> Vector2:
	var parent := get_parent() as Node2D
	return parent.to_global(_light_local) if parent != null else _light_local


## Whether `by` carries the fuel item.
func carries_fuel(by: Node) -> bool:
	var player := by as PlayerBody
	return player != null and player.inventory != null and data != null and not data.fuel_item_id.is_empty() and player.inventory.count_id(data.fuel_item_id) > 0


## Whether a start now needs a jug from the one who holds: none left in the tank.
func needs_fuel() -> bool:
	return fuel_s <= 0.0


func prompt_id_for(by: Node) -> StringName:
	match state:
		State.RUNNING:
			return PROMPT_STOP
		State.CUT:
			return PROMPT_FIX
	return PROMPT_START if not needs_fuel() or carries_fuel(by) else PROMPT_NO_FUEL


## The stop's short hold while it runs; cut, the fix's (divided by the best REPAIR_SPEED of a companion
## near it); off, the start's when it has fuel or `by` carries a jug, and none otherwise (a press does
## nothing).
func hold_time_for(by: Node) -> float:
	if data == null:
		return 0.0
	match state:
		State.RUNNING:
			return maxf(data.stop_hold_s, 0.0)
		State.CUT:
			return maxf(data.fix_hold_s, 0.0) / CompanionSkill.repair_factor_at(self)
	return maxf(data.start_hold_s, 0.0) if not needs_fuel() or carries_fuel(by) else 0.0


## Running, the prompt names the hours of fuel left ("la planta (combustible para 3 h)"); else the
## prompt's own label.
func prompt_target(_by: Node, locale: String) -> String:
	if state == State.RUNNING:
		return words.line(FUEL_LEFT_LINE, locale) % maxi(1, ceili(fuel_s / DayClock.HOUR_S))
	return ""


# Host: a player's hold completed: a start (pouring a jug in when the tank is empty), a stop or a fix.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or not _is_host() or data == null:
		return
	match state:
		State.RUNNING:
			_set_state(State.OFF, News.STOPPED)
		State.CUT:
			fixes += 1
			_set_state(State.RUNNING, News.FIXED)
		_:
			if needs_fuel():
				var uses: int = _pour(player)
				if uses <= 0:
					return
				fuel_s = data.run_s_for(uses)
			if fuel_s <= 0.0:
				return
			starts += 1
			_set_state(State.RUNNING, News.STARTED)


# Host: one fuel item leaves `player`'s inventory (the one in hand when it is one, else the first),
# whole; returns the uses it had (0: none carried).
func _pour(player: PlayerBody) -> int:
	var inventory := player.inventory
	var index: int = ToolVerbs.held_slot(player)
	if index == ToolVerbs.NO_SLOT or index >= inventory.slots.size() or inventory.slots[index].item_id != data.fuel_item_id:
		index = -1
		for i: int in inventory.slots.size():
			if inventory.slots[i].item_id == data.fuel_item_id and inventory.slots[i].count > 0:
				index = i
				break
	if index < 0:
		return 0
	var slot := inventory.slots[index]
	var item := inventory.item_for(data.fuel_item_id)
	var full: int = item.durability if item != null and item.durability > 0 else 1
	var uses: int = slot.uses_left if slot.uses_left > 0 else full
	slot.count -= 1
	if slot.count <= 0:
		slot.clear()
	elif item != null and item.durability > 0:
		slot.uses_left = item.durability
	inventory.changed.emit()
	return uses


# Host: the apagón's start effects: LIGHTS_OUT cuts it (the only kind read here; the content check
# reports any other).
func _cut() -> void:
	cut_done = true
	for effect: EffectData in outage.on_start_effects:
		if effect != null and effect.kind == EffectData.Kind.LIGHTS_OUT and state == State.RUNNING:
			cuts += 1
			_set_state(State.CUT, News.CUT)


# Host: the state is `now`, told with `news` here and to every client in the run.
func _set_state(now: int, news: int) -> void:
	state = now
	_say(news)
	if _session == null or not is_inside_tree():
		return
	for peer: int in CoopSession.run_peers(self):
		receive_state.rpc_id(peer, state, fuel_s, news)
		sent_count += 1


## Clients: the host's generator is in state `now` with `fuel` seconds left; `news` says what just
## happened, for the line (none for a joiner).
@rpc("authority", "call_remote", "reliable")
func receive_state(now: int, fuel: float, news: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or now < 0 or now >= State.size():
		return
	state = now
	fuel_s = clampf(fuel, 0.0, data.run_s_for(MAX_USES) if data != null else 0.0)
	_say(news)


## The line every player on the island reads for `news` (Spanish, English), or empty words for none.
func line_for(news: int) -> Array[String]:
	var key: StringName = &""
	match news:
		News.STARTED:
			key = STARTED_LINE
		News.EMPTY:
			key = EMPTY_LINE
		News.CUT:
			key = CUT_LINE
		News.FIXED:
			key = FIXED_LINE
	var out: Array[String] = ["", ""]
	if not key.is_empty():
		out = [words.line(key, "es"), words.line(key, "en")]
	return out


func _say(news: int) -> void:
	var said: Array[String] = line_for(news)
	if not said[0].is_empty() and _session != null:
		NoteLabel.show_in(_session, said[0], said[1])


# Host: a joiner or a rejoined player hears the state, after the world state that loads its island.
func _send_to(peer: int) -> void:
	if _is_host() and is_inside_tree() and peer != HOST_ID and multiplayer.get_peers().has(peer):
		receive_state.rpc_id(peer, state, fuel_s, News.NONE)
		sent_count += 1


func _is_host() -> bool:
	return not is_inside_tree() or multiplayer.is_server()


# Drawing only, over the shed: running, a lit bulb by the door and exhaust puffs; cut, a wisp of black
# smoke.
func _draw() -> void:
	if state == State.RUNNING:
		var beat: bool = fposmod(_clock_s, 0.5) < 0.25
		draw_rect(Rect2(-1.0, -15.0, 2.0, 2.0), Color(1.0, 0.95, 0.7, 1.0) if beat else Color(1.0, 0.85, 0.5, 1.0))
		for k: int in 3:
			var rise: float = fposmod(_clock_s * 6.0 + float(k) * 4.0, 12.0)
			draw_rect(Rect2(5.0 + float(k % 2), -16.0 - rise, 2.0, 2.0), Color(0.55, 0.55, 0.55, 1.0 - rise / 12.0))
	elif state == State.CUT:
		for k: int in 3:
			var rise: float = fposmod(_clock_s * 3.0 + float(k) * 5.0, 15.0)
			draw_rect(Rect2(4.0 + float(k % 2) * 2.0, -14.0 - rise, 2.0, 2.0), Color(0.13, 0.13, 0.2, 1.0 - rise / 15.0))
