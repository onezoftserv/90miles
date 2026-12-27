class_name CreatureWorld
extends RefCounted
## What a creature's brain may read or ask of the island (creatures-ai): the grids, the players,
## lit fires and food on the ground, and the few things it may do to them. Host only: a creature
## without a world does nothing. Tests build one without a session. A crossing's creatures get a
## world on its sea (`for_crossing`): its players are the living riders, and the crossing answers
## where the deck is and who stands where (creature-perch-ride).

const FOOD_TAG: DataEnums.ItemTag = DataEnums.ItemTag.FOOD
## los-recuerdos-hablan: `negator_of` for a counter that asks for a tag and no item of its own.
const NEGATED_BY_TAG: StringName = &"by_tag"
## la-balsa-es-refugio: how far behind a beached raft's cells (`RaftBed`) somebody still has her under their feet: 11 px
## of her picture, and the 4 px from a body's position to its soles.
const DECK_BACK_PX: float = 15.0

var terrain: GridTerrain = GridTerrain.new()
var nav: CreatureNav = null
## The node whose children are the ground items (the session's Pickups).
var pickups: Node = null
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY
## A lit fire keeps land creatures this far (tiles) away: the company radius (crafting-inventory "Fire").
var light_radius_tiles: float = (preload("res://resources/survival_tuning.tres") as SurvivalTuning).company_radius_tiles
## The crossing these creatures ride along with, or null on an island.
var crossing: Crossing = null
## The run's flags, creature counts and effect limits: the session's (a fresh one in a bare rig).
var record: RunRecord = RunRecord.new()
## The session's world event bus (noise and smoke), or null in a bare rig. Group 7's patrol brain
## listens to it; a noise made through it is scaled by `noise_multiplier_at`.
var events: WorldEvents = null
## A test's weather: when set, `weather()` answers it instead of the sky's.
var weather_override: WeatherData = null
## guardacostas-capture: how a docked boat puts its squad ashore, `func(data: CreatureData, at: Vector2)
## -> Creature` (the session's spawn_creature on an island; a test's own). Without one no squad lands.
var spawner: Callable = Callable()
## The island's spot-meter watch (the spawner's), so a landed soldier becomes a sight source.
var watch: PatrolWatch = null
## The island's layout id and the run's seed, which seed a squad's random walk.
var island_id: StringName = &""
var island_run_seed: int = 0
## Host: seconds since this island's creatures started (islas-grandes: the patrol's landing grace).
## INF in a world no spawner runs, so a hand-built world has no grace.
var island_age_s: float = INF
## Host: seconds the party has stayed on this island with a raft on its beach (la-vigilancia: the
## coast guard tightens the longer they stay ready to leave), on every island, the first included. The
## time spent building the island's first raft does not count. 0 in a world no spawner runs.
var stay_s: float = 0.0
## Where creature ids are read from (the session's catalog; the game's content by default).
var catalog: ContentCatalog = null

## island-threats: the night raid's numbers (the raider's bites, the raft's safe radius, the kick).
var threat: ThreatTuning = preload("res://resources/threat_tuning.tres")

## Host (los-cangrejos-hacen-cola): how often the thieves of each kind have pinched each player (kind id -> body
## instance id -> times), whatever became of them. CreatureSpawner drops a kind's when the kind leaves (dawn).
var thief_pinches: Dictionary[StringName, Dictionary] = {}

# The island's patrol loop and the rules' read-only sea distances, built once for every boat.
var _patrol_loops: Dictionary[String, PatrolLoop] = {}
var _patrol_rules: PatrolTriggers = null
# la-balsa-es-refugio: the beached rafts, with the tick they were read in and how many structures stood then
# (`_read_rafts`), and the ground each covers, by instance id (`deck_of`).
var _rafts: Array[Node2D] = []
var _rafts_frame: int = -1
var _rafts_count: int = -1
var _decks: Dictionary[int, Rect2] = {}
# cangrejos-ligeros: the food among `pickups` and what it was read from (_food_nodes).
var _food: Array[WorldItem] = []
var _food_read: Array[int] = []
# la-balsa-es-refugio: of `_food`, what lies on no raft (`food_ashore`), and whether it was sorted since the food
# and the rafts were read.
var _ashore: Array[WorldItem] = []
var _ashore_read: bool = false


## A world on `on`'s sea for the creatures that ride along with it, writing its session's record.
## la-misma-mar: its dice are the crossing's own (Crossing.sea_seed).
static func for_crossing(on: Crossing) -> CreatureWorld:
	var made := CreatureWorld.new()
	made.crossing = on
	made.terrain = on.sea
	var session := on.session()
	if session != null:
		made.record = session.run_record
		made.pickups = session.pickups
		made.events = session.events if is_instance_valid(session.events) else null
	made.rng.seed = hash([made.run_seed(), on.sea_seed, "creatures"])
	return made


## The weather now (the sky's current weather; a test may override it). The patrol boat reads
## `patrols_in_port` and `disabled_senses` from it.
func weather() -> WeatherData:
	if weather_override != null:
		return weather_override
	return WeatherManager.sky.weather.current


## The loop `patrol`'s boats run on this world's terrain, built once and shared (pure data).
func patrol_loop(patrol: PatrolData) -> PatrolLoop:
	var key: String = "%f|%f" % [patrol.route_lap_s, patrol.route_offshore_tiles]
	if not _patrol_loops.has(key):
		_patrol_loops[key] = PatrolLoop.build(terrain, nav.size, patrol.route_lap_s, patrol.route_offshore_tiles)
	return _patrol_loops[key]


## One boat's trigger rules: the island's sea distances (measured once, shared by every kind) with
## `patrol`'s own radii and a memory of its own.
func patrol_triggers(patrol: PatrolData) -> PatrolTriggers:
	if _patrol_rules == null:
		_patrol_rules = PatrolTriggers.build(terrain, nav.size, patrol)
	var rules: PatrolTriggers = _patrol_rules.fresh()
	rules.use_numbers_of(patrol)
	return rules


## How much a noise made in `cell` is amplified: a place's PoiData.noise_multiplier (a cave echoes
## x2). 1 today: no handmade island has POIs yet, so this is the seam they fill.
func noise_multiplier_at(_cell: Vector2i) -> float:
	return 1.0


## Whether a squad can be put ashore here.
func can_spawn() -> bool:
	return spawner.is_valid()


## lo-esquivaste (creatures-ai "A dodge counts on every line"): how long a strike at `body` waits at full
## tell, for the time a friend's line takes to show it and to bring their answer. 0 for the host's own
## player, and so alone. `quarry` is a PlayerBody, null, or one that has been freed since it was chosen (a
## friend whose place was given up): untyped, for a freed one never reaches a typed argument.
func line_wait_s(quarry: Variant) -> float:
	if not is_instance_valid(quarry):
		return 0.0
	var body := quarry as PlayerBody
	return body.net.line.wait_s() if body != null and body.net != null else 0.0


## Puts a creature of `data` at `at` (pixels) through the spawner, or null.
func spawn_creature(data: CreatureData, at: Vector2) -> Creature:
	if not spawner.is_valid() or data == null:
		return null
	return spawner.call(data, at) as Creature


## The creature data for `id`, from the world's catalog.
func creature_data(id: StringName) -> CreatureData:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	return source.get_entry(&"creatures", id) as CreatureData


func light_radius_px() -> float:
	return light_radius_tiles * CreatureNav.TILE


## Living player bodies in play (a body held out of play, a rider waiting on the next shore, a taken
## captive or a player in the capture scene, is nobody's target: guardacostas-capture design.md §7); on
## a crossing, its riders that are not dead. el-cocodrilo-se-queda: an island does not count whoever
## rides a crossing, so its creatures let go of them as they leave.
func players() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if crossing != null:
		for peer: int in crossing.peers():
			var rider := crossing.body_of(peer)
			if rider != null and CoopSession.is_alive(rider) and crossing.rider_state(peer) != Crossing.Rider.DEAD:
				found.append(rider)
		return found
	# noche-con-cuatro: with no crossing anywhere, nobody rides one.
	var at_sea: bool = Crossing.is_any()
	for node: Node in _tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body != null and CoopSession.is_alive(body) and not body.left_island and (not at_sea or Crossing.ridden_by(CoopSession.of(body), peer_of(body)) == null):
			found.append(body)
	return found


## la-desembocadura (creatures-ai "Shark targeting"): how many others keep `body` company: the other
## living players in play and the party's living companion bodies (CompanionState.GROUP, `alive`) of
## `body`'s session within `radius_tiles` of it. Host only, as the brains that ask are.
func company_near(body: PlayerBody, radius_tiles: float) -> int:
	if body == null or not is_instance_valid(body):
		return 0
	var reach: float = radius_tiles * CreatureNav.TILE
	var count: int = 0
	for other: PlayerBody in players():
		if other != body and other.global_position.distance_to(body.global_position) <= reach:
			count += 1
	if not body.is_inside_tree():
		return count
	var session := CoopSession.of(body)
	for node: Node in body.get_tree().get_nodes_in_group(CompanionState.GROUP):
		var companion := node as Node2D
		if companion == null or companion.is_queued_for_deletion() or not companion.get(&"alive"):
			continue
		if session != null and not session.is_ancestor_of(companion):
			continue
		if companion.global_position.distance_to(body.global_position) <= reach:
			count += 1
	return count


## tuning-pass-1: the players a land or raid crab may go for, pinch or rob: `players()` without the
## ones a squad holds (a captive led to the dinghy or sitting in it, one aboard the boat) or took.
## They cannot walk away, so a crab leaves them alone.
func prey() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for body: PlayerBody in players():
		if not body.captive and not body.taken:
			found.append(body)
	return found


## Every player body on the island, dead ones too (PatrolWatch clears a dead player's meter).
func all_players() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for node: Node in _tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body != null:
			found.append(body)
	return found


## creature-tells: the other living creatures of `creature`'s kind within `radius_px` of it, on
## this world, nearest first.
func pack_of(creature: Creature, radius_px: float) -> Array[Creature]:
	var found: Array[Creature] = []
	for mate: Creature in kin_of(creature):
		if mate.position.distance_to(creature.position) <= radius_px:
			found.append(mate)
	found.sort_custom(func(a: Creature, b: Creature) -> bool:
		return a.position.distance_squared_to(creature.position) < b.position.distance_squared_to(creature.position))
	return found


## los-cangrejos-hacen-cola: the other living creatures of `creature`'s kind on this world, in no order.
func kin_of(creature: Creature) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in _tree().get_nodes_in_group(Creature.GROUP):
		var mate := node as Creature
		if mate == null or mate == creature or mate.world != self or mate.is_queued_for_deletion():
			continue
		if mate.data != null and mate.data.id == creature.data.id:
			found.append(mate)
	return found


## los-cangrejos-hacen-cola: a thief of kind `id` pinched `body` once more.
func count_pinch(id: StringName, body: PlayerBody) -> void:
	var of_kind: Dictionary = thief_pinches.get_or_add(id, {})
	of_kind[body.get_instance_id()] = int(of_kind.get(body.get_instance_id(), 0)) + 1


## How often the thieves of kind `id` have pinched `body`, whatever became of them since.
func pinches_of(id: StringName, body: PlayerBody) -> int:
	return int((thief_pinches.get(id, {}) as Dictionary).get(body.get_instance_id(), 0))


## perro-flaco: the creatures of this world that are a threat to hear coming: the awake ones with a
## `scare_radius_tiles` (the ones the wildlife scatters from), without `but`.
func threats(but: Creature = null) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in _tree().get_nodes_in_group(Creature.GROUP):
		var other := node as Creature
		if other == null or other == but or other.world != self or other.is_queued_for_deletion():
			continue
		if other.data != null and other.data.scare_radius_tiles > 0.0 and not other.asleep:
			found.append(other)
	return found


func lit_fires() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for node: Node in _tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		# los-gemelos: none of the island just left (WorldEvents.is_leaving).
		if node is Node2D and not WorldEvents.is_leaving(node):
			found.append(node as Node2D)
	return found


## A lit fire whose light reaches `position`, or null.
func fire_covering(position: Vector2) -> Node2D:
	for fire: Node2D in lit_fires():
		if fire.global_position.distance_to(position) < light_radius_px():
			return fire
	return null


## Beached rafts (island-threats "Raid counters"): built Raft structures, by position; none of the island just left.
func rafts() -> Array[Node2D]:
	_read_rafts()
	return _rafts.filter(func(raft: Variant) -> bool: return is_instance_valid(raft) and not WorldEvents.is_leaving(raft as Node2D))


# la-balsa-es-refugio: the rafts are read once a tick however many creatures ask, and again when a structure
# came or went.
func _read_rafts() -> void:
	var tree := _tree()
	var frame: int = Engine.get_physics_frames()
	var count: int = tree.get_node_count_in_group(PlayerBody.STRUCTURE_GROUP)
	if frame == _rafts_frame and count == _rafts_count:
		return
	_rafts_frame = frame
	_rafts_count = count
	_ashore_read = false
	_rafts.clear()
	for node: Node in tree.get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		if node is Raft:
			_rafts.append(node as Node2D)


## Whether `position` is on a beached raft: anywhere on her as she is drawn (la-balsa-es-refugio), or within the
## raft's safe radius of the cell she sails from. Every crab asks it at every step and of every piece of food, so
## where she lies comes first, and whether she is still there only when it is on her.
func on_raft(position: Vector2) -> bool:
	_read_rafts()
	var reach: float = threat.raft_safe_tiles * CreatureNav.TILE
	for entry: Variant in _rafts:
		if not is_instance_valid(entry):
			continue
		var raft := entry as Node2D
		if (raft.global_position.distance_to(position) <= reach or deck_of(raft).has_point(position)) and not WorldEvents.is_leaving(raft):
			return true
	return false


## la-balsa-es-refugio: the ground whoever is aboard the beached `raft` stands on: her cells, and DECK_BACK_PX
## more behind them. She lies where the island was built with room for her and never moves, so it is read once.
func deck_of(raft: Node2D) -> Rect2:
	var id: int = raft.get_instance_id()
	if not _decks.has(id):
		_decks[id] = RaftBed.deck(terrain, CreatureNav.cell_of(raft.global_position)).grow_side(SIDE_TOP, DECK_BACK_PX)
	return _decks[id]


## Whether `position` is in water (shallows included).
func in_water(position: Vector2) -> bool:
	return TerrainQuery.is_water(terrain.terrain_at(CreatureNav.cell_of(position)))


## la-lancha-de-las-seis: seconds since dawn on the sky's clock (a boat that passes by keeps it).
func time_of_day_s() -> float:
	return WeatherManager.sky.clock.time_of_day_s if WeatherManager.sky != null else 0.0


## la-iguana: whether it is noon now (10:00-16:00 on the sky's clock, the window sunburn reads).
func is_midday() -> bool:
	return WeatherManager.sky != null and WeatherManager.is_midday()


## island-threats "Raid counters": a player standing in water, on a beached raft or in a lit fire's
## light is out of a land raider's reach.
func is_sheltered(body: PlayerBody) -> bool:
	var at: Vector2 = body.global_position
	return in_water(at) or is_swimming(body) or on_raft(at) or fire_covering(at) != null or RaidLights.covering(self, at) != null


## la-jauria: a player whose Músico song is playing now and reaches `position` (the song's own
## radius), or null. A creature with a SONG counter reads it (game/scripts/sabor/sabor.gd).
func singer_near(position: Vector2) -> PlayerBody:
	for body: PlayerBody in players():
		var sabor := Sabor.of(body)
		var song: SaborSong = sabor.song() if sabor != null else null
		if song != null and body.global_position.distance_to(position) <= song.radius_tiles * CreatureNav.TILE:
			return body
	return null


## Food lying on the ground, in a stable order.
func food_pickups() -> Array[WorldItem]:
	return _not_eaten(_food_nodes()) if pickups != null else [] as Array[WorldItem]


## la-balsa-es-refugio: the same without what lies on a beached raft. Sorted once a tick: a party keeps a dozen
## things to eat on her, and every crab of the island would ask about each at every step.
func food_ashore() -> Array[WorldItem]:
	if pickups == null:
		return []
	_read_rafts()
	var food: Array[WorldItem] = _food_nodes()
	if not _ashore_read:
		_ashore_read = true
		_ashore = food.filter(func(item: WorldItem) -> bool: return not on_raft(item.position))
	return _not_eaten(_ashore)


static func _not_eaten(food: Array[WorldItem]) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for item: WorldItem in food:
		if item.count > 0 and not item.is_queued_for_deletion():
			found.append(item)
	return found


# cangrejos-ligeros: the food nodes of `pickups`, eaten up or not, read once a tick however many
# creatures ask, and again when a pick-up came or went since.
func _food_nodes() -> Array[WorldItem]:
	var count: int = pickups.get_child_count()
	var last: int = pickups.get_child(count - 1).get_instance_id() if count > 0 else 0
	var read: Array[int] = [Engine.get_physics_frames(), pickups.get_instance_id(), count, last]
	if read != _food_read:
		_food_read = read
		_ashore_read = false
		_food.clear()
		for node: Node in pickups.get_children():
			var item := node as WorldItem
			if item != null and is_food(item.item_id):
				_food.append(item)
	return _food


func is_food(item_id: StringName) -> bool:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	return item != null and item.tags.has(FOOD_TAG)


## True while the player's client is gone and the body waits for it (PlayerNet.net_dropped, set on
## the host by CoopSession): such a body is not a patrol's target.
static func is_dropped(body: PlayerBody) -> bool:
	return body.net != null and body.net.net_dropped


static func is_swimming(body: PlayerBody) -> bool:
	return body.movement_state == MovementStep.Move.SWIM or body.movement_state == MovementStep.Move.DIVE


## A shark's strike: health and bleeding. The creature's id is the cause of death if it kills.
func strike(body: PlayerBody, data: CreatureData) -> void:
	body.meters.harm(data.damage, data.id)
	Fechorias.tally(body, Fechorias.Deed.BITTEN)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)


## A bite from a hole (HiddenAmbush): a shark's strike, or (la-serpiente) the data's damage and its
## `contact_effects` in place of the bleeding when it has any (the sea snake's venom).
func bite(body: PlayerBody, data: CreatureData) -> void:
	if data.contact_effects.is_empty():
		strike(body, data)
		return
	body.meters.harm(data.damage, data.id)
	Fechorias.tally(body, Fechorias.Deed.BITTEN)
	for effect: EffectData in data.contact_effects:
		if effect != null:
			EffectApplier.apply(effect, body, body)


## la-aguaviva: a man o' war's sting: health and the STUNG status (thirst drains faster a while).
func sting(body: PlayerBody, data: CreatureData) -> void:
	body.meters.harm(data.damage, data.id)
	Fechorias.tally(body, Fechorias.Deed.BITTEN)
	body.meters.set_status(DataEnums.Status.STUNG, true)


## A crab's pinch: health only.
func pinch(body: PlayerBody, data: CreatureData) -> void:
	body.meters.harm(data.damage, data.id)
	Fechorias.tally(body, Fechorias.Deed.BITTEN)


## Takes `count` (at most what lies there) from a ground item; returns how many.
func take_from_pickup(item: WorldItem, count: int) -> int:
	var taken: int = mini(count, item.count)
	item.count -= taken
	if item.count <= 0:
		item.interactable.enabled = false
		item.queue_free()
	return taken


## True when `body` carries an item that one of `data`'s ITEM_CARRIED → NEGATE counters names (the
## Pluma de galleguito): that creature takes nothing from them.
static func carries_negator(data: CreatureData, body: PlayerBody) -> bool:
	return not negator_of(data, body).is_empty()


## los-recuerdos-hablan: which item of `body`'s that is ("" for none; a counter that asks for a tag gives
## NEGATED_BY_TAG).
static func negator_of(data: CreatureData, body: PlayerBody) -> StringName:
	for counter: CreatureCounterData in data.counters:
		if counter.trigger != CreatureCounterData.Trigger.ITEM_CARRIED or counter.response != CreatureCounterData.Response.NEGATE:
			continue
		var needed: int = maxi(counter.count, 1)
		for id: StringName in counter.item_ids:
			if body.inventory.count_id(id) >= needed:
				return id
		for tag: DataEnums.ItemTag in counter.item_tags:
			if body.inventory.count_tag(tag) >= needed:
				return NEGATED_BY_TAG
	return &""


## los-erizos: true when `body` wears an item that one of `data`'s ITEM_WORN → NEGATE counters names
## (tire sandals on the urchins): worn, not carried, so sandals in the bag protect no feet.
static func wears_negator(data: CreatureData, body: PlayerBody) -> bool:
	for counter: CreatureCounterData in data.counters:
		if counter.trigger != CreatureCounterData.Trigger.ITEM_WORN or counter.response != CreatureCounterData.Response.NEGATE:
			continue
		for i: int in body.inventory.slots.size():
			var slot := body.inventory.slots[i]
			if slot.is_empty() or not slot.worn:
				continue
			if counter.item_ids.has(slot.item_id):
				return true
			for tag: DataEnums.ItemTag in counter.item_tags:
				var item := body.inventory.item_for(slot.item_id)
				if item != null and item.tags.has(tag):
					return true
	return false


## Takes one item of the player's held food (their inventory's first FOOD slot); &"" if none. The one
## robbed is told by whom (`thief`, a creature id), when it is given (dicho-a-tiempo).
func take_held(body: PlayerBody, thief: StringName = &"") -> StringName:
	var id: StringName = body.inventory.held_food()
	if id.is_empty() or not body.inventory.remove_id(id, 1):
		return &""
	if not thief.is_empty():
		body.robbed.emit(id, thief)
	return id


## The crossing's rider state of `body` (DEAD off the crossing or without one).
func rider_state(body: PlayerBody) -> Crossing.Rider:
	if crossing == null or body == null:
		return Crossing.Rider.DEAD
	return crossing.rider_state(crossing.peer_of(body))


## The peer `body` plays under now, or 0 (coop-reconnect: never the node name).
func peer_of(body: PlayerBody) -> int:
	var session := CoopSession.of(body)
	return session.peer_of(body) if session != null else 0


func deck_center() -> Vector2:
	return crossing.deck_center() if crossing != null else Vector2.ZERO


func deck_rect() -> Rect2:
	return crossing.deck_rect() if crossing != null else Rect2()


## The run's seed (the session's world state), or 0 when there is none.
func run_seed() -> int:
	if crossing == null:
		return island_run_seed
	var session: CoopSession = crossing.session()
	if session == null:
		return 0
	var value: Variant = session.world_state.get("run_seed", 0)
	return value if value is int else 0


## The run's day (1 on the first).
func day() -> int:
	return WeatherManager.sky.clock.day


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
