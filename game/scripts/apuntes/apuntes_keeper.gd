class_name ApuntesKeeper
extends Node2D
## apuntes: keeps this peer's notes through a run. A child of the run's IslandTravel beside the
## libreta keeper, and local like it: nothing here is sent and nothing changes the simulation.
## Each drawn frame it looks at the creatures this peer's game already holds: a creature within
## sight of this peer's player, who stands still or goes crouched and whom it is not on to (its
## synced state is none of its row's `aware_states`; a stirring kind is calm; for the patrol, the
## player's own open eye is shut), is being watched. After the table's seconds of that, unbroken,
## its kind's entry is written in the libreta (and shown, as any line) and the note goes in use
## while there is room. el-ciclon: the hurricane, which has no body, is watched from shelter (a roof
## or a dry pit) while it blows. With exactly one player offline it is the same: it reads one player.
## It also draws, in the world, on this screen only: over a creature being watched, a scrap of the
## libreta with the line a pencil is writing on it (lo-chiquito: a plain bar read as the creature's
## health), and the marks of the notes in use (Apunte.Perk).
## Tests call `step` and read `watching`, `aware_marks` and `landing_marks`.

## A kind was written down (its libreta entry, or an empty Dictionary when the libreta wrote none).
signal noted(creature_id: StringName, entry: Dictionary)

const NODE_NAME: StringName = &"Apuntes"
const TILE_PX: float = 16.0
## Over the weather, under the names and the speech bubbles (20 and 21).
const DRAW_Z: int = 19

var libreta_keeper: LibretaKeeper = null
var session: CoopSession = null
var table: ApuntesTable = null
var apuntes: Apuntes = null
## What the last step found: the creatures being watched, and where the marks of the notes in use go.
var watching: Array[Creature] = []
var aware_marks: Array[Vector2] = []
var landing_marks: Array[Vector2] = []
# telefono-humilde: whether the last picture had anything of this: nothing after nothing is not drawn again.
var _drew: bool = false


## Makes the notes keeper of `keeper`'s run, beside it.
static func attach(keeper: LibretaKeeper) -> ApuntesKeeper:
	var made := ApuntesKeeper.new()
	made.name = NODE_NAME
	made.libreta_keeper = keeper
	made.session = keeper.session
	made.table = ApuntesTable.standard()
	made.apuntes = Apuntes.new(made.table)
	made.z_index = DRAW_Z
	keeper.travel.add_child(made)
	return made


## The notes keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> ApuntesKeeper:
	var keeper := LibretaKeeper.of(of_session)
	if keeper == null or keeper.travel == null:
		return null
	return keeper.travel.get_node_or_null(NodePath(NODE_NAME)) as ApuntesKeeper


func _process(delta: float) -> void:
	step(delta)


## One drawn frame of `delta` seconds.
func step(delta: float) -> void:
	watching.clear()
	aware_marks.clear()
	landing_marks.clear()
	if table == null or apuntes == null or not is_instance_valid(session) or not session.is_inside_tree():
		return
	var watcher: PlayerBody = _local_body()
	var can_watch: bool = watcher != null and is_quiet(watcher, table)
	var kinds: Array[StringName] = []
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.data == null:
			continue
		var row: Apunte = table.row_for(creature.data.id)
		if row == null:
			continue
		_mark(creature, row)
		if can_watch and not apuntes.has(row.creature_id) and is_watched(creature, row, watcher):
			watching.append(creature)
			if not kinds.has(row.creature_id):
				kinds.append(row.creature_id)
	# el-ciclon: the hurricane has no body to watch: it is watched from shelter (a roof or a dry pit)
	# while it blows, by a player standing still or crouched, for the table's seconds like any kind.
	var storm := HurricaneKeeper.of(session)
	if can_watch and storm != null and storm.is_blowing() and session.terrain != null and session.terrain.is_sheltered(watcher.cell()):
		var row: Apunte = table.row_for(storm.boss_id)
		if row != null and not apuntes.has(row.creature_id) and not kinds.has(row.creature_id):
			kinds.append(row.creature_id)
	for id: StringName in apuntes.observe(kinds, delta):
		_write(id)
	var draws: bool = not (watching.is_empty() and aware_marks.is_empty() and landing_marks.is_empty())
	if draws or _drew:
		queue_redraw()
	_drew = draws


## Whether `watcher` can watch at all now: in play, on their feet, and still or crouched.
static func is_quiet(watcher: PlayerBody, with: ApuntesTable) -> bool:
	if watcher == null or not is_instance_valid(watcher) or watcher.meters.dead or watcher.downed or watcher.captive or watcher.left_island:
		return false
	var low: bool = watcher.movement_state == MovementStep.Move.CROUCH or watcher.movement_state == MovementStep.Move.CRAWL
	return low or watcher.velocity.length() <= with.still_px_per_s


## Whether `creature` (of `row`'s kind) is within `watcher`'s sight and not on to anyone.
func is_watched(creature: Creature, row: Apunte, watcher: PlayerBody) -> bool:
	if not creature.is_visible_in_tree():
		return false
	if creature.global_position.distance_to(watcher.global_position) > table.sight_of(row) * TILE_PX:
		return false
	var state: StringName = state_of(creature)
	if row.aware_states.has(state) or row.away_states.has(state):
		return false
	if row.calm_only and creature.stir_level > 0:
		return false
	if row.needs_unspotted and watcher.spot_shown > 0.0:
		return false
	return true


## The creature's synced state as its brain names it (upper case), or empty.
static func state_of(creature: Creature) -> StringName:
	if creature.brain == null:
		return &""
	var names: Array[StringName] = creature.brain.names()
	return names[creature.state_id] if creature.state_id >= 0 and creature.state_id < names.size() else &""


# Where the notes in use mark `creature`, if they do.
func _mark(creature: Creature, row: Apunte) -> void:
	if not apuntes.is_in_use(row.creature_id) or not creature.is_visible_in_tree():
		return
	match row.perk:
		Apunte.Perk.AWARE_MARK:
			if row.mark_states.has(state_of(creature)):
				aware_marks.append(creature.global_position)
		Apunte.Perk.LANDING_MARK:
			if creature.is_patrol() and LandingWarning.rowing_in(creature):
				landing_marks.append(LandingWarning.landing_px(creature.landing))


func _write(creature_id: StringName) -> void:
	var row: Apunte = table.row_for(creature_id)
	var line := DialogueLineData.new()
	line.id = Apuntes.note_key(creature_id)
	line.text_es = row.text_es
	line.text_en = row.text_en
	var entry: Dictionary = {}
	if libreta_keeper != null and is_instance_valid(libreta_keeper):
		entry = libreta_keeper.note(line.id, line)
	noted.emit(creature_id, entry)


func _local_body() -> PlayerBody:
	var peer: MultiplayerPeer = session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return null
	return session.body(session.multiplayer.get_unique_id())


func _draw() -> void:
	if table == null or apuntes == null:
		return
	for creature: Variant in watching:
		if not is_instance_valid(creature):
			continue
		var watched := creature as Creature
		_draw_note((to_local(watched.global_position) + CreatureLook.offset_of(watched)).round(), apuntes.progress(watched.data.id))
	for spot: Vector2 in aware_marks:
		_draw_mark(to_local(spot) + Vector2(0.0, -table.mark_lift_px))
	for spot: Vector2 in landing_marks:
		_draw_mark(to_local(spot))


# The scrap over the feet at `feet`, its line written as far as `share` of it, and the pencil at its end.
func _draw_note(feet: Vector2, share: float) -> void:
	var corner: Vector2 = feet - Vector2(roundf(table.scrap.get_width() * 0.5), table.scrap_lift_px)
	draw_texture(table.scrap, corner)
	var written: int = written_px(share)
	for i: int in written:
		draw_rect(Rect2(corner + table.line_at + Vector2(i, table.line_hand[i % table.line_hand.size()]), Vector2.ONE), table.line_color)
	draw_texture(table.pencil, corner + table.line_at + Vector2(written, 1.0 - table.pencil.get_height()))


## How many pixels of the line are written at `share` of the watch.
func written_px(share: float) -> int:
	return clampi(roundi(float(table.line_px) * share), 0, table.line_px)


# A small diamond with an outline: the pencil's mark.
func _draw_mark(at: Vector2) -> void:
	var reach: float = table.mark_px
	for pass_index: int in 2:
		var size: float = reach + 1.0 if pass_index == 0 else reach
		var points := PackedVector2Array([at + Vector2(0.0, -size), at + Vector2(size, 0.0), at + Vector2(0.0, size), at + Vector2(-size, 0.0)])
		draw_colored_polygon(points, table.mark_outline if pass_index == 0 else table.mark_color)
