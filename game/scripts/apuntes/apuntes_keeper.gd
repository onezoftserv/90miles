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
## bicho-que-se-ve-venir: notes are for an animal in peace: none is taken of one that warns, bites, holds or flees,
## nor for a while after this player was hurt or swung; and what is drawn here leaves the players' figures clear.
## Tests call `step` and read `watching`, `aware_marks` and `landing_marks`.

## A kind was written down (its libreta entry, or an empty Dictionary when the libreta wrote none).
signal noted(creature_id: StringName, entry: Dictionary)

const NODE_NAME: StringName = &"Apuntes"
const TILE_PX: float = 16.0
## Over the weather, under the names and the speech bubbles (20 and 21).
const DRAW_Z: int = 19
## bicho-que-se-ve-venir: a mark that would lie on a player's figure is drawn on the ground instead, under them
## (SandPrints' layer). Any other stays over the palms, or nobody would see it behind one.
const UNDER_Z: int = -1
## A drawn figure, by half its width and from the top of its head to its feet; and how far down its head goes.
const FIGURE_HALF_PX: float = 9.0
const HEAD_TALL_PX: float = 17.0
## How far the pencil stands out of the scrap: past its far end, and over it.
const PENCIL_OUT_PX: Vector2 = Vector2(6.0, 3.0)
## se-ve-al-preso: the air between the top of a creature and what is drawn over it.
const OVER_HEAD_PX: float = 2.0

var libreta_keeper: LibretaKeeper = null
var session: CoopSession = null
var table: ApuntesTable = null
var apuntes: Apuntes = null
## What the last step found: the creatures being watched, and where the marks of the notes in use go.
var watching: Array[Creature] = []
var aware_marks: Array[Vector2] = []
var landing_marks: Array[Vector2] = []
## bicho-que-se-ve-venir: seconds left, by the player's clock, in which this player takes no notes: they were hurt
## or swung just now.
var calm_left_s: float = 0.0
var _health: MeterWatch = MeterWatch.new(HurtCues.tuning().change_margin, HurtCues.tuning().steady_forget_s)
var _under: Node2D = null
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
	made._under = Node2D.new()
	made._under.z_as_relative = false
	made._under.z_index = UNDER_Z
	made._under.draw.connect(made._draw_under)
	made.add_child(made._under)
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
	_follow_fight(watcher, delta)
	var can_watch: bool = watcher != null and calm_left_s <= 0.0 and is_quiet(watcher, table)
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
		if _under != null:
			_under.queue_redraw()
	_drew = draws


# A hurt or a swing of this peer's own player: it is no moment for the libreta, nor right after it.
func _follow_fight(watcher: PlayerBody, delta: float) -> void:
	calm_left_s = maxf(calm_left_s - EarClock.s(delta), 0.0)
	if watcher == null:
		_health.reset()
		return
	if _health.observe(watcher.meters.health, watcher.meters.dead, delta) == MeterWatch.Change.HIT or watcher.gripped or _swings(watcher):
		calm_left_s = table.calm_after_s


static func _swings(watcher: PlayerBody) -> bool:
	for node: Node in watcher.get_tree().get_nodes_in_group(SwingArc.GROUP):
		if node.get_parent() == watcher:
			return true
	return false


## Whether `watcher` can watch at all now: in play, on their feet, and still or crouched. quien-cae-suelta: still is
## taking no step: who stands in the hurricane's wind watches from there.
static func is_quiet(watcher: PlayerBody, with: ApuntesTable) -> bool:
	if watcher == null or not is_instance_valid(watcher) or watcher.meters.dead or watcher.downed or watcher.captive or watcher.left_island:
		return false
	var low: bool = watcher.movement_state == MovementStep.Move.CROUCH or watcher.movement_state == MovementStep.Move.CRAWL
	return low or watcher.own_step.length() <= with.still_px_per_s


## Whether `creature` (of `row`'s kind) is within `watcher`'s sight and not on to anyone, nor warning of a bite.
func is_watched(creature: Creature, row: Apunte, watcher: PlayerBody) -> bool:
	if not creature.is_visible_in_tree() or creature.windup > 0.0:
		return false
	# la-ultima-mirada: out at sea a shark is there for the vessel or whoever swims, whatever its state says: the crossing
	# only puts it on its place.
	if creature.data.id == CreatureThreats.SHARK_ID and session.has_left(session.peer_of(watcher)):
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
				# se-ve-al-preso: over the figure as it is drawn, and higher over one whose head is higher than the mark.
				var higher: float = maxf(CreatureLook.top_of(creature) + OVER_HEAD_PX + table.mark_px + 1.0 - table.mark_lift_px, 0.0)
				aware_marks.append(creature.global_position + CreatureLook.offset_of(creature) - Vector2(0.0, higher))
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
		_draw_note(to_local(scrap_at(watched)), apuntes.progress(watched.data.id))
	_draw_marks(self, false)


func _draw_under() -> void:
	_draw_marks(_under, true)


# The marks on `on`: those that would lie on a player's figure (`under`), or the others.
func _draw_marks(on: Node2D, under: bool) -> void:
	for at: Vector2 in marks():
		if on_a_figure(at) == under:
			_draw_mark(on, on.to_local(at))


## Where the marks of the notes in use are drawn now (global pixels).
func marks() -> Array[Vector2]:
	var found: Array[Vector2] = []
	for spot: Vector2 in aware_marks:
		found.append(spot + Vector2(0.0, -table.mark_lift_px))
	found.append_array(landing_marks)
	return found


## Whether a mark at `at` would lie on the drawn figure of a player.
func on_a_figure(at: Vector2) -> bool:
	if not is_instance_valid(session) or not session.is_inside_tree():
		return false
	var reach := Vector2.ONE * (table.mark_px + 1.0)
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body != null and body.multiplayer == session.multiplayer and figure_of(body).intersects(Rect2(at - reach, reach * 2.0)):
			return true
	return false


## The drawn figure of `body`, head to feet (global pixels).
static func figure_of(body: PlayerBody) -> Rect2:
	var look := body.get_node_or_null(^"BodyLook") as BodyLook
	var top: float = look.head_y() if look != null else 0.0
	return Rect2(body.global_position + PlayerLook.off_of(body) + Vector2(-FIGURE_HALF_PX, top), Vector2(FIGURE_HALF_PX * 2.0, PlayerLook.FEET_PX - top))


## The top left corner of the scrap over `watched` (global pixels): over its feet (se-ve-al-preso: over its head, however
## tall it is), and beside the head of the one who writes when it would lie on it, on the side the creature is on.
func scrap_at(watched: Creature) -> Vector2:
	var feet: Vector2 = (watched.global_position + CreatureLook.offset_of(watched)).round()
	var lift: float = maxf(table.scrap_lift_px, CreatureLook.top_of(watched) + OVER_HEAD_PX + table.scrap.get_height())
	var corner: Vector2 = feet - Vector2(roundf(table.scrap.get_width() * 0.5), lift)
	var writer: PlayerBody = _local_body()
	if writer == null:
		return corner
	var head: Rect2 = figure_of(writer)
	head.size.y = HEAD_TALL_PX
	var paper := Rect2(corner - Vector2(0.0, PENCIL_OUT_PX.y), table.scrap.get_size() + PENCIL_OUT_PX)
	if paper.intersects(head):
		corner.x = ceilf(head.end.x) if watched.global_position.x >= writer.global_position.x else floorf(head.position.x) - paper.size.x
	return corner


# The scrap at `corner`, its line written as far as `share` of it, and the pencil at its end.
func _draw_note(corner: Vector2, share: float) -> void:
	draw_texture(table.scrap, corner)
	var written: int = written_px(share)
	for i: int in written:
		draw_rect(Rect2(corner + table.line_at + Vector2(i, table.line_hand[i % table.line_hand.size()]), Vector2.ONE), table.line_color)
	draw_texture(table.pencil, corner + table.line_at + Vector2(written, 1.0 - table.pencil.get_height()))


## How many pixels of the line are written at `share` of the watch.
func written_px(share: float) -> int:
	return clampi(roundi(float(table.line_px) * share), 0, table.line_px)


# A small diamond with an outline: the pencil's mark.
func _draw_mark(on: Node2D, at: Vector2) -> void:
	var reach: float = table.mark_px
	for pass_index: int in 2:
		var size: float = reach + 1.0 if pass_index == 0 else reach
		var points := PackedVector2Array([at + Vector2(0.0, -size), at + Vector2(size, 0.0), at + Vector2(0.0, size), at + Vector2(-size, 0.0)])
		on.draw_colored_polygon(points, table.mark_outline if pass_index == 0 else table.mark_color)
