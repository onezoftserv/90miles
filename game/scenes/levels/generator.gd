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
## el-canal-68 (content-data "A generator's words and switches"; island-generation "The buoy's lamp"): its
## prompts and lines are the HUD keys its data's `words` make; one that cannot be stopped burns till its
## fuel is gone and offers nothing while it burns; one that wants the fuel in hand offers a start with a
## dry tank only to a player holding it (whatever shares its cell, the buoy mast's sign, takes the button
## otherwise); its `night_flag` is set by the host the first moment it runs in a lit phase; its look
## (exhaust, where its lamp glows) is its data's.
## la-luz-de-caridad (island-generation "The dark lighthouse's lamp"): its `start_flag` is set by the host
## when it is started; PoiFittings stands one with a `variant_id` only on that chain variant's island.

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Generator_"
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
## el-canal-68: the kinds of its prompts and lines; their HUD keys are made from its data's `words`
## (GeneratorData.prompt_key, line_key): `start_generator`, `generator_started`... for the resort's.
const PROMPT_START: String = "start"
const PROMPT_NO_FUEL: String = "no_fuel"
const PROMPT_STOP: String = "stop"
const PROMPT_FIX: String = "fix"
const FUEL_LEFT_LINE: String = "fuel_left"
const STARTED_LINE: String = "started"
const EMPTY_LINE: String = "empty"
const CUT_LINE: String = "cut"
const FIXED_LINE: String = "fixed"
## A sanity bound on a client's fuel from a message: this many uses of the fuel item.
const MAX_USES: int = 64
## el-farol-del-carguero: the ship's lamp it draws, in the master palette's colours (DB32 valhalla,
## twine, smokey ash's blue and golden fizz).
const LAMP_OUTLINE: Color = Color("222034")
const LAMP_BRASS: Color = Color("d9a066")
const LAMP_GLASS: Color = Color("847e87")
const LAMP_LIT: Color = Color("fbf236")
## lo-que-se-prende: the node its light is drawn on, the shed's bulb as the engine beats, and the two
## smokes of its chimney.
const GLOW_NODE: StringName = &"Glow"
const BULB_LIT: Color = Color("f6dcb4")
const BULB_BRIGHT: Color = Color("ffffff")
const EXHAUST: Color = Color("9badb7", 0.9)
const CUT_SMOKE: Color = Color("222034", 0.9)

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
## Host (tests), el-canal-68: its night flag was set this stay.
var night_flag_set: bool = false

var _session: CoopSession = null
var _light_local: Vector2 = Vector2.ZERO
var _clock_s: float = 0.0
var _drawn: int = -1
var _glow: Node2D = null


func _init() -> void:
	_glow = Node2D.new()
	_glow.name = GLOW_NODE
	_glow.material = CanvasItemMaterial.new()
	(_glow.material as CanvasItemMaterial).light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.draw.connect(_draw_glow)
	add_child(_glow)


## Every peer, with this node in the session at its POI's cell: follows `of_poi`'s generator; its light
## stands on its light POI's cell in `built` (else here), and its apagón is rolled for the island number
## `journey_index` (1-based) of the session's run. With no session (unit tests) it keeps its state as the
## host and sends nothing.
func setup(session: CoopSession, of_poi: PoiData, built: IslandLayout = null, journey_index: int = 1) -> void:
	_session = session
	poi = of_poi
	data = of_poi.generator if of_poi != null else null
	prompt_id = data.prompt_key(PROMPT_START) if data != null else &""
	hold_time_s = data.start_hold_s if data != null else 0.0
	# el-canal-68: a lamp that wants the fuel in hand shares its cell with its mast's sign; offered only
	# to a player holding the jug, it then outranks the sign (a tie goes to the first listed).
	priority = 1 if data != null and data.fuel_in_hand else 0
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
		_glow.queue_redraw()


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
		return
	# el-canal-68: burning in a lit phase sets its night flag (the fisherman sees the buoy's lamp).
	if data != null and not data.night_flag.is_empty() and not night_flag_set and is_dark():
		_set_night_flag()
	if outage != null and not cut_done and is_dark() and outage_due():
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


## el-canal-68: whether `by` is offered it now (the picker asks): not while it burns when it cannot be
## stopped, and, with a dry tank, only with the fuel item in hand when its data wants it there; else
## always (a dry one tells a player with no jug that it needs fuel).
func usable_by(by: Node) -> bool:
	if data == null:
		return false
	match state:
		State.RUNNING:
			return data.stoppable
		State.CUT:
			return true
	if data.fuel_in_hand and needs_fuel():
		return holds_fuel(by)
	return true


## Whether `by` holds the fuel item in hand.
func holds_fuel(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or player.inventory == null or data == null or data.fuel_item_id.is_empty():
		return false
	var index: int = ToolVerbs.held_slot(player)
	return index != ToolVerbs.NO_SLOT and index < player.inventory.slots.size() and player.inventory.slots[index].item_id == data.fuel_item_id and player.inventory.slots[index].count > 0


func prompt_id_for(by: Node) -> StringName:
	if data == null:
		return &""
	match state:
		State.RUNNING:
			return data.prompt_key(PROMPT_STOP)
		State.CUT:
			return data.prompt_key(PROMPT_FIX)
	return data.prompt_key(PROMPT_START) if not needs_fuel() or carries_fuel(by) else data.prompt_key(PROMPT_NO_FUEL)


## The stop's short hold while it runs; cut, the fix's (divided by the best REPAIR_SPEED of a companion
## near it; la-trocha-y-el-alicate: halved with pliers in `by`'s hand); off, the start's when it has fuel or `by` carries a jug, and none otherwise (a press does
## nothing).
func hold_time_for(by: Node) -> float:
	if data == null:
		return 0.0
	match state:
		State.RUNNING:
			return maxf(data.stop_hold_s, 0.0) if data.stoppable else 0.0
		State.CUT:
			return maxf(data.fix_hold_s, 0.0) * ToolVerbs.repair_share(by) / CompanionSkill.repair_factor_at(self)
	if data.fuel_in_hand and needs_fuel() and not holds_fuel(by):
		return 0.0
	return maxf(data.start_hold_s, 0.0) if not needs_fuel() or carries_fuel(by) else 0.0


## Running, the prompt names the hours of fuel left ("la planta (combustible pa' 3 h)"); else the
## prompt's own label. el-canal-68: words with no such line (or one with no hours in it) keep the label.
func prompt_target(_by: Node, locale: String) -> String:
	if state == State.RUNNING and data != null:
		var left: String = words.line(data.line_key(FUEL_LEFT_LINE), locale)
		if left.contains("%d"):
			return left % maxi(1, ceili(fuel_s / DayClock.HOUR_S))
	return ""


# Host: a player's hold completed: a start (pouring a jug in when the tank is empty), a stop or a fix.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or not _is_host() or data == null:
		return
	match state:
		State.RUNNING:
			if data.stoppable:
				_set_state(State.OFF, News.STOPPED)
		State.CUT:
			fixes += 1
			_set_state(State.RUNNING, News.FIXED)
		_:
			if needs_fuel():
				# el-canal-68: a lamp that wants the jug in hand takes only that one.
				if data.fuel_in_hand and not holds_fuel(player):
					return
				var uses: int = _pour(player)
				if uses <= 0:
					return
				fuel_s = data.run_s_for(uses)
			if fuel_s <= 0.0:
				return
			starts += 1
			_set_state(State.RUNNING, News.STARTED)
			# la-luz-de-caridad: lighting it at any hour sets its start flag (the lighthouse's lamp).
			if not data.start_flag.is_empty() and _session != null:
				_session.run_record.set_flag(data.start_flag)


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


# Host, el-canal-68: the first moment it runs in a lit phase sets its night flag in the run's flags
# (mirrored to every client, which reads the flag's line).
func _set_night_flag() -> void:
	night_flag_set = true
	if _session != null:
		_session.run_record.set_flag(data.night_flag)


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
	var kind: String = ""
	match news:
		News.STARTED:
			kind = STARTED_LINE
		News.EMPTY:
			kind = EMPTY_LINE
		News.CUT:
			kind = CUT_LINE
		News.FIXED:
			kind = FIXED_LINE
	var out: Array[String] = ["", ""]
	if not kind.is_empty() and data != null:
		var key: StringName = data.line_key(kind)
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


# Drawing only, over the shed: running, its bulb lit and puffs out of its chimney; cut, a wisp of black
# smoke. el-farol-del-carguero: one that draws its lamp hangs it first.
func _draw() -> void:
	if data != null and data.draws_lamp:
		_draw_lamp(data.lamp_offset)
	if data != null and not data.exhaust:
		return
	if state == State.RUNNING:
		_draw_smoke(EXHAUST, 6.0, 14.0)
	elif state == State.CUT:
		_draw_smoke(CUT_SMOKE, 3.0, 18.0)


# What burns, at the data's `lamp_offset`, on a node of its own that the night's tint does not darken: the
# bulb of the shed, or (el-canal-68) a lamp's flame, which flickers taller.
func _draw_glow() -> void:
	if state != State.RUNNING:
		return
	var lamp: Vector2 = data.lamp_offset if data != null else Vector2(0.0, -14.0)
	var beat: bool = fposmod(_clock_s, 0.5) < 0.25
	if data == null or data.exhaust:
		_glow.draw_rect(Rect2(lamp - Vector2(4.0, 2.0), Vector2(8.0, 4.0)), Color(BULB_LIT, 0.2))
		_glow.draw_rect(Rect2(lamp - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(BULB_LIT, 0.2))
		_glow.draw_rect(Rect2(lamp - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), BULB_BRIGHT if beat else BULB_LIT)
	else:
		_glow.draw_rect(Rect2(lamp.x - 2.0, lamp.y - 2.0, 4.0, 4.0), Color(1.0, 0.8, 0.4, 0.35))
		_glow.draw_rect(Rect2(lamp.x - 1.0, lamp.y - (2.0 if beat else 1.0), 2.0, 3.0 if beat else 2.0), Color(1.0, 0.9, 0.55, 1.0))


# Three puffs one behind the other out of the chimney's mouth, up to `high` px at `speed` px a second: each
# leaves small, swells, leans with the breeze and fades. Whole pixels only.
func _draw_smoke(color: Color, speed: float, high: float) -> void:
	var mouth: Vector2 = data.exhaust_offset if data != null else Vector2(0.0, -16.0)
	for k: int in 3:
		var rise: float = fposmod(_clock_s * speed + float(k) * high / 3.0, high)
		var age: float = rise / high
		var tint := Color(color, color.a * (1.0 - age))
		var at: Vector2 = (mouth + Vector2(roundf(age * 4.0), -rise)).floor()
		if age < 0.3:
			draw_rect(Rect2(at - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), tint)
			continue
		var half: float = 2.0 if age < 0.65 else 3.0
		draw_rect(Rect2(at - Vector2(half, half - 1.0), Vector2(half * 2.0, half * 2.0 - 2.0)), tint)
		draw_rect(Rect2(at - Vector2(half - 1.0, half), Vector2(half * 2.0 - 2.0, 1.0)), tint)
		draw_rect(Rect2(at + Vector2(1.0 - half, half - 1.0), Vector2(half * 2.0 - 2.0, 1.0)), tint)


# A ship's lamp on its bracket, its glass round `at` (dark, or warm while it burns).
func _draw_lamp(at: Vector2) -> void:
	draw_rect(Rect2(at.x - 4.0, at.y - 6.0, 8.0, 12.0), LAMP_OUTLINE)
	draw_rect(Rect2(at.x - 3.0, at.y - 5.0, 6.0, 2.0), LAMP_BRASS)
	draw_rect(Rect2(at.x - 3.0, at.y + 3.0, 6.0, 2.0), LAMP_BRASS)
	draw_rect(Rect2(at.x - 3.0, at.y - 2.0, 6.0, 4.0), LAMP_LIT if state == State.RUNNING else LAMP_GLASS)
	draw_rect(Rect2(at.x - 1.0, at.y - 8.0, 2.0, 2.0), LAMP_OUTLINE)
