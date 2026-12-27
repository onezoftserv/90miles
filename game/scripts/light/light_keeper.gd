class_name LightKeeper
extends Node2D
## la-chismosa, bengala, smouldering-scrub: the session's keeper of lights and smoke. A child node
## named LightKeeper of every CoopSession (never an autoload: it ends with its session), on every
## peer. The host simulates: which players have a lit light in hand and the fuel it burns, the lamps
## set down and theirs, the flares thrown and how long they burn, the one patch of smouldering
## scrub. Clients send nothing here (a lamp is set down and a flare thrown through an item use, the
## smoke stamped out through the interact hold, both the host's); they receive the host's short
## list of marks (who carries a light, where a flare burns, where the smoke is) and build the same
## LightSpot and SmoulderPatch nodes from it, for drawing only. A test steps it by hand (`step`).
## el-apagon: a fitting that lights a place while it runs (the resort's generator, in FIXED_GROUP)
## needs no mark: every peer has its state and stands its spot from it.

const NODE_NAME: StringName = &"LightKeeper"
const HOST_ID: int = 1
const TILE: float = 16.0
## The DECOY effect's `param` that sets the used light down at the feet instead of throwing a flare.
const SET_PARAM: StringName = &"set"
## A message's marks are cut to this many.
const MAX_MARKS: int = 24
## Below this speed (px/s) a body keeps the facing it had.
const FACING_MIN_SPEED: float = 1.0
const BURN_META: StringName = &"light_burn_s"
const FLARED: StringName = &"flared"
## Remembered fire places, at most.
const MAX_BURNED: int = 16
## The island's creature spawner under the session (SandbarIsland.CREATURES_NAME; named here, not
## read from that class, whose script loads the session's, which loads this one).
const CREATURES_NAME: StringName = &"Creatures"
## el-apagon (crafting-inventory "A fixed light"): fittings that light a place while they run (the
## resort's generator) join this group and answer `light_kind_now()` (their LightKind while their light
## stands, else null) and `light_point()` (where it stands, global pixels). Read by method, never by
## class: their scripts load the session's, which loads this one.
const FIXED_GROUP: StringName = &"fixed_lights"
## la-candela-viva: a client's first marks, this soon after its own body is in the run, tell what already burned
## there: a flare among them is not seen thrown.
const JOINED_S: float = 1.5

## What a mark is about (the first entry of a mark). Append-only: marks are sent.
enum Mark {
	CARRIED,
	FLARE,
	SMOKE,
}

var tuning: LightTuning = LightTuning.standard()
var flare_tuning: FlareTuning = FlareTuning.standard()
var smoulder_tuning: SmoulderTuning = SmoulderTuning.standard()
var session: CoopSession = null
## The host's dice for the smoke (seeded per island from the run seed; a test sets its seed).
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## A test's day phase and island number (-1: the session's).
var phase_override: int = -1
var island_index_override: int = -1
## The patch of smouldering scrub, or null.
var smoke: SmoulderPatch = null
## How many patches started (a test reads it).
var smoke_count: int = 0
## Why the last patch ended: &"stamped", &"rain", &"burnt", &"travel".
var smoke_ended: StringName = &""

# Host: the flares burning: [serial, position, seconds left].
var _flares: Array[Array] = []
var _flare_serial: int = 0
var _smoke_serial: int = 0
# Host: who carries a lit light: [peer, item id].
var _carried: Array[Array] = []
# Seconds of fuel burnt toward the next unit, per peer.
var _burn_s: Dictionary[int, float] = {}
var _facing: Dictionary[int, Vector2] = {}
# The marks this peer shows: the host's own, or the last the host sent.
var _marks: Array[Array] = []
var _sent: Array[Array] = []
var _spots: Dictionary[String, LightSpot] = {}
var _burned: Array[Vector2i] = []
var _smoke_day: int = -1
var _smoke_today: int = 0
var _smoke_check_s: float = 0.0
var _smoke_wet_s: float = 0.0
# la-candela-viva, drawing only: seconds this keeper has stood, and the party is leaving the island (its
# lights go with it, with nothing left to die down).
var _stood_s: float = 0.0
var _leaving: bool = false


## The keeper of `of_session`, made on first ask (the session asks when it is ready, so it exists
## on every peer under the same name before any message). Null without a session.
static func of(of_session: CoopSession) -> LightKeeper:
	if of_session == null or not is_instance_valid(of_session):
		return null
	var keeper := of_session.get_node_or_null(NodePath(NODE_NAME)) as LightKeeper
	if keeper == null:
		keeper = LightKeeper.new()
		keeper.name = NODE_NAME
		keeper.session = of_session
		of_session.add_child(keeper)
	return keeper


## Host: an item's DECOY effect used by `actor`: with `param` "set" the light `ref_id` in their hand
## is set down where they stand, with the fuel it has; otherwise a flare is thrown `radius_tiles`
## along their facing and burns `duration_s`.
static func apply_decoy(effect: EffectData, actor: PlayerBody) -> void:
	var keeper := of(CoopSession.of(actor))
	if keeper == null or not keeper.is_host():
		return
	if effect.param == SET_PARAM:
		keeper.set_down(actor, effect.ref_id)
	else:
		keeper.throw_flare(actor, effect.radius_tiles, effect.duration_s)


## lo-armado-cumple: why an item's DECOY effect used by `actor` now would light nothing, or OK. The host
## decides by it and every peer's HUD says it (a client from the way its own body last walked or swam and the
## flares it draws).
static func decoy_reason(effect: EffectData, actor: PlayerBody) -> ItemUser.Reason:
	var keeper := of(CoopSession.of(actor))
	if keeper == null or actor == null or actor.terrain == null:
		return ItemUser.Reason.OK
	if effect.param == SET_PARAM:
		return ItemUser.Reason.LIGHT_WATER if TerrainQuery.is_water(actor.terrain.terrain_at(actor.cell())) else ItemUser.Reason.OK
	if keeper.flares_burning() >= keeper.flare_tuning.max_burning:
		return ItemUser.Reason.FLARES_ENOUGH
	return ItemUser.Reason.FLARE_LOST if keeper.landing_of(actor, effect.radius_tiles) == FlareThrow.NO_SPOT else ItemUser.Reason.OK


func _ready() -> void:
	if session == null:
		session = get_parent() as CoopSession
	if session != null:
		session.island_travel_requested.connect(_on_travel)
		session.join_state_sent.connect(_on_join_state_sent)


func _physics_process(delta: float) -> void:
	if session == null:
		return
	if _connected() and session.body(multiplayer.get_unique_id()) != null:
		_stood_s += delta
	if is_host():
		step(delta)
	else:
		_track_facing()
		refresh()


func is_host() -> bool:
	return _connected() and multiplayer.is_server()


# Whether this peer has a live connection. The keeper outlives it for a moment (the host was lost,
# a takeover closed this copy), and asking a closed peer who it is is an engine error.
func _connected() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


## Whether lights are lit now (the sky's phase is one of `lit_phases`).
func lit_now() -> bool:
	return tuning.is_lit_phase(phase_now())


func phase_now() -> DataEnums.DayPhase:
	if phase_override >= 0:
		return phase_override as DataEnums.DayPhase
	return session.climate.phase if session != null and session.climate != null else DataEnums.DayPhase.DAY


# --- the host's step --------------------------------------------------------------------------

## Host: `delta` seconds of fuel, flares and smoke, then the lights this peer shows.
func step(delta: float) -> void:
	if session == null or not is_host():
		return
	var wet: bool = SmoulderRules.is_wet(_weather())
	_track_facing()
	_step_carried(delta, wet)
	_step_ground(delta, wet)
	_step_flares(delta, wet)
	_track_fires()
	_step_smoke(delta)
	_marks = _host_marks()
	_share()
	refresh()


## The light kind `body` has lit in hand now, or null: a light item in hand, in a lit phase, on a
## living player in play who is not in the water.
func carried_kind(body: PlayerBody) -> LightKind:
	if body == null or not is_instance_valid(body) or not lit_now():
		return null
	if body.meters.dead or body.left_island or body.captive:
		return null
	if body.movement_state == MovementStep.Move.SWIM or body.movement_state == MovementStep.Move.FLOAT or body.movement_state == MovementStep.Move.DIVE:
		return null
	var item := ToolVerbs.held_item(body)
	return tuning.kind_of(item.id) if item != null else null


func _step_carried(delta: float, wet: bool) -> void:
	_carried.clear()
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		var kind := carried_kind(body)
		if kind == null:
			continue
		_carried.append([peer, kind.item_id])
		if kind.fuel_unit_s <= 0.0:
			continue
		var burnt: float = _burn_s.get(peer, 0.0) + delta * (kind.wet_burn_mult if wet else 1.0)
		while burnt >= kind.fuel_unit_s - 0.000001:
			burnt -= kind.fuel_unit_s
			var slot: int = ToolVerbs.held_slot(body)
			if slot == ToolVerbs.NO_SLOT or body.inventory.slots[slot].item_id != kind.item_id:
				burnt = 0.0
				break
			body.inventory.spend_use(slot)
		_burn_s[peer] = burnt


# A lamp set down burns its own fuel where it lies; dry, it is replaced by what it leaves.
func _step_ground(delta: float, wet: bool) -> void:
	if not lit_now() or session.pickups == null:
		return
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion():
			continue
		var kind := tuning.kind_of(item.item_id)
		if kind == null or not kind.burns_on_ground or kind.fuel_unit_s <= 0.0:
			continue
		var data := GameState.content.get_entry(&"items", item.item_id) as ItemData
		if data == null or data.durability <= 0:
			continue
		var burnt: float = float(item.get_meta(BURN_META, 0.0)) + delta * (kind.wet_burn_mult if wet else 1.0)
		while burnt >= kind.fuel_unit_s - 0.000001 and not item.is_queued_for_deletion():
			burnt -= kind.fuel_unit_s
			var left: int = (item.uses_left if item.uses_left > 0 else data.durability) - 1
			if left > 0:
				item.uses_left = left
				continue
			item.count -= 1
			item.uses_left = -1
			if not data.remainder_item_id.is_empty():
				session.spawn_pickup(data.remainder_item_id, 1, item.position)
			if item.count <= 0:
				item.interactable.enabled = false
				item.queue_free()
		item.set_meta(BURN_META, burnt)


func _step_flares(delta: float, wet: bool) -> void:
	for i: int in range(_flares.size() - 1, -1, -1):
		_flares[i][2] = float(_flares[i][2]) - delta * (flare_tuning.wet_burn_mult if wet else 1.0)
		if float(_flares[i][2]) <= 0.0:
			_flares.remove_at(i)


# --- setting down and throwing ------------------------------------------------------------------

## Host: `actor` sets the light `item_id` down where they stand: the unit in hand (else the first
## they carry) leaves the inventory and lies there with the fuel it had. False, changing nothing,
## when they carry none or stand in water.
func set_down(actor: PlayerBody, item_id: StringName) -> bool:
	if not is_host() or actor == null or tuning.kind_of(item_id) == null:
		return false
	if TerrainQuery.is_water(actor.terrain.terrain_at(actor.cell())):
		return false
	var inventory := actor.inventory
	var index: int = ToolVerbs.held_slot(actor)
	if index == ToolVerbs.NO_SLOT or inventory.slots[index].item_id != item_id:
		index = -1
		for i: int in inventory.slots.size():
			if inventory.slots[i].item_id == item_id:
				index = i
				break
	if index < 0:
		return false
	var slot := inventory.slots[index]
	var uses: int = slot.uses_left
	var data := inventory.item_for(item_id)
	slot.count -= 1
	if slot.count <= 0:
		slot.clear()
	elif data != null and data.durability > 0:
		slot.uses_left = data.durability
	inventory.changed.emit()
	var laid := session.spawn_pickup(item_id, 1, actor.position, 0.0, Vector2.INF, actor)
	if laid != null and uses > 0:
		laid.uses_left = uses
	return true


## Host: `actor` throws a flare `throw_tiles` along the way they face; it burns `burn_s` where it
## lands (FlareThrow.landing). Returns the landing spot in session pixels, or FlareThrow.NO_SPOT
## when it is lost to the water or too many burn already.
func throw_flare(actor: PlayerBody, throw_tiles: float, burn_s: float) -> Vector2:
	if not is_host() or actor == null or burn_s <= 0.0 or _flares.size() >= flare_tuning.max_burning:
		return FlareThrow.NO_SPOT
	var spot: Vector2 = landing_of(actor, throw_tiles)
	if spot == FlareThrow.NO_SPOT:
		return spot
	_flare_serial += 1
	_flares.append([_flare_serial, spot, burn_s, session.peer_of(actor)])
	_marks = _host_marks()
	_share()
	refresh()
	return spot


## Where a flare `actor` threw `throw_tiles` now would land, or FlareThrow.NO_SPOT.
func landing_of(actor: PlayerBody, throw_tiles: float) -> Vector2:
	return FlareThrow.landing(actor.position, facing_of(actor), throw_tiles, actor.terrain, flare_tuning.sample_tiles)


## The flares burning now on this peer: the host's own count, or the ones a client draws.
func flares_burning() -> int:
	if is_host():
		return _flares.size()
	var count: int = 0
	for spot: LightSpot in _spots.values():
		if is_instance_valid(spot) and spot.source == LightSpot.Source.FLARE:
			count += 1
	return count


## The way `body` faces: the direction it last walked or swam in of itself on this peer (down before it ever did).
func facing_of(body: PlayerBody) -> Vector2:
	return _facing.get(session.peer_of(body), Vector2.DOWN) if session != null else Vector2.DOWN


## A test's facing for `body`.
func set_facing(body: PlayerBody, facing: Vector2) -> void:
	if facing != Vector2.ZERO:
		_facing[session.peer_of(body)] = facing.normalized()


## Seconds the flares burning now have left, in the order thrown.
func flares_left_s() -> PackedFloat32Array:
	var left := PackedFloat32Array()
	for flare: Array in _flares:
		left.append(float(flare[2]))
	return left


func _track_facing() -> void:
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		if body != null and is_instance_valid(body) and body.own_step.length() > FACING_MIN_SPEED:
			_facing[peer] = body.own_step.normalized()


# --- smouldering scrub ----------------------------------------------------------------------------

## Host: starts the patch in `cell` now (the midday roll's own call; a test's too). Null when one
## already smokes.
func start_smoke(cell: Vector2i) -> SmoulderPatch:
	if not is_host() or _has_smoke():
		return null
	_smoke_serial += 1
	smoke_count += 1
	_smoke_today += 1
	_smoke_wet_s = 0.0
	smoke = _make_patch(_smoke_serial, (Vector2(cell) + Vector2(0.5, 0.5)) * TILE, false)
	smoke.stamped.connect(_on_stamped)
	return smoke


## Host: the patch goes (`why`: &"stamped", &"rain", &"burnt", &"travel").
func end_smoke(why: StringName) -> void:
	if not _has_smoke():
		return
	smoke_ended = why
	smoke.interactable.enabled = false
	if why != &"travel":
		smoke.leave_smoke(self, why == &"rain")
	# After its last look, which says whether it burned with a flame.
	smoke.flared = false
	smoke.queue_free()
	smoke = null


func _has_smoke() -> bool:
	return smoke != null and is_instance_valid(smoke) and not smoke.is_queued_for_deletion()


func _make_patch(serial: int, at: Vector2, flared: bool) -> SmoulderPatch:
	var patch := SmoulderPatch.new()
	patch.name = "Smoke%d" % serial
	patch.position = at
	patch.interactable.hold_time_s = smoulder_tuning.stamp_hold_s
	add_child(patch)
	patch.flared = flared
	return patch


func _step_smoke(delta: float) -> void:
	var tune := smoulder_tuning
	var weather := _weather()
	if _has_smoke():
		if SmoulderRules.is_wet(weather):
			_smoke_wet_s += delta
			if _smoke_wet_s >= weather.fire_extinguish_s:
				end_smoke(&"rain")
				return
		else:
			_smoke_wet_s = 0.0
		smoke.age_s += delta
		if not smoke.flared and smoke.age_s >= tune.window_s:
			smoke.flared = true
			if session.events != null:
				session.events.raise_smoke(smoke.global_position, smoke)
		elif smoke.flared and smoke.age_s >= tune.window_s + tune.smoke_s:
			end_smoke(&"burnt")
		return
	var day: int = session.climate.day if session.climate != null else 1
	if day != _smoke_day:
		_smoke_day = day
		_smoke_today = 0
	var midday: bool = session.climate != null and session.climate.midday and phase_now() == DataEnums.DayPhase.DAY
	if not SmoulderRules.sky_allows(tune, midday, weather) or _smoke_today >= tune.max_per_day or island_index() < tune.first_island_index:
		_smoke_check_s = 0.0
		return
	_smoke_check_s += delta
	if _smoke_check_s < tune.check_every_s:
		return
	_smoke_check_s = 0.0
	var chance: float = tune.chance_random if _burned.is_empty() else tune.chance_near_fire
	if rng.randf() >= chance:
		return
	var grid := session.terrain as GridTerrain
	if grid == null:
		return
	var players: Array[Vector2] = []
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		if body != null and is_instance_valid(body) and not body.meters.dead and not body.left_island:
			players.append(body.position / TILE)
	var cell: Vector2i = SmoulderRules.pick(rng, tune, grid.cells, _burned, players)
	if cell != SmoulderRules.NO_CELL:
		start_smoke(cell)


## The island's number in the run (1-based), from the island's creature spawner; 0 with none.
func island_index() -> int:
	if island_index_override >= 0:
		return island_index_override
	var spawner := session.get_node_or_null(NodePath(CREATURES_NAME)) if session != null else null
	var index: Variant = spawner.get(&"journey_index") if spawner != null else 0
	return index if index is int else 0


func _on_stamped(_by: Node) -> void:
	if is_host():
		end_smoke(&"stamped")


# The cells where a fire has burned on this island (a patch of smoke is no fire).
func _track_fires() -> void:
	if not is_inside_tree():
		return
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		if node is SmoulderPatch or not node is Node2D or CoopSession.of(node) != session:
			continue
		var at: Vector2 = (node as Node2D).global_position / TILE
		var cell := Vector2i(floori(at.x), floori(at.y))
		if not _burned.has(cell) and _burned.size() < MAX_BURNED:
			_burned.append(cell)


func _weather() -> WeatherData:
	if session == null or session.climate == null or session.climate.weather_id.is_empty():
		return null
	return GameState.content.get_entry(&"weather", session.climate.weather_id) as WeatherData


# --- marks: what the host tells the clients -------------------------------------------------------

func _host_marks() -> Array[Array]:
	var marks: Array[Array] = []
	for entry: Array in _carried:
		marks.append([Mark.CARRIED, entry[0], entry[1], Vector2.ZERO])
	for flare: Array in _flares:
		# Whose hand it left, which every peer sees (la-candela-viva).
		marks.append([Mark.FLARE, flare[0], StringName(str(flare[3])), flare[1]])
	if _has_smoke():
		marks.append([Mark.SMOKE, _smoke_serial, FLARED if smoke.flared else &"", smoke.position])
	return marks


# Host: sends the marks when they changed (never each tick: a flare's time left is not in them).
func _share() -> void:
	if _marks == _sent:
		return
	_sent = _marks.duplicate(true)
	if not multiplayer.get_peers().is_empty():
		receive_marks.rpc(_marks)


func _on_join_state_sent(peer_id: int) -> void:
	if is_host() and not _marks.is_empty():
		receive_marks.rpc_id(peer_id, _marks)


## Clients: the host's marks. Anything not from the host, or malformed, is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_marks(marks: Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	_marks = checked_marks(marks)
	_show_smoke()
	refresh()


## Only the well-formed marks of `raw`, at most MAX_MARKS.
static func checked_marks(raw: Array) -> Array[Array]:
	var kept: Array[Array] = []
	for entry: Variant in raw.slice(0, MAX_MARKS):
		if not entry is Array or (entry as Array).size() != 4:
			continue
		var mark: Array = entry
		if not mark[0] is int or not mark[1] is int or not mark[3] is Vector2 or not (mark[3] as Vector2).is_finite():
			continue
		if not (mark[2] is StringName or mark[2] is String) or mark[0] < 0 or mark[0] >= Mark.size():
			continue
		kept.append([mark[0], mark[1], StringName(mark[2]), mark[3]])
	return kept


## Every flare burning now on this peer, as [serial, place in the world's pixels] (HandSounds hears a new one).
func flare_marks() -> Array[Array]:
	var burning: Array[Array] = []
	for mark: Array in _marks:
		if mark[0] == Mark.FLARE:
			burning.append([int(mark[1]), mark[3] as Vector2])
	return burning


# Clients: the copy of the host's patch, by its mark.
func _show_smoke() -> void:
	var found: Array = []
	for mark: Array in _marks:
		if mark[0] == Mark.SMOKE:
			found = mark
	var wanted: String = "Smoke%d" % int(found[1]) if not found.is_empty() else ""
	if _has_smoke() and String(smoke.name) != wanted:
		smoke.interactable.enabled = false
		smoke.leave_smoke(self, SmoulderRules.is_wet(_weather()))
		smoke.queue_free()
		smoke = null
	if found.is_empty():
		return
	if not _has_smoke():
		smoke = _make_patch(int(found[1]), found[3] as Vector2, false)
	smoke.flared = found[2] == FLARED


# --- the lights this peer shows ---------------------------------------------------------------------

## Brings this peer's LightSpot nodes in line with what is lit now: the carried lights and flares of
## the marks, the lamps lying on the ground and a beached raft's lamp (which every peer sees for
## itself).
func refresh() -> void:
	if session == null or not is_inside_tree():
		return
	var wanted: Dictionary[String, bool] = {}
	var lit: bool = lit_now()
	for mark: Array in _marks:
		if mark[0] == Mark.CARRIED:
			var body := session.body(int(mark[1]))
			var kind := tuning.kind_of(mark[2] as StringName)
			if body == null or not is_instance_valid(body) or kind == null:
				continue
			# A lamp changed for a torch in one press is another light.
			var spot := _spot("c%d_%s" % [int(mark[1]), mark[2]], LightSpot.Source.CARRIED, kind, body.global_position, wanted)
			spot.carrier = body
		elif mark[0] == Mark.FLARE and flare_tuning.light != null:
			var thrower := session.body(String(mark[2] as StringName).to_int())
			_spot("f%d" % int(mark[1]), LightSpot.Source.FLARE, flare_tuning.light, to_global(mark[3] as Vector2), wanted, thrower).decoy = true
	if lit and session.pickups != null:
		for node: Node in session.pickups.get_children():
			var item := node as WorldItem
			if item == null or item.is_queued_for_deletion():
				continue
			var kind := tuning.kind_of(item.item_id)
			if kind != null and kind.burns_on_ground:
				_spot("g%d" % item.get_instance_id(), LightSpot.Source.GROUND, kind, item.global_position, wanted, item)
	if lit:
		for node: Node in get_tree().get_nodes_in_group(FIXED_GROUP):
			if not node is Node2D or node.is_queued_for_deletion() or not node.has_method(&"light_kind_now") or CoopSession.of(node) != session:
				continue
			var fixed: Variant = node.call(&"light_kind_now")
			if fixed is LightKind:
				var point: Variant = node.call(&"light_point") if node.has_method(&"light_point") else (node as Node2D).global_position
				_spot("p%d" % node.get_instance_id(), LightSpot.Source.FIXED, fixed, point if point is Vector2 else (node as Node2D).global_position, wanted, node as Node2D)
	if lit and tuning.raft_kind != null:
		for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
			# A beached raft, read by what it carries and never by its class: the raft's script loads
			# the session's, which loads this one.
			var fitted: Variant = node.get(&"fittings")
			if node is Node2D and fitted is Array and (fitted as Array).has(tuning.raft_fitting_id) and CoopSession.of(node) == session:
				_spot("r%d" % node.get_instance_id(), LightSpot.Source.RAFT, tuning.raft_kind, (node as Node2D).global_position, wanted, node as Node2D)
	for key: String in _spots.keys():
		if not wanted.has(key):
			var gone: LightSpot = _spots[key]
			_spots.erase(key)
			if is_instance_valid(gone):
				# Out for every rule now; only its drawing dies down (la-candela-viva).
				gone.leave(_ending(gone))
				if _leaving or _handed_on(gone):
					gone.queue_free()


func _spot(key: String, source: LightSpot.Source, kind: LightKind, at: Vector2, wanted: Dictionary[String, bool], on: Node2D = null) -> LightSpot:
	wanted[key] = true
	var spot: LightSpot = _spots.get(key)
	if spot == null or not is_instance_valid(spot):
		spot = LightSpot.new()
		spot.name = "Light_%s" % key
		spot.source = source
		spot.use_kind(kind)
		spot.z_index = 2
		# la-candela-viva: what it stands on, and how it comes to be: a flare through the air, a fixture's
		# light by the fixture's own beats.
		spot.stands_on = on
		if on != null and on.has_method(&"light_starting"):
			spot.beats = on.call(&"light_starting")
		if source == LightSpot.Source.FLARE and (is_host() or _stood_s > JOINED_S):
			spot.landing_s = FlareLook.FLIGHT_S
		add_child(spot)
		spot.global_position = at
		spot.add_child(LightLook.make(spot))
		spot.dress()
		_spots[key] = spot
	spot.global_position = at
	return spot


# la-candela-viva: `gone` was set down or picked up: the same flame burns on in the light made for it on this
# frame, which takes over at once instead of coming up while the old one dies.
func _handed_on(gone: LightSpot) -> bool:
	for key: String in _spots:
		var spot: LightSpot = _spots[key]
		if spot.kind == gone.kind and spot.is_new() and spot.global_position.distance_to(gone.global_position) <= NightEase.SAME_PX:
			spot.burn_on()
			return true
	return false


# la-candela-viva: the beats a fixture's light dies with, as the fixture says (the generator's cut).
func _ending(spot: LightSpot) -> PackedFloat32Array:
	if spot.stands_on == null or not is_instance_valid(spot.stands_on) or not spot.stands_on.has_method(&"light_ending"):
		return []
	return spot.stands_on.call(&"light_ending")


# The party moved on: nothing of this island's lights or smoke comes along.
func _on_travel(_island_id: StringName, _arrivals: Dictionary, _raft_integrity: float, index: int, _island_hash: String) -> void:
	_flares.clear()
	_carried.clear()
	_burned.clear()
	_smoke_check_s = 0.0
	_smoke_today = 0
	_smoke_day = -1
	if _has_smoke():
		if is_host():
			end_smoke(&"travel")
		else:
			smoke.queue_free()
			smoke = null
	if is_host():
		var run_seed: Variant = session.world_state.get("run_seed", 0)
		rng.seed = hash([run_seed if run_seed is int else 0, index, "smoulder"])
		_marks = _host_marks()
		_share()
	else:
		_marks.clear()
	_leaving = true
	refresh()
	_leaving = false
	# Nor what was still dying down: a burnt flare, a puff, the smoke of a patch put out.
	for child: Node in get_children():
		var stays: bool = child == smoke or (child is LightSpot and _spots.values().has(child))
		if not stays:
			child.queue_free()
