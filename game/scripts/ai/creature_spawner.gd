class_name CreatureSpawner
extends Node
## Host only: puts an island's creatures in the session from their spawn rules (creatures-ai), and
## runs its night raid (RaidDirector, island-threats).
## Rules without phases fire once at setup (the offshore shark); rules with phases fire when one of
## them begins and nothing of that rule is alive (crabs at night, gulls from dawn). A creature's
## despawn phases remove it. A creature with a FIRE_LIGHT-DISPERSE counter spawns half as many
## while a fire burns, and half of the living ones leave when a fire is lit. Nothing here names a
## creature: a new file with a rule spawns with no edit. Clients receive the spawns and do nothing.

## Open-water spawns stay within this many tiles of land, so the creature is near the island.
const OFFSHORE_MAX_TILES: int = 10
const WORLD_SEED: int = 90
## el-viejo: how far from a POI's anchor a creature it names may be placed, in tiles.
const POI_REACH_TILES: int = 6
## el-cocodrilo: a channel's water lies more than this many tiles from deep water (as PoiPlacer reads one).
const CHANNEL_FROM_SEA_TILES: int = 3

## The party the counts scale for; the island sets `auto_party` to read it from the session.
var party_size: int = 1
var auto_party: bool = false
## The island's ramp stage (Journey.stage of its index); the island sets it before `setup`.
var stage: int = 0
var session: CoopSession
var layout: IslandLayoutData
var built: IslandLayout
## el-viejo: the island's placed POIs ({id, anchor}), read once by island_pois().
var pois: Array[Dictionary] = []
var _pois_read: bool = false
var nav: CreatureNav
var world: CreatureWorld = CreatureWorld.new()
## The spot meters' one stepper (guardacostas-stealth decision 5): the host steps it each physics
## tick, after the boats have moved. Patrol boats register here when they spawn.
var watch: PatrolWatch = PatrolWatch.new()

## The island's number in the run (1-based); 0 reads it from the session's IslandTravel (1 without
## one). The island sets it before `setup`. island-threats: the raid's grace and token islands.
var journey_index: int = 0
## island-threats: the island's night raid and its nest (host only; made in `setup`).
var raid: RaidDirector = RaidDirector.new()

## la-isla-descansa: stops the island's creatures while everybody is at sea (host only).
var rest: IslandRest = IslandRest.new()

## noisy-nests, perro-flaco: the creatures that stand at posts on this island (host only).
var posts: Array[Node2D] = []
## el-norte: the reefs' clock (levels by the stay, from the island's stage); a test may hand its own.
var norte_tuning: NorteTuning = NorteTuning.standard()
## el-norte: the party the island began with, whose size stretches the norte's thresholds (a death
## on the island does not bring the norte on sooner).
var norte_party: int = 1
## el-rastro: the island's trail of tracks, on every peer (null before `setup`).
var trails: TrailKeeper = null

var _catalog: ContentCatalog
var _live: Dictionary[String, Array] = {}
# el-acta: the island's patrol in port, host only: seconds left by spawn-rule key ("<id>:<index>") of a
# PATROL creature. A rule held here spawns nothing until its time is up.
var _in_port: Dictionary[String, float] = {}
# el-acta: how many boats a rule had on the island when they went to port; they come back unrolled. A
# rule held from the island's start is absent and rolls as on any island when its time is up.
var _in_port_boats: Dictionary[String, int] = {}
# el-acta with los-cuatro: how many of those boats swept (the island's own roll); the rest were a
# bigger party's extra boats, which come back not sweeping.
var _in_port_sweepers: Dictionary[String, int] = {}
var _fire_seen: bool = false
var _patrol_stream: RandomNumberGenerator = null
## ladrones-de-pesca: creature ids another creature on this island replaced, and the rules' own dice.
var _replaced: Dictionary[StringName, bool] = {}
var _own_streams: Dictionary[StringName, RandomNumberGenerator] = {}
var _own_missed: Dictionary[String, bool] = {}
## la-misma-suerte: whether the island waited for the trip in its lobby. Its boats are then those of one player, as
## they were when it was laid out before anybody was in it: a party's second boat would be on its lap beside the beach
## in the trip's first second, and the first island gives no landing grace.
var _from_lobby: bool = false
## la-misma-suerte: the hour's dice made since it began, by [creature id, rule, day, phase].
var _hour_streams: Dictionary[Array, RandomNumberGenerator] = {}
## la-moto: the dice of the patrols that name their own stream, by that name.
var _patrol_streams: Dictionary[StringName, RandomNumberGenerator] = {}
# el-desembarco-ligero: the cells a creature may spawn on, in the grid's order, with each one's terrain
# (as a bit) and tiles from land. They read only the island as built, which never changes, and every
# rule asks for some of them at every phase.
var _spot_cells: Array[Vector2i] = []
var _spot_kinds: PackedInt32Array = []
var _spot_near: PackedInt32Array = []


## Reads the island. Nothing spawns until `spawn_permanent` or `start`. `as_built`: the island's own
## reading of the layout, when the caller has it (the spawner only reads it).
func setup(for_session: CoopSession, layout_data: IslandLayoutData, catalog: ContentCatalog = null, as_built: IslandLayout = null) -> void:
	session = for_session
	layout = layout_data
	_catalog = catalog if catalog != null else GameState.content
	session.creature_catalog = _catalog
	built = as_built if as_built != null else IslandLayout.build(layout)
	_spot_cells.clear()
	nav = CreatureNav.build(built.terrain, built.size)
	world.terrain = built.terrain
	world.nav = nav
	world.pickups = session.pickups
	world.record = session.run_record
	world.events = session.events
	watch.world = world
	if session.events != null:
		session.events.world = world
	world.rng.seed = WORLD_SEED
	# guardacostas-capture: a docked boat lands its squad through the session, and its soldiers join
	# this watch; their random walk is seeded from the run and the island.
	world.spawner = _spawn_squad_member
	world.watch = watch
	world.catalog = _catalog
	world.island_id = layout.id
	var run_seed: Variant = session.world_state.get("run_seed", 0)
	world.island_run_seed = run_seed if run_seed is int else 0
	raid.setup(self, _island_index(), stage)
	# el-rastro: the island's tracks are worked out here on every peer, after the island is built.
	trails = TrailKeeper.furnish(session, built, nav, layout, journey_index, world)


## Host: spawns the creatures that need no phase (the offshore shark).
func spawn_permanent() -> void:
	if session.multiplayer.is_server():
		if auto_party:
			party_size = 1 if _from_lobby else session.island_difficulty().players
		_spawn_rules(null)
		raid.place_nest()
		# noisy-nests, perro-flaco: the colony, the tied dog and the stray, rolled for this island.
		for creature: Creature in CreaturePosts.place(self):
			posts.append(creature)


## Follows the day from now on, or from the start of the trip while its lobby is open. Deferred: the island is set
## up before the session's peer is connected, and only then is it known whether this peer is the host.
func start() -> void:
	_begin.call_deferred()


func _begin() -> void:
	if not is_inside_tree() or not session.multiplayer.is_server():
		return
	if session.phase == CoopSession.Phase.LOBBY:
		# la-misma-suerte: the first island waits for the trip, so nobody finds it eaten by a long lobby.
		set_physics_process(false)
		_from_lobby = true
		if not session.run_started.is_connected(_begin):
			session.run_started.connect(_begin, CONNECT_ONE_SHOT)
		return
	set_physics_process(true)
	# islas-grandes: the patrol's landing grace runs on islands reached by a crossing (2 on); the
	# first island is where the run starts, nobody lands there.
	world.island_age_s = 0.0 if _island_index() > 1 else INF
	# la-vigilancia: the stay is counted on every island, the first included.
	world.stay_s = 0.0
	# el-norte: a new island's sea is calm.
	_write_norte(0)
	spawn_permanent()
	norte_party = maxi(party_size, 1)
	WeatherManager.phase_changed.connect(apply_phase)
	apply_phase(WeatherManager.phase())


func _exit_tree() -> void:
	if WeatherManager.phase_changed.is_connected(apply_phase):
		WeatherManager.phase_changed.disconnect(apply_phase)


# The world and the watch point at each other, a reference cycle that would keep both (and every
# resource they reach, the whole content catalog included) alive after the island is gone.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		world.watch = null
		watch.world = null


func _physics_process(delta: float) -> void:
	if session != null and session.multiplayer.is_server():
		rest.step(session)
		check_fires()
		world.island_age_s += maxf(delta, 0.0)
		# la-vigilancia: the wait that counts is the one with a raft on the beach (built, or beached on
		# landing): the time it takes to build one is not waiting. primera-hora: nor is the wait the
		# game asks for: while a boat would see a launch from the raft (by day), the clock holds.
		# la-espera-del-ciclon: nor the hurricane's, which keeps every raft ashore until it has passed.
		var beached: Array[Node2D] = world.rafts()
		if not beached.is_empty() and not _storm_holds() and not LaunchSight.waits_for_dark(session, beached[0].global_position):
			world.stay_s += maxf(delta, 0.0)
		# el-norte: on the reefs the sea builds with that same stay.
		_write_norte(norte_tuning.level_for(world.stay_s, stage, norte_party))
		watch.step(delta)
		raid.step(delta)
		_tick_port(delta)


# Whether the island's hurricane keeps every route ashore now.
func _storm_holds() -> bool:
	var hurricane := HurricaneKeeper.of(session)
	return hurricane != null and hurricane.sea_closed()


## The island's living creatures of `id` (all of them when empty). A passing creature (the
## crossing's shark) is not the island's, so phases, fires and counts never touch it.
func creatures(id: StringName = &"") -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.is_passing():
			continue
		if id.is_empty() or creature.data.id == id:
			found.append(creature)
	return found


## A phase began: despawn what leaves, spawn what the phase brings.
func apply_phase(phase: DataEnums.DayPhase) -> void:
	if auto_party:
		party_size = session.island_difficulty().players
	world.phase = phase
	for creature: Creature in creatures():
		if creature.data.despawn_phases.has(phase):
			_remove(creature)
	# los-cangrejos-hacen-cola: a kind that leaves now starts counting its pinches again the next time.
	for id: StringName in world.thief_pinches.keys():
		if _data(id).despawn_phases.has(phase):
			world.thief_pinches.erase(id)
	_fire_seen = not world.lit_fires().is_empty()
	_hour_streams.clear()
	_spawn_rules(phase)
	raid.on_phase(phase)


## A fire lit since the last check sends half the living fire-shy creatures away.
func check_fires() -> void:
	var burning: bool = not world.lit_fires().is_empty()
	if burning and not _fire_seen:
		for id: StringName in _ids():
			var data := _data(id)
			if not _is_fire_shy(data):
				continue
			var living := creatures(id)
			for i: int in living.size() / 2:
				_remove(living[living.size() - 1 - i])
	_fire_seen = burning


# Host (el-norte): the island's norte level is `level`; a change goes to every client with the sky.
func _write_norte(level: int) -> void:
	if session == null or session.sky == null:
		return
	if session.sky.set_norte(level):
		session.send_sky()


## The island's number in the run (1-based).
func island_index() -> int:
	return _island_index()


# The island's number in the run: the one set, else the session's travel history, else 1.
func _island_index() -> int:
	if journey_index > 0:
		return journey_index
	var travel := IslandTravel.of(session)
	return maxi(travel.history.current_index(), 1) if travel != null else 1


## el-viejo: the id of the chain this island belongs to (the travel's), else the layout's own id.
func chain_id() -> StringName:
	var travel := IslandTravel.of(session) if session != null else null
	if travel != null and not travel.history.current_id().is_empty():
		return travel.history.current_id()
	return layout.id if layout != null else &""


## el-viejo: the island's POIs, {id, anchor}: the layout's route starts that name a POI (the
## mangrove's stranded skiff, `esquife_varado`), then the standing POIs a chain's generated island
## keeps (a handmade layout has none), each once (los-remos: the dock the rowboat starts at). Read
## once; a test may set `pois` first.
func island_pois() -> Array[Dictionary]:
	if _pois_read:
		return pois
	_pois_read = true
	if layout != null:
		for route: StringName in layout.route_start_pois:
			if layout.route_starts.has(route):
				pois.append({"id": layout.route_start_pois[route], "anchor": layout.route_starts[route]})
	var id: StringName = chain_id()
	var chain := _catalog.get_entry(&"chains", id) as ChainData if _catalog != null else null
	if chain == null or _catalog.get_entry(&"islands", id) != null:
		return pois
	# los-remos: a standing POI a route starts at (the lighthouse's dock) is listed once.
	for placed: Dictionary in IslandSource.generated_island(chain, _island_index(), world.island_run_seed, _catalog).pois:
		if not _listed(placed["id"], placed["anchor"]):
			pois.append(placed)
	return pois


# los-remos: whether `pois` already holds POI `poi_id` at `anchor`.
func _listed(poi_id: StringName, anchor: Vector2i) -> bool:
	for known: Dictionary in pois:
		if known["id"] == poi_id and known["anchor"] == anchor:
			return true
	return false


## el-viejo: up to `count` spots per POI the rule names, on the rule's terrain nearest each POI's
## anchor (within POI_REACH_TILES; the anchor itself when the rule names no terrain).
func poi_spots(rule: CreatureSpawnRuleData, count: int) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for poi: Dictionary in island_pois():
		if not rule.poi_ids.has(poi.get("id", &"")):
			continue
		var anchor: Vector2i = poi.get("anchor", Vector2i.ZERO)
		var cells: Array[Vector2i] = []
		for dy: int in range(-POI_REACH_TILES, POI_REACH_TILES + 1):
			for dx: int in range(-POI_REACH_TILES, POI_REACH_TILES + 1):
				var cell := anchor + Vector2i(dx, dy)
				if rule.terrain.is_empty() and cell == anchor or rule.terrain.has(built.terrain.terrain_at(cell)):
					cells.append(cell)
		cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			var da: int = (a - anchor).length_squared()
			var db: int = (b - anchor).length_squared()
			return da < db or da == db and (a.y < b.y or a.y == b.y and a.x < b.x))
		for i: int in mini(count, cells.size()):
			spots.append(CreatureNav.center_of(cells[i]))
	return spots


func _spawn_rules(phase: Variant) -> void:
	for id: StringName in _ids():
		var data := _data(id)
		# ladrones-de-pesca: a creature another one on this island replaced does not spawn.
		if _replaced.has(id):
			continue
		for index: int in data.spawn_rules.size():
			var rule := data.spawn_rules[index]
			var key := "%s:%d" % [id, index]
			if not _matches(rule, phase) or _has_live(key):
				continue
			# el-acta: a patrol in port rolls nothing yet, so its stream is drawn in the same order later.
			if _in_port.has(key):
				continue
			# guardacostas-capture "Fade with distance": a patrol's chance is rolled from its own stream
			# (the run seed and the island), so a restarted island rolls the same.
			var dice: RandomNumberGenerator = _dice_for(data, rule)
			# ladrones-de-pesca: a rule with its own dice rolls its chance once per island; a miss holds
			# until the island is left, so a later phase does not roll it again.
			if rule.own_dice and _own_missed.has(key):
				continue
			if rule.chance < 1.0 and dice.randf() > rule.chance:
				if rule.own_dice:
					_own_missed[key] = true
				continue
			_live[key] = _spawn_rule(data, rule)
			if not (_live[key] as Array).is_empty():
				_replace(data)


# ladrones-de-pesca: `data` spawned here, so the creatures it replaces (the frigatebird the pelican)
# leave this island and do not spawn on it again.
func _replace(data: CreatureData) -> void:
	for replaced_id: StringName in data.replaces_creature_ids:
		_replaced[replaced_id] = true
		for key: String in _live.keys():
			if not key.begins_with(String(replaced_id) + ":"):
				continue
			for node: Variant in _live[key]:
				if is_instance_valid(node) and not (node as Node).is_queued_for_deletion():
					_remove(node as Creature)
			_live[key] = []


# The dice a rule rolls from: a patrol's stream, a rule's own stream, the hour's for a rule that names a phase, or
# the island's shared one. The same for a rule's chance, its count and its places.
func _dice_for(data: CreatureData, rule: CreatureSpawnRuleData) -> RandomNumberGenerator:
	if data.creature_tags.has(DataEnums.CreatureTag.PATROL):
		return _patrol_dice(data)
	if rule.own_dice:
		if not _own_streams.has(data.id):
			var run_seed: Variant = session.world_state.get("run_seed", 0)
			_own_streams[data.id] = own_stream(run_seed if run_seed is int else 0, layout.id, data.id)
		return _own_streams[data.id]
	if not rule.phases.is_empty():
		return _hour_dice(data, rule)
	return world.rng


# la-misma-suerte: the dice of what `rule` brings at this hour: one for its day and its phase, never the one the
# island's creatures walk by, so an evening is the same for everybody with the run's number.
func _hour_dice(data: CreatureData, rule: CreatureSpawnRuleData) -> RandomNumberGenerator:
	var day: int = session.sky.clock.day if session.sky != null else WeatherManager.sky.clock.day
	var hour: Array = [data.id, data.spawn_rules.find(rule), day, world.phase]
	if not _hour_streams.has(hour):
		_hour_streams[hour] = hour_stream(RunDice.number_of(session), layout.id, data.id, hour[1], day, world.phase)
	return _hour_streams[hour]


## la-misma-suerte: the dice of rule `index` of the creature `creature_id` on `day` at `phase`, on the island
## `layout_id` of the run `run_seed`: seeded with the first 15 hex digits of
## sha256("<run seed>|<layout id>|<creature id>|<index>|<day>|<phase>").
static func hour_stream(run_seed: int, layout_id: StringName, creature_id: StringName, index: int, day: int, phase: DataEnums.DayPhase) -> RandomNumberGenerator:
	var stream := RandomNumberGenerator.new()
	stream.seed = ("%d|%s|%s|%d|%d|%d" % [run_seed, layout_id, creature_id, index, day, phase]).sha256_text().substr(0, 15).hex_to_int()
	return stream


## ladrones-de-pesca: a rule's own dice for `run_seed` on the island `layout_id` for the creature
## `creature_id`: seeded with the first 15 hex digits of sha256("<run seed>|<layout id>|<creature id>").
static func own_stream(run_seed: int, layout_id: StringName, creature_id: StringName) -> RandomNumberGenerator:
	var stream := RandomNumberGenerator.new()
	stream.seed = ("%d|%s|%s" % [run_seed, layout_id, creature_id]).sha256_text().substr(0, 15).hex_to_int()
	return stream


func _spawn_rule(data: CreatureData, rule: CreatureSpawnRuleData, boats: int = -1, sweepers: int = -1) -> Array:
	var spawned: Array = []
	# A patrol's counts and spots come from its own stream (run seed and island), not the constant
	# one every other creature uses, so the coast cay's second boat varies by run.
	var dice: RandomNumberGenerator = _dice_for(data, rule)
	var rolled: int = 0
	var each: int = 0
	if boats >= 0:
		# el-acta: boats back from port come back as many as they left, unrolled, and the same
		# number of them sweep (los-cuatro).
		each = boats
		rolled = sweepers if sweepers >= 0 else boats
	else:
		rolled = _rolled_count(rule, dice)
		each = _count(data, rule, rolled)
	var spots: Array[Vector2] = []
	if not rule.poi_ids.is_empty():
		# el-viejo: beside the rule's POIs (the skiff the old crocodile nests on).
		spots.append_array(poi_spots(rule, each))
	elif rule.anchor == CreatureSpawnRuleData.Anchor.NEST_PALM:
		for palm: int in layout.nest_palms:
			for i: int in each:
				spots.append(IslandLayout.cell_center(built.palms[palm]))
	elif rule.per_beach:
		for group: PackedVector2Array in nav.beach_groups():
			spots.append_array(_beach_spots(data, group, each, dice))
	else:
		spots.append_array(_offshore_spots(data, rule, each, dice))
	for index: int in spots.size():
		var spot: Vector2 = spots[index]
		var creature := session.spawn_creature(data, spot)
		if creature == null:
			continue
		creature.world = world
		creature.nest = spot
		spawned.append(creature)
		var route := creature.brain as PatrolRoute
		if route != null:
			# Evenly spread loops: boat `index` of the rule's boats; placed on the loop at once.
			route.set_member(creature, index, spots.size())
			# los-cuatro: the boats the island's own roll gave sweep at the vigilance's sweep level;
			# the extra boats a bigger party brings patrol and alert but never sweep, so a party of
			# four meets the sweeps one player meets on the same island.
			route.sweeps = index < rolled
			watch.boats.append(creature)
			# guardacostas-capture: the session's capture keeper hears of every capture and every squad
			# that rows out with captives.
			var keeper := CaptureScene.of(session)
			if keeper != null:
				route.captured.connect(keeper.on_captured.bind(creature))
				route.rowed_out.connect(keeper.on_rowed_out)
			creature.advance(0.0)
	return spawned


# Per anchor, beach or island: the count the rule rolls on this island, before the party's share.
func _rolled_count(rule: CreatureSpawnRuleData, dice: RandomNumberGenerator) -> int:
	var count: int = dice.randi_range(rule.count.x, rule.count.y)
	if rule.extra_from_stage >= 0 and stage >= rule.extra_from_stage:
		count += 1
	return count


# The `rolled` count scaled by the party (not for anchored members), halved while a fire burns for
# creatures that flee fire.
func _count(data: CreatureData, rule: CreatureSpawnRuleData, rolled: int) -> int:
	var count: int = rolled
	if data.party_extra_count_every_n_players > 0:
		count += floori(float(maxi(party_size, 1)) / data.party_extra_count_every_n_players)
	if rule.anchor == CreatureSpawnRuleData.Anchor.NONE:
		count = floori(count * pow(data.party_rate_mult_per_extra_player, maxi(party_size, 1) - 1))
	if _is_fire_shy(data) and not world.lit_fires().is_empty():
		count /= 2
	return count


# The beach is the island's as it was built. la-balsa-es-refugio: nothing comes out where it would not set foot as
# things are now: on sand under the king tide, or under a beached raft.
func _beach_spots(data: CreatureData, group: PackedVector2Array, count: int, dice: RandomNumberGenerator) -> Array[Vector2]:
	var cells: Array[Vector2] = []
	for point: Vector2 in group:
		var center := CreatureNav.center_of(Vector2i(point))
		if data.shunned_terrain.has(nav.kind_at(Vector2i(point))) or (data.keeps_off_rafts and world.on_raft(center)):
			continue
		if world.fire_covering(center) == null:
			cells.append(center)
	var picked: Array[Vector2] = []
	for i: int in mini(count, cells.size()):
		picked.append(cells.pop_at(dice.randi_range(0, cells.size() - 1)))
	return picked


func _offshore_spots(data: CreatureData, rule: CreatureSpawnRuleData, count: int, dice: RandomNumberGenerator) -> Array[Vector2]:
	var cells: Array[Vector2i] = _cells_for(rule.terrain, maxi(rule.min_shore_distance_tiles, data.keep_off_shore_tiles))
	cells = _narrowed(cells, rule)
	var picked: Array[Vector2] = []
	if rule.group_radius_tiles > 0.0 and not cells.is_empty() and count > 0:
		return _school_spots(cells, count, rule.group_radius_tiles, dice)
	for i: int in mini(count, cells.size()):
		picked.append(CreatureNav.center_of(cells.pop_at(dice.randi_range(0, cells.size() - 1))))
	return picked


# el-cocodrilo: `cells` without those the rule's own place filters refuse: too far from land, not in a
# channel, or too near a POI it keeps clear of. A rule with none of them gets its list back.
func _narrowed(cells: Array[Vector2i], rule: CreatureSpawnRuleData) -> Array[Vector2i]:
	var channels: bool = rule.zone_feature == DataEnums.TerrainFeature.CHANNELS
	if rule.max_shore_distance_tiles <= 0 and not channels and rule.clear_poi_ids.is_empty():
		return cells
	var kept: Array[Vector2i] = []
	for cell: Vector2i in cells:
		if rule.max_shore_distance_tiles > 0 and nav.land_distance(cell) > rule.max_shore_distance_tiles:
			continue
		if channels and _near_deep(cell):
			continue
		if _near_poi(cell, rule.clear_poi_ids, rule.clear_poi_tiles):
			continue
		kept.append(cell)
	return kept


func _near_deep(cell: Vector2i) -> bool:
	for dy: int in range(-CHANNEL_FROM_SEA_TILES, CHANNEL_FROM_SEA_TILES + 1):
		for dx: int in range(-CHANNEL_FROM_SEA_TILES, CHANNEL_FROM_SEA_TILES + 1):
			if built.terrain.terrain_at(cell + Vector2i(dx, dy)) == DataEnums.Terrain.DEEP:
				return true
	return false


func _near_poi(cell: Vector2i, poi_ids: Array[StringName], tiles: int) -> bool:
	if poi_ids.is_empty() or tiles <= 0:
		return false
	for poi: Dictionary in island_pois():
		var anchor: Vector2i = poi.get("anchor", Vector2i.ZERO)
		if poi_ids.has(poi.get("id", &"")) and maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) < tiles:
			return true
	return false


# The cells of `kinds` at least `margin` tiles from land and within OFFSHORE_MAX_TILES of it, in the
# grid's order: the caller's own list, to draw from.
func _cells_for(kinds: Array[DataEnums.Terrain], margin: int) -> Array[Vector2i]:
	if _spot_cells.is_empty():
		_read_spots()
	var wanted: int = 0
	for kind: DataEnums.Terrain in kinds:
		wanted |= 1 << kind
	var found: Array[Vector2i] = []
	for i: int in _spot_cells.size():
		if wanted & _spot_kinds[i] != 0 and _spot_near[i] >= margin:
			found.append(_spot_cells[i])
	return found


# Every cell a rule could spawn on: within OFFSHORE_MAX_TILES of land, and el-hoyo-azul: no water shut
# in by land (the blue hole), which is no one's sea.
func _read_spots() -> void:
	_spot_kinds.clear()
	_spot_near.clear()
	for cell: Vector2i in built.terrain.cells:
		var near: int = nav.land_distance(cell)
		if near > OFFSHORE_MAX_TILES:
			continue
		var kind: DataEnums.Terrain = built.terrain.cells[cell]
		if TerrainQuery.is_water(kind) and not nav.open_sea(cell):
			continue
		_spot_cells.append(cell)
		_spot_kinds.append(1 << kind)
		_spot_near.append(near)


# las-picuas: a school: one cell drawn from `cells`, then the rest drawn from the cells within
# `radius_tiles` of it (fewer when fewer cells are that close).
func _school_spots(cells: Array[Vector2i], count: int, radius_tiles: float, dice: RandomNumberGenerator) -> Array[Vector2]:
	var leader: Vector2i = cells.pop_at(dice.randi_range(0, cells.size() - 1))
	var picked: Array[Vector2] = [CreatureNav.center_of(leader)]
	var near: Array[Vector2i] = []
	for cell: Vector2i in cells:
		if Vector2(cell - leader).length() <= radius_tiles:
			near.append(cell)
	for i: int in mini(count - 1, near.size()):
		picked.append(CreatureNav.center_of(near.pop_at(dice.randi_range(0, near.size() - 1))))
	return picked


# The patrol boats' dice: seeded from the run seed and the island id, so one run always gets the same
# boats on an island and different runs differ. Host only, so no peer needs to agree. la-moto: a
# patrol that names its own `dice_stream` draws from that stream instead (run seed, island and name),
# so it never shifts the shared stream's draws.
func _patrol_dice(data: CreatureData = null) -> RandomNumberGenerator:
	var run_seed: Variant = session.world_state.get("run_seed", 0)
	var own: StringName = data.patrol.dice_stream if data != null and data.patrol != null else &""
	if not own.is_empty():
		if not _patrol_streams.has(own):
			_patrol_streams[own] = own_patrol_stream(run_seed if run_seed is int else 0, layout.id, own)
		return _patrol_streams[own]
	if _patrol_stream == null:
		_patrol_stream = patrol_stream(run_seed if run_seed is int else 0, layout.id)
	return _patrol_stream


## la-moto: the dice of a patrol with its own `dice_stream` named `stream`, for `run_seed` on the island
## `layout_id`: seeded with the first 15 hex digits of sha256("<run seed>|<layout id>|<stream>").
static func own_patrol_stream(run_seed: int, layout_id: StringName, stream: StringName) -> RandomNumberGenerator:
	return patrol_stream(run_seed, StringName("%s|%s" % [layout_id, stream]))


## The patrol boats' dice for `run_seed` on the island `layout_id`: seeded with the first 15 hex digits
## of sha256("<run seed>|<layout id>").
static func patrol_stream(run_seed: int, layout_id: StringName) -> RandomNumberGenerator:
	var stream := RandomNumberGenerator.new()
	stream.seed = ("%d|%s" % [run_seed, layout_id]).sha256_text().substr(0, 15).hex_to_int()
	return stream


## How many boats of `data` one island-wide `rule` (no phases, no anchor) puts on an island for
## `players`, drawn from `dice` as the spawner draws: the chance first (0 when it fails), then the
## count, scaled for the party. The fade-with-distance test rolls islands with it.
static func roll_patrol(data: CreatureData, rule: CreatureSpawnRuleData, dice: RandomNumberGenerator, players: int) -> int:
	if rule.chance < 1.0 and dice.randf() > rule.chance:
		return 0
	var count: int = dice.randi_range(rule.count.x, rule.count.y)
	if data.party_extra_count_every_n_players > 0:
		count += floori(float(maxi(players, 1)) / data.party_extra_count_every_n_players)
	if rule.anchor == CreatureSpawnRuleData.Anchor.NONE:
		count = floori(count * pow(data.party_rate_mult_per_extra_player, maxi(players, 1) - 1))
	return count


## el-chivato (guardacostas-stealth "An informer calls the patrol"): host: an island whose patrol
## rule rolled no boat gets the boats of that rule now, as the rule itself counts and places them
## (the chance is not rolled again: somebody called them). An island that has its boats gets none, and
## neither does one whose patrol is standing off in port (el-acta).
## Returns the boats that came.
func call_patrol() -> Array[Creature]:
	var came: Array[Creature] = []
	if session == null or not session.multiplayer.is_server() or built == null:
		return came
	for id: StringName in _ids():
		var data := _data(id)
		if data == null or not data.creature_tags.has(DataEnums.CreatureTag.PATROL):
			continue
		for index: int in data.spawn_rules.size():
			var key := "%s:%d" % [id, index]
			if not _matches(data.spawn_rules[index], null) or _has_live(key) or _in_port.has(key):
				continue
			_live[key] = _spawn_rule(data, data.spawn_rules[index])
			for boat: Variant in _live[key]:
				if is_instance_valid(boat) and boat is Creature:
					came.append(boat)
	return came


# The rule fits this island (its layout's chain family) and, for a phased rule, the phase.
func _matches(rule: CreatureSpawnRuleData, phase: Variant) -> bool:
	if rule.context == DataEnums.SceneContext.CROSSING or rule.tide != DataEnums.Tide.ANY:
		return false
	if not rule.chain_families.is_empty() and not rule.chain_families.has(layout.chain_family):
		return false
	if not rule.island_indices.is_empty() and not rule.island_indices.has(_island_index()):
		return false
	# el-viejo: a rule may name the chains it belongs to by id.
	if not rule.chain_ids.is_empty() and not rule.chain_ids.has(chain_id()):
		return false
	if rule.phases.is_empty():
		return phase == null
	return phase != null and rule.phases.has(phase)


func _has_live(key: String) -> bool:
	var alive: Array = []
	for node: Variant in _live.get(key, []):
		if is_instance_valid(node) and not (node as Node).is_queued_for_deletion():
			alive.append(node)
	_live[key] = alive
	return not alive.is_empty()


func _is_fire_shy(data: CreatureData) -> bool:
	var counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.FIRE_LIGHT)
	for each: CreatureCounterData in data.counters:
		if each.trigger == CreatureCounterData.Trigger.FIRE_LIGHT and each.response == CreatureCounterData.Response.DISPERSE:
			return true
	return counter != null and counter.response == CreatureCounterData.Response.DISPERSE


# Host: a squad member steps ashore through the session's spawner, so every client sees it.
# --- el-acta: the patrol in port -------------------------------------------------------------------

## Host (el-acta "The patrol stands off after a capture"): the party landed here from a whole-party
## capture. Called before the island's creatures start, so every PATROL rule of the island waits in
## port for its patrol's capture_standoff_s, from the island's start, before it rolls and spawns as on
## any island. A patrol with no stand-off is not held.
func hold_patrol() -> void:
	for id: StringName in _ids():
		var data := _data(id)
		if not _is_patrol(data) or data.patrol.capture_standoff_s <= 0.0:
			continue
		for index: int in data.spawn_rules.size():
			if _matches(data.spawn_rules[index], null):
				_in_port["%s:%d" % [id, index]] = data.patrol.capture_standoff_s


## Host (el-acta "A second capture on one visit"): the island's patrol boats leave for port now, each
## with its squad, and come back as many as they were after their patrol's capture_standoff_s. A patrol
## with no stand-off stays.
func send_patrol_to_port() -> void:
	for key: String in _live.keys():
		if not _has_live(key):
			continue
		var boats: Array = _live[key]
		var data: CreatureData = (boats[0] as Creature).data
		if not _is_patrol(data) or data.patrol.capture_standoff_s <= 0.0:
			continue
		var sweepers: int = 0
		for node: Variant in boats:
			var boat := node as Creature
			var route := boat.brain as PatrolRoute
			if route != null:
				if route.sweeps:
					sweepers += 1
				route.to_port()
			watch.boats.erase(boat)
			_remove(boat)
		_live[key] = []
		_in_port[key] = data.patrol.capture_standoff_s
		_in_port_boats[key] = boats.size()
		_in_port_sweepers[key] = sweepers


## el-acta: seconds until the island's first patrol boat comes back from port, 0 when none is in port.
func patrol_in_port_s() -> float:
	var soonest: float = 0.0
	for left: float in _in_port.values():
		if soonest <= 0.0 or left < soonest:
			soonest = left
	return maxf(soonest, 0.0)


# el-acta: the clocks of the patrols in port; one that runs out spawns its rule now (after the
# island's own creatures, so nothing else's dice move).
func _tick_port(delta: float) -> void:
	if _in_port.is_empty():
		return
	for key: String in _in_port.keys():
		_in_port[key] -= maxf(delta, 0.0)
		if _in_port[key] > 0.0:
			continue
		_in_port.erase(key)
		var boats: int = _in_port_boats.get(key, -1)
		var sweepers: int = _in_port_sweepers.get(key, -1)
		_in_port_boats.erase(key)
		_in_port_sweepers.erase(key)
		_back_from_port(key, boats, sweepers)


# el-acta: the rule `key` is back from port: as many boats as left (`boats`, `sweepers` of them
# sweeping), or, held from the island's start (-1), rolled as on any island.
func _back_from_port(key: String, boats: int, sweepers: int = -1) -> void:
	var parts: PackedStringArray = key.rsplit(":", true, 1)
	if parts.size() != 2:
		return
	var data := _data(StringName(parts[0]))
	var index: int = parts[1].to_int()
	if data == null or index < 0 or index >= data.spawn_rules.size():
		return
	var rule: CreatureSpawnRuleData = data.spawn_rules[index]
	if _has_live(key):
		return
	if boats >= 0:
		_live[key] = _spawn_rule(data, rule, boats, sweepers)
		return
	if not _matches(rule, null):
		return
	if rule.chance < 1.0 and _patrol_dice(data).randf() > rule.chance:
		return
	_live[key] = _spawn_rule(data, rule)


func _is_patrol(data: CreatureData) -> bool:
	return data != null and data.creature_tags.has(DataEnums.CreatureTag.PATROL) and data.patrol != null


## Host (las-nasas): puts one creature of `data` at `at` (session coordinates) as the island's own
## (its world is this island's, so its kill counts and phases are; its nest is where it is laid), for
## what a favour lays (FavourLays). Null on a client or for no data.
func spawn_at(data: CreatureData, at: Vector2) -> Creature:
	if data == null or session == null or not session.multiplayer.is_server():
		return null
	var made := session.spawn_creature(data, at)
	if made == null:
		return null
	made.world = world
	made.nest = at
	return made


func _spawn_squad_member(data: CreatureData, at: Vector2) -> Creature:
	var made := session.spawn_creature(data, at)
	if made != null:
		made.world = world
	return made


func _remove(creature: Creature) -> void:
	creature.get_parent().remove_child(creature)
	creature.queue_free()


# Creature ids sorted as text (Array[StringName].sort() does not sort by text).
func _ids() -> Array[StringName]:
	return _catalog.list_ids(&"creatures")


func _data(id: StringName) -> CreatureData:
	return _catalog.get_entry(&"creatures", id) as CreatureData
