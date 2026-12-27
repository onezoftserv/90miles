class_name WildlifeView
extends Node2D
## creature-tells "La desbandada": the ambient wildlife of an island or a crossing, the `Wildlife`
## child of sandbar_island.tscn and crossing.tscn, in `art_view`, on every peer. It lays the kinds
## of WildlifeTuning out (on an island: on free cells of each kind's terrains, the same on every
## peer since the dice are the layout's id; on a crossing: flyers beside the vessel) and steps them
## against the threats this peer can see in the host-synced state: every creature whose data has a
## `scare_radius_tiles`, a patrol boat's dinghy while its squad is out, and a crossing's warned
## shark fins. An animal bolts when a threat comes within that radius of it, away from the threat,
## so the animals between a threat and a player go off before the threat gets there. la-mar-se-lo-lleva:
## the sea over an animal's own spot (the king tide, a storm's surge) is one more threat to it, and it
## comes back once the spot has been dry for its while. It reads the
## session and writes nothing: no animal is on the simulation, blocks a step or is ever synced.
## Like DecorView it reads its parent and the session by their fields, never by their classes: the
## island and crossing scenes hold this script, so naming those classes here would load in a ring.

## el-animo-se-oye: one of its animals bolted from `at` (global pixels). WorldSounds, which finds the
## views by GROUP, plays `sound_id` for a player near enough.
signal scattered(at: Vector2, sound_id: StringName)
## a-su-tiempo: one came down on its spot or began to dig itself into the sand at `at`; `sound_id` is its kind's.
signal settled(at: Vector2, sound_id: StringName)

const TILE: float = 16.0
const GROUP: StringName = &"wildlife"
## On a crossing it draws over the sea and its hazards, under the deck's riders.
const SEA_Z: int = -18
## PlayerBody.GROUP (see the note on classes above).
const PLAYER_GROUP: StringName = &"players"
## la-balsa-se-mece: every so often a gull goes over the vessel to its other side, in so many seconds; a
## waterspout scares gulls from this far, and so does a squall's blow, from windward.
const OVER_EVERY_S: Vector2 = Vector2(12.0, 20.0)
const OVER_S: float = 1.5
const STORM_TILES: float = 4.0
const BLOW_TILES: float = 14.0

var tuning: WildlifeTuning = WildlifeTuning.standard()
## The animals, typed with the base class (a typed array of its own class leaks at exit).
var critters: Array[Node2D] = []
## Tests may hand the threats in ((x, y, radius px) in this node's coordinates) instead of the session's.
var threat_override: Variant = null

var _laid_for: Object = null
# la-balsa-se-mece: which side of the vessel each flyer keeps (1 its own, -1 the other), and the one going over:
# its index (-1 none), for how long, and the seconds to the next.
var _sides: Dictionary[int, float] = {}
var _over: int = -1
var _over_s: float = 0.0
var _next_over_s: float = OVER_EVERY_S.x
var _overs: int = 0


func _init() -> void:
	add_to_group(&"art_view")
	add_to_group(GROUP)
	y_sort_enabled = true


func _process(delta: float) -> void:
	step(delta)


## Lays the animals out if the island (or crossing) changed, then steps each against the threats.
func step(delta: float) -> void:
	var source: Node = get_parent()
	var crossing: Node = source if source != null and source.has_method(&"deck_rect") else null
	var built := source.get(&"built") as IslandLayout if source != null and crossing == null else null
	var key: Object = crossing if crossing != null else built
	var fresh: bool = key != _laid_for
	if fresh:
		_laid_for = key
		_clear()
		if crossing != null:
			z_index = SEA_Z
			_lay_at_sea()
		elif built != null:
			_lay_on(built, source.get(&"layout") as IslandLayoutData)
	if crossing != null:
		_step_over(delta)
		_follow_vessel(crossing)
	var seen: PackedVector3Array = threats()
	var players: PackedVector2Array = _players()
	var phase: DataEnums.DayPhase = WeatherManager.phase()
	var ground := source.get(&"terrain") as GridTerrain if source != null and crossing == null else null
	for node: Node2D in critters:
		var critter := node as WildlifeCritter
		var out: bool = critter.kind.phases.is_empty() or critter.kind.phases.has(phase)
		# la-mar-se-lo-lleva, la-tierra-viva: nor does one stay where the sea has come over its spot: it leaves as at
		# the end of its hours, sooner, and comes back to dry sand.
		critter.wet = ground != null and not _stands(ground, critter)
		out = out and not critter.wet
		if fresh and not out:
			critter.rest_now()
		critter.step(delta, seen, players, out)


## The threats this peer sees now, as (x, y, scare radius px) in this node's coordinates.
func threats() -> PackedVector3Array:
	if threat_override is PackedVector3Array:
		return threat_override
	var found := PackedVector3Array()
	var entities: Node = _entities()
	if entities != null:
		for node: Node in entities.get_children():
			var creature := node as Node2D
			var data := creature.get(&"data") as CreatureData if creature != null else null
			if data == null or creature.is_queued_for_deletion() or data.scare_radius_tiles <= 0.0:
				continue
			var radius: float = data.scare_radius_tiles * TILE
			found.append(_threat(creature.global_position, radius))
			# A patrol boat's dinghy while its squad is out, where the boat's SquadLook draws it.
			var squad: Node = creature.get_node_or_null(^"SquadLook")
			if squad != null and squad.get(&"dinghy_visible") == true:
				found.append(_threat(squad.get(&"dinghy_px") as Vector2, radius))
	var source: Node = get_parent()
	var fins: Variant = source.get(&"fins") if source != null else null
	if fins is Dictionary:
		var shark := GameState.content.get_entry(&"creatures", tuning.fin_creature_id) as CreatureData
		var radius: float = shark.scare_radius_tiles * TILE if shark != null else 0.0
		var shooed: Variant = source.get(&"shooed")
		for index: Variant in fins:
			if radius > 0.0 and fins[index] is Vector2 and not (shooed is Dictionary and (shooed as Dictionary).has(index)):
				found.append(_threat(fins[index] as Vector2, radius))
	found.append_array(_storms(source))
	return found


# la-balsa-se-mece: a waterspout on the sea, and a squall's blow, which sweeps all of them off to leeward.
func _storms(source: Node) -> PackedVector3Array:
	var found := PackedVector3Array()
	var plan: Variant = source.get(&"plan") if source != null and source.has_method(&"beat_center") else null
	if not plan is Object:
		return found
	for beat: Variant in (plan as Object).get(&"events"):
		if beat is Object and (beat as Object).call(&"is_waterspout") == true and source.call(&"beat_on_sea", beat) == true:
			found.append(_threat(source.call(&"beat_center", beat) as Vector2, STORM_TILES * TILE))
	if source.call(&"in_blow") == true:
		found.append(_threat((source.call(&"deck_rect") as Rect2).get_center() + Vector2.LEFT * 8.0 * TILE, BLOW_TILES * TILE))
	return found


## The cells of `built` something stands on (the rule RaidDirector digs its nest by).
static func taken_cells(built: IslandLayout) -> Dictionary[Vector2i, bool]:
	var taken: Dictionary[Vector2i, bool] = {built.solo_spawn: true, built.workbench: true, built.raft_site: true, built.chest: true}
	var lists: Array[Array] = [built.coop_spawns, built.palms, built.tide_pools, built.drink_spots, built.hut_cells]
	for list: Array in lists:
		for cell: Vector2i in list:
			taken[cell] = true
	for entries: Array in [built.pickups, built.signs, built.decor]:
		for entry: Dictionary in entries:
			taken[entry["cell"]] = true
	return taken


## Where `kind`'s animals stand on `built`: up to `per_island` free cells of its terrains, at least
## the tuning's gap from each of `used` (and from each other) and its clear distance from the
## landing spawn. The picks are appended to `used`. Pure: `dice` decides.
static func island_spots(built: IslandLayout, kind: WildlifeKind, rules: WildlifeTuning, dice: RandomNumberGenerator, used: PackedVector2Array) -> PackedVector2Array:
	var taken: Dictionary[Vector2i, bool] = taken_cells(built)
	var cells: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if kind.terrains.has(built.terrain.terrain_at(cell)) and not taken.has(cell):
				cells.append(cell)
	var spots := PackedVector2Array()
	var spawn: Vector2 = IslandLayout.cell_center(built.solo_spawn)
	while spots.size() < kind.per_island and not cells.is_empty():
		var at: Vector2 = IslandLayout.cell_center(cells.pop_at(dice.randi_range(0, cells.size() - 1)))
		var free: bool = built.solo_spawn.x < 0 or at.distance_to(spawn) >= rules.clear_tiles * TILE
		for other: Vector2 in used:
			free = free and at.distance_to(other) >= rules.min_gap_tiles * TILE
		if free:
			spots.append(at)
			used.append(at)
	return spots


func _lay_on(built: IslandLayout, layout: IslandLayoutData) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(["wildlife", String(layout.id) if layout != null else ""])
	var used := PackedVector2Array()
	for kind: WildlifeKind in tuning.kinds:
		for at: Vector2 in island_spots(built, kind, tuning, dice, used):
			var facing: Vector2 = Vector2.LEFT if dice.randf() < 0.5 else Vector2.RIGHT
			_add(WildlifeCritter.make(kind, at, dice.randf() * tuning.react_spread_s, facing))


func _lay_at_sea() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash("wildlife at sea")
	for kind: WildlifeKind in tuning.kinds:
		if kind.escape != WildlifeKind.Escape.FLY:
			continue
		for index: int in kind.at_sea:
			var critter := WildlifeCritter.make(kind, Vector2.ZERO, dice.randf() * tuning.react_spread_s, Vector2.UP)
			critter.at_sea = true
			critter.glide = GullGlide.make(index)
			_add(critter)


# The flyers keep their places round the vessel: spread on a ring its size plus the kind's gap. The
# crossing's deck and fins are in the session's coordinates, as its creatures' positions are.
func _follow_vessel(crossing: Node) -> void:
	var deck: Rect2 = crossing.call(&"deck_rect")
	var count: int = critters.size()
	for index: int in count:
		var critter := critters[index] as WildlifeCritter
		var angle: float = TAU * (float(index) + 0.5) / float(count) - PI / 2.0
		var reach: Vector2 = deck.size / 2.0 + Vector2.ONE * critter.kind.sea_gap_tiles * TILE
		var first: bool = critter.home == Vector2.ZERO
		var place: Vector2 = Vector2(cos(angle), sin(angle)) * reach
		if index == _over:
			# Over the vessel to the place across it, and there it stays.
			var share: float = smoothstep(0.0, 1.0, clampf(_over_s / OVER_S, 0.0, 1.0))
			critter.home = to_local(deck.get_center() + place * _side(index) * (1.0 - 2.0 * share))
			critter.position = critter.home.round()
			continue
		critter.home = to_local(deck.get_center() + place * _side(index))
		if first:
			critter.position = critter.home


func _side(index: int) -> float:
	return _sides.get(index, 1.0)


# Now and then a gull goes over the vessel to its other side, one after another.
func _step_over(delta: float) -> void:
	if _over >= 0:
		_over_s += delta
		var critter := critters[_over] as WildlifeCritter if _over < critters.size() else null
		if critter != null and critter.state == WildlifeCritter.State.IDLE and _over_s < OVER_S:
			return
		if critter != null:
			critter.go_over(Vector2.ZERO)
			_sides[_over] = -_side(_over)
		_over = -1
		_next_over_s = lerpf(OVER_EVERY_S.x, OVER_EVERY_S.y, posmod(hash(_overs), 100) / 99.0)
		return
	_next_over_s -= delta
	if _next_over_s > 0.0 or critters.is_empty():
		return
	_overs += 1
	var next := critters[_overs % critters.size()] as WildlifeCritter
	_next_over_s = 1.0
	if next.glide == null or next.state != WildlifeCritter.State.IDLE:
		return
	_over = _overs % critters.size()
	_over_s = 0.0
	next.go_over(Vector2.LEFT if next.position.x > to_local((get_parent().call(&"deck_rect") as Rect2).get_center()).x else Vector2.RIGHT)


static func _stands(ground: GridTerrain, critter: WildlifeCritter) -> bool:
	var kind: DataEnums.Terrain = ground.terrain_at(Vector2i((critter.home / TILE).floor()))
	return critter.kind.terrains.has(kind) or not TerrainQuery.is_water(kind)


func _add(critter: WildlifeCritter) -> void:
	critter.add_to_group(&"art_view")
	# la-tierra-viva: at nightfall and at dawn each goes and comes in its own time, not all in one frame.
	critter.hours_wait_s = tuning.hours_spread_s * (0.1 + 0.9 * float(posmod(hash([critters.size(), critter.react_s]), 1000)) / 1000.0)
	add_child(critter)
	critter.scattered.connect(scattered.emit)
	for calm: Signal in [critter.landed, critter.digs]:
		calm.connect(func() -> void: settled.emit(critter.global_position, critter.kind.settle_sound_id))
	critters.append(critter)


func _clear() -> void:
	for node: Node2D in critters:
		if is_instance_valid(node):
			node.queue_free()
	critters.clear()
	_sides.clear()
	_over = -1


# The session's entities node (its creatures); null outside a session. An island is not under its
# session but keeps it (the `_session` it was furnished with); a crossing is the session's child.
func _entities() -> Node:
	var at: Node = get_parent()
	var kept: Variant = at.get(&"_session") if at != null else null
	if is_instance_valid(kept) and kept is Node:
		at = kept as Node
	while is_instance_valid(at):
		var entities: Variant = at.get(&"entities")
		if is_instance_valid(entities) and entities is Node:
			return entities as Node
		at = at.get_parent()
	return null


func _threat(at_global: Vector2, radius_px: float) -> Vector3:
	var at: Vector2 = to_local(at_global)
	return Vector3(at.x, at.y, radius_px)


# Every player body this peer has, in this node's coordinates (the animals sidestep them).
func _players() -> PackedVector2Array:
	var found := PackedVector2Array()
	if not is_inside_tree():
		return found
	for node: Node in get_tree().get_nodes_in_group(PLAYER_GROUP):
		if node is Node2D:
			found.append(to_local((node as Node2D).global_position))
	return found
