class_name SquadLook
extends Node2D
## guardacostas-capture design.md §14 (spec "Capture cues"): the shore squad's look, the `SquadLook`
## child of creature.tscn in `art_view`, used on every peer. It reads the creature's synced state and
## never writes it, so drawing never changes the simulation.
## - A shore soldier (SEARCH_CAPTURE) is a person of the people pack in an olive uniform and a patrol
##   cap (art-guardacostas D2): its look, one of GuardacostasArt's `soldier_looks` dealt by the number in
##   its node name, is composed like a player's (LookComposer) on `soldier_sprite`, its feet on the
##   creature's position over a drop shadow, walking or standing (PlayerPose) and facing its drawn motion
##   (Facing) as a player does. At night a flashlight's glint shows on the side it faces.
##   la-gente-tambien: what its body does (it runs, it bends to look, it saw you) is SoldierLife's.
## - A patrol boat whose squad is out draws its dinghy (art-guardacostas D3): a DinghyLook child of the
##   boat's creature node at `dinghy_px`, on the line from the boat to the landing, `dinghy_t` of the way
##   (synced at the creatures' 10 Hz), rowing on the way and beached on the landing with the squad ashore;
##   la-chalupa: not once players stole it (`Creature.dinghy_stolen`).
## - A patrol boat speaks its squad's calls: when its `squad_serial` changes, a call window
##   (art-guardacostas D6, the session's `show_call`) shows over one of its soldiers a line of
##   `squad_<call>_lines_<locale>` (formal Spanish in Spanish), the one this peer's player never read or
##   read longest ago (atencion-atencion, CoopSession.called). A landing or leaving call shows over the soldier nearest
##   the landing, a spot call over a soldier giving chase.
## CreatureRig processes no frames, so tests drive `step` themselves.
## - te-llevan-preso: every soldier's place at the boat is the landing itself, the middle of its hull, so near it the
##   figure is drawn at a place of its own at the hull's side, where the crew that takes the boat out goes on from. The
##   dinghy is let down at a side of the launch and is taken up there. Soldiers stand in the water they are in (Wading).
## - se-ve-al-preso: the dinghy goes round the launch to a beach on its far side, in and out the same way.

## la-gente-tambien, the sounds' moments: this soldier saw a player and runs; it caught one; its boat's keel
## touched the sand.
signal noticed
signal grabbed
signal beached

## la-gente-tambien: every squad's look, for whoever has to know where a dinghy lies.
const GROUP: StringName = &"squad_looks"
## How long a call waits for a soldier to show over (a client's soldiers can arrive after the call).
const PENDING_S: float = 2.0
const GLINT: Color = Color(0.98431373, 0.94901961, 0.21176471)
const SHADOW_SCENE: PackedScene = preload("res://scenes/art/shadow.tscn")
## The glint's height over the feet, and how far to the facing side.
const GLINT_Y: float = -12.0
const GLINT_SIDE_PX: float = 6.0
## la-gente-tambien: the mark over a soldier who saw a player: its colours, and how far over the cap.
const MARK: Color = Color(0.98431373, 0.94901961, 0.21176471)
const MARK_LINE: Color = Color(0.13333334, 0.1254902, 0.20392157)
const MARK_OVER_PX: float = 3.0
## A soldier first seen this soon after its boat came in walks from the boat's side to its own place.
const STEP_OUT_S: float = 0.6
const STEP_OUT_TILES: float = 4.0
const OUT_PX_S: float = 60.0
## How near a captive the one who leads them is, at most.
const LEASH_TILES: float = 3.0
## te-llevan-preso: how long the launch takes to let its dinghy down, from how high, and in how many steps; and the
## places beside its hull it goes to the water at, from the boat's own: past its near side and past its ends, for the
## hull seen from its side and from an end.
const LOWER_S: float = 0.5
const LOWER_PX: float = 14.0
const LOWER_STEPS: float = 5.0
const BESIDE: Vector2 = Vector2(86.0, 52.0)
const BESIDE_END: Vector2 = Vector2(62.0, 72.0)
const BESIDE_Y: float = 30.0
## se-ve-al-preso: the ends' other places, up by the far side; how far over the top of the hull's picture it goes past it;
## how much longer a place with no water under it makes a way, and how many times longer a step over land; and how far
## apart the way is looked over for that.
const BESIDE_FAR_Y: float = -6.0
const OVER_THE_TOP_PX: float = 8.0
const DRY_PX: float = 1000.0
const LAND_TIMES: float = 6.0
const LOOK_PX: float = 8.0
const HALF: Vector2 = Vector2(26.0, 0.0)

## True while the dinghy is drawn, and where (session pixels).
var dinghy_visible: bool = false
var dinghy_px: Vector2 = Vector2.ZERO
## The squad call shown last, and how many have been shown.
var last_call: String = ""
var calls_shown: int = 0
## The soldier the last call showed over.
var last_caller: Node2D = null

## A soldier's figure, its look and how it faces (null on a boat).
var soldier_sprite: AnimatedSprite2D = null
var soldier_look: PlayerLookData = null
var facing: Facing = Facing.new()
var pose: PlayerPose.Pose = PlayerPose.Pose.STANDING
## A boat's dinghy (null until its squad is first out).
var dinghy: DinghyLook = null

var _serial: int = -1
var _soldier: bool = false
var _pending_s: float = 0.0
var _art: GuardacostasArt = GuardacostasArt.standard()
var _glint_side: float = 0.0
var _top_y: float = PlayerPose.OFFSET.y
## los-bichos-vivos: on a client, where the dinghy is drawn between two synced places.
var _row: DrawnGlide = null
## la-gente-tambien: what the soldier's body does, the sand its run raises, how far it still is from its own
## place as it walks from the boat, the rope to its captive (Vector2.INF: none) and how long ago this boat was
## seen rowing in.
var life: SoldierLife = null
var run_dust: RunDust = null
var rope_to: Vector2 = Vector2.INF
var _leads: PlayerBody = null
var _out: Vector2 = Vector2.ZERO
var _rowed_in_s: float = INF
var _on_sand: bool = false
var _wading: Wading = null
var _shadow: DropShadow = null
# te-llevan-preso: the dinghy its boat's squad came in, once this soldier's figure stands with it, and its number.
var _with: DinghyLook = null
# Where it stood as it came to the boat, or out of it: it leaves the hull's side when it goes from there.
var _stood: Vector2 = Vector2.INF
# Where the figure is on its own way to its place at the hull (absolute px; INF: it is where its creature is).
var _walked: Vector2 = Vector2.INF
var _number: int = 0
# The boat was seen with its squad aboard (so what it does next is seen from the start), and where beside its hull the
# dinghy goes down (Vector2.INF: its squad is not out).
var _seen_whole: bool = false
var _beside: Vector2 = Vector2.INF
# hasta-la-lancha: this peer has drawn the boat before, and it first saw it with its squad on the way out, still on it.
var _seen_before: bool = false
var _came_late: bool = false
# se-ve-al-preso: the way from there to the landing (absolute px), and where the boat and the landing were for it.
var _way: PackedVector2Array = []
var _way_of: Rect2 = Rect2()


func _ready() -> void:
	process_priority = 1
	add_to_group(GROUP)


func _process(delta: float) -> void:
	step(delta)


# te-llevan-preso: a soldier who goes aboard is gone from one frame to the next, on a client before the word that the
# squad rows out has come: its dinghy's crew takes over at once.
func _exit_tree() -> void:
	if not is_instance_valid(_with):
		return
	var creature := get_parent() as Creature
	if creature != null and creature.state_id == SearchCapture.State.RETURN:
		_with.desert()
	else:
		_with.forget_soldier(_number)


## Draws the soldier or the dinghy as they are now, and speaks a new squad call.
func step(delta: float) -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
		return
	_soldier = creature.data.behavior == CreatureData.Behavior.SEARCH_CAPTURE
	if _soldier:
		_draw_soldier(creature, delta)
	if creature.is_patrol():
		# la-chalupa: a dinghy players stole is drawn nowhere.
		var out: bool = creature.squad_state != PatrolRoute.Squad.NONE and creature.landing.x >= 0 and not creature.dinghy_stolen
		# te-llevan-preso: nor before its launch has come where the host has it (PatrolLook).
		out = out and (dinghy_visible or creature.has_come())
		dinghy_visible = out
		_came_late = (_came_late or not _seen_before) and creature.squad_state == PatrolRoute.Squad.ROWING_OUT
		_seen_before = true
		if out:
			_seen_whole = false
			_find_way(creature)
			dinghy_px = _way_px(creature) - Vector2(0.0, _aloft_px(creature))
		_draw_dinghy(creature, out, delta)
		_speak(creature)
	# telefono-humilde: only a soldier has anything drawn here.
	if _soldier:
		queue_redraw()


## The top of a drawn soldier over its feet, where a call window's tail points (art-guardacostas D6): the
## walking head anchor of the first soldier look.
static func soldier_top_y() -> float:
	var art: GuardacostasArt = GuardacostasArt.standard()
	if art == null or art.soldier_looks.is_empty():
		return PlayerPose.OFFSET.y
	return float(LookComposer.compose(art.soldier_looks[0]).head_anchor(&"walk"))


func _draw() -> void:
	if _soldier and _glint_side != 0.0:
		draw_rect(Rect2(_glint_side * GLINT_SIDE_PX - (1.0 if _glint_side < 0.0 else 0.0), GLINT_Y, 1.0, 1.0), GLINT)
	if rope_to != Vector2.INF:
		RopeLine.draw(self, CaptiveLook.HAND, rope_to, CaptiveLook.SAG_PX)
	if life != null and life.mark_s > 0.0:
		CreatureTell.draw_exclamation(self, Vector2(0.0, roundf(_top_y - MARK_OVER_PX - life.life.bounce.hop_px()) + 1.0), MARK_LINE, MARK)


## se-ve-al-preso: whether this soldier leads `who`, as it was last drawn.
func leads(who: PlayerBody) -> bool:
	return is_instance_valid(_leads) and _leads == who


# The soldier's figure: its look on first use, then the pose and facing of its drawn motion now.
func _draw_soldier(creature: Creature, delta: float) -> void:
	if soldier_sprite == null:
		_make_soldier(creature)
	var apart: Vector2 = _at_the_boat(creature, delta)
	# Clear of the hull first, then along it.
	_out = Vector2(move_toward(_out.x, apart.x, OUT_PX_S * delta), move_toward(_out.y, apart.y, OUT_PX_S * delta))
	position = _out.round()
	visible = _with == null or _with.crew == null
	if life != null:
		var captive: PlayerBody = null
		if creature.state_id == SearchCapture.State.RETURN and is_instance_valid(_leads) and CaptiveLook.is_led(_leads) and CaptiveLook.still_leads(creature, _leads) and BoatRider.of(_leads) == null:
			# The squad leaves with the one it holds: the rope stays till they sit in the boat.
			captive = _leads
		else:
			captive = CaptiveLook.led_by(creature, LEASH_TILES)
		_leads = captive
		life.life.let_go = creature.let_go_px()
		_wading.sink_in(life.life, creature, creature.global_position + position)
		life.step(delta, creature, creature.global_position + position, captive.global_position - creature.global_position if captive != null else Vector2.ZERO)
		facing = life.life.facing
		pose = PlayerPose.Pose.STANDING if not facing.moving() else (PlayerPose.Pose.RUN if life.life.running() else PlayerPose.Pose.WALK)
		life.life.draw_on(soldier_sprite)
		_shadow.visible = true
		_wading.show_on(delta, soldier_sprite, _shadow, creature.global_position + position, facing.moving())
		run_dust.step(delta, pose == PlayerPose.Pose.RUN and _wading.sink == 0, PersonLife.way(facing.dir))
		rope_to = (CaptiveLook.hands_of(captive) - global_position).round() if captive != null else Vector2.INF
		if life.noticed:
			noticed.emit()
		if life.grabbed:
			grabbed.emit()
	_glint_side = 0.0
	if WeatherManager.phase() == DataEnums.DayPhase.NIGHT:
		match facing.dir:
			Facing.Dir.LEFT:
				_glint_side = -1.0
			Facing.Dir.RIGHT:
				_glint_side = 1.0
			_:
				_glint_side = -1.0 if facing.last_side == Facing.Dir.LEFT else 1.0


func _make_soldier(creature: Creature) -> void:
	var shadow := SHADOW_SCENE.instantiate() as DropShadow
	shadow.name = &"Shadow"
	shadow.position = PersonLife.SHADOW
	add_child(shadow)
	_shadow = shadow
	_wading = Wading.new(self)
	_number = GuardacostasArt.node_number(String(creature.name)) % DinghyCrew.SEATS.size()
	soldier_sprite = AnimatedSprite2D.new()
	soldier_sprite.name = &"Soldier"
	soldier_sprite.centered = false
	soldier_sprite.offset = PlayerPose.OFFSET
	# The glint (this node's own drawing) shows over the figure.
	soldier_sprite.show_behind_parent = true
	soldier_look = _art.soldier_look(String(creature.name)) if _art != null else null
	if soldier_look != null:
		var composed: ComposedLook = LookComposer.compose(soldier_look)
		soldier_sprite.sprite_frames = composed.frames
		_top_y = float(composed.head_anchor(&"walk"))
		life = SoldierLife.new(hash(creature.name), composed.frames)
		facing = life.life.facing
		PersonVoice.hear_calls(creature, life.life.speak)
	add_child(soldier_sprite)
	run_dust = RunDust.new()
	run_dust.name = &"RunDust"
	add_child(run_dust)
	_out = _from_the_boat(creature)


# la-gente-tambien: how far from its own place it still is, at the side of the boat it has just come in, or
# nothing for one that was already ashore when this peer first saw it.
func _from_the_boat(creature: Creature) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var look := node as SquadLook
		if look.dinghy == null or not look.dinghy_visible or look.multiplayer != multiplayer or look._rowed_in_s > STEP_OUT_S:
			continue
		if look.dinghy.global_position.distance_to(creature.global_position) > STEP_OUT_TILES * IslandLayout.TILE:
			continue
		look.dinghy.stands[_number] = _number
		_stood = creature.global_position
		return look.dinghy.place_of(_number, look._on_sand) - creature.global_position
	return Vector2.ZERO


# te-llevan-preso: how far from its own place the figure goes while it is with its boat: to its place at the hull's
# side when it goes back to it, and until it goes off on its search. One who runs after somebody runs where it runs.
func _at_the_boat(creature: Creature, delta: float) -> Vector2:
	var with: DinghyLook = null
	var hull: DinghyLook = null
	var goes_back: bool = creature.state_id == SearchCapture.State.RETURN or creature.state_id == SearchCapture.State.ESCORT
	if goes_back:
		_stood = creature.global_position
	elif _stood.is_finite() and (creature.state_id == SearchCapture.State.CHASE or creature.global_position.distance_to(_stood) > 1.0):
		_stood = Vector2.INF
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var look := node as SquadLook
		if look.dinghy == null or not look.dinghy_visible or look.multiplayer != multiplayer or not look.lies_ashore():
			continue
		var off: Vector2 = creature.global_position - look.dinghy.global_position
		if _stood.is_finite() and DinghyLook.ROUND.has_point(off):
			with = look.dinghy
		if DinghyLook.HULL.has_point(off):
			hull = look.dinghy
	if with != _with:
		if is_instance_valid(_with):
			_with.forget_soldier(_number)
		_with = with
	if with != null or hull != null:
		creature.add_to_group(BoatAfloat.RIDES)
	elif creature.is_in_group(BoatAfloat.RIDES):
		creature.remove_from_group(BoatAfloat.RIDES)
	if with == null:
		_walked = Vector2.INF
		return _round_the_hull(creature.global_position - hull.global_position) if hull != null else Vector2.ZERO
	# The creature goes into the hull; the figure goes on from where it was to its own place, and round the hull to it.
	var keel: Vector2 = with.global_position
	var here: Vector2 = _walked if _walked.is_finite() else creature.global_position + _out
	var next: Vector2 = keel + DinghyLook.way_round(here - keel, with.stand_for(_number, here) - keel)
	_walked = here.move_toward(next, OUT_PX_S * delta)
	with.note_soldier(_number, _walked)
	_out = _walked - creature.global_position
	return _out


# te-llevan-preso: one who goes off from the landing goes along the hull that lies there, on the side it is drawn on,
# not through it. `off` is its place from the keel's middle.
func _round_the_hull(off: Vector2) -> Vector2:
	var near_side: bool = off.y + _out.y >= DinghyLook.HULL.get_center().y
	return Vector2(0.0, (DinghyLook.HULL.end.y if near_side else DinghyLook.HULL.position.y) - off.y)


## te-llevan-preso: whether a squad's dinghy is drawn on the way or ashore where `who` is.
static func is_out(who: PlayerBody) -> bool:
	return who.is_inside_tree() and who.get_tree().get_nodes_in_group(GROUP).any(func(node: Node) -> bool:
		return (node as SquadLook).dinghy_visible and node.multiplayer == who.multiplayer)


## te-llevan-preso: whether its boat's dinghy lies on the landing, its squad ashore or on the point of leaving.
func lies_ashore() -> bool:
	var creature := get_parent() as Creature
	return creature != null and (creature.squad_state == PatrolRoute.Squad.ASHORE or creature.squad_state == PatrolRoute.Squad.ROWING_OUT)


# The dinghy as a child of the boat's creature node, so it sorts by its own place on the beach.
func _draw_dinghy(creature: Creature, out: bool, delta: float) -> void:
	if not out:
		_row = null
		_rowed_in_s = INF
		_beside = Vector2.INF
		_way_of = Rect2()
		_seen_whole = creature.squad_state == PatrolRoute.Squad.NONE or (_seen_whole and not creature.has_come())
		if dinghy != null and dinghy.visible:
			if _seen_whole and not creature.dinghy_stolen:
				_hand_over(creature)
			dinghy.hide_dinghy()
		return
	if dinghy == null:
		dinghy = DinghyLook.new()
		dinghy.name = DinghyLook.NODE_NAME
		dinghy.add_to_group(&"art_view")
		dinghy.visible = false
		creature.add_child(dinghy)
	if not dinghy.visible and not _way.is_empty():
		# se-ve-al-preso: its bow is to the side it is going to go, from the first.
		dinghy.mirrored = _way[_way.size() - 1].x < _way[0].x
	var ashore: bool = creature.dinghy_t >= 1.0 and creature.squad_state == PatrolRoute.Squad.ASHORE
	if _row == null and DrawnGlide.wanted(creature):
		_row = DrawnGlide.new()
	var at: Vector2 = dinghy_px + (_row.follow(dinghy_px, delta) if _row != null else Vector2.ZERO) + _comes_with(creature)
	# la-gente-tambien: over sand nobody rows: its crew hauls it, and it lies on its keel as it goes.
	var rowing: bool = creature.squad_state != PatrolRoute.Squad.ASHORE
	var on_sand: bool = not GroundLook.is_water(creature, at)
	if on_sand and not _on_sand and creature.squad_state == PatrolRoute.Squad.ROWING_IN and _rowed_in_s == 0.0:
		beached.emit()
	_on_sand = on_sand
	_rowed_in_s = 0.0 if creature.squad_state == PatrolRoute.Squad.ROWING_IN else _rowed_in_s + delta
	var leaves: bool = creature.squad_state == PatrolRoute.Squad.ROWING_OUT
	dinghy.show_at(at, ashore or on_sand, leaves, _aloft_px(creature) > 0.0)
	dinghy.modulate.a = minf(_hung_alpha(creature), _launch_alpha(creature))
	dinghy.step_riders(delta, creature, not rowing or (leaves and creature.dinghy_t > 0.9), _came_late)
	if leaves and _beside.is_finite() and creature.dinghy_t <= _lowering(creature):
		_hand_over(creature)
	dinghy.step_crew(delta, creature.data.patrol.squad_size if rowing or dinghy.is_deserted() else 0, on_sand)


# te-llevan-preso: whoever sat in the dinghy as it came alongside climbs over to the launch's deck, before it is taken up.
func _hand_over(creature: Creature) -> void:
	var deck := creature.get_node_or_null(^"PatrolLook") as PatrolLook
	if deck == null:
		return
	for rider: BoatRider in dinghy.give_riders():
		deck.take_aboard(rider)


# te-llevan-preso: where beside the launch its dinghy goes to the water, from the boat's place: before its near side or
# past one of its ends. se-ve-al-preso: with its way from there to the landing, that never crosses the hull but goes round
# an end of it, and is the way out too: the shortest of them, over water where there is any. It comes from what every peer
# has, so one who sees the boat only half way sees it on the same way.
func _find_way(creature: Creature) -> void:
	var here: Vector2 = creature.global_position
	var beach: Vector2 = IslandLayout.cell_center(creature.landing)
	if _way_of == Rect2(here, beach):
		return
	_way_of = Rect2(here, beach)
	var landing: Vector2 = beach - here
	var deck := creature.get_node_or_null(^"PatrolLook") as PatrolLook
	var hull: Rect2 = deck.lies_in(creature) if deck != null else Rect2()
	var by: Vector2 = BESIDE if hull.size.x >= hull.size.y else BESIDE_END
	var blocks: Rect2 = _room_round(hull, by, landing)
	var best_px: float = INF
	for spot: Vector2 in [Vector2(0.0, by.y), Vector2(by.x, BESIDE_Y), Vector2(-by.x, BESIDE_Y), Vector2(by.x, BESIDE_FAR_Y), Vector2(-by.x, BESIDE_FAR_Y)] as Array[Vector2]:
		var past: PackedVector2Array = DinghyLook.way_past(spot, landing, blocks, blocks.grow(-1.0))
		var px: float = 0.0 if _is_on_water(creature, here + spot) else DRY_PX
		var last: Vector2 = here + spot
		for at: Vector2 in past:
			px += _leg_px(creature, last, here + at)
			last = here + at
		if px < best_px:
			best_px = px
			_beside = spot
			_way = [here + spot]
			for at: Vector2 in past:
				_way.append(here + at if at != landing else beach)


# What the dinghy's keel keeps out of round a hull that covers `hull`: room for all of the dinghy past its ends, and over
# its top; and never the landing itself.
static func _room_round(hull: Rect2, by: Vector2, landing: Vector2) -> Rect2:
	if not hull.has_area():
		return Rect2()
	var room := Rect2(-by.x, hull.position.y - OVER_THE_TOP_PX, by.x * 2.0, by.y - hull.position.y + OVER_THE_TOP_PX)
	if not room.has_point(landing):
		return room
	# A launch as near as that: it goes as near as the landing is.
	var gaps: PackedFloat32Array = [landing.x - room.position.x, landing.y - room.position.y, room.end.x - landing.x, room.end.y - landing.y]
	var least: float = minf(minf(gaps[0], gaps[1]), minf(gaps[2], gaps[3]))
	if least == gaps[1]:
		return room.grow_side(SIDE_TOP, -least)
	if least == gaps[3]:
		return room.grow_side(SIDE_BOTTOM, -least)
	return room.grow_side(SIDE_LEFT if least == gaps[0] else SIDE_RIGHT, -least)


# How long the leg from `from` to `to` counts: whoever rows it has to haul the boat over every bit of land on it.
static func _leg_px(creature: Creature, from: Vector2, to: Vector2) -> float:
	var steps: int = ceili(from.distance_to(to) / LOOK_PX)
	var px: float = 0.0
	for index: int in steps:
		px += from.distance_to(to) / steps * (1.0 if GroundLook.is_water(creature, from.lerp(to, (index + 0.5) / steps)) else LAND_TIMES)
	return px


static func _is_on_water(creature: Creature, at: Vector2) -> bool:
	return GroundLook.is_water(creature, at) and GroundLook.is_water(creature, at + HALF) and GroundLook.is_water(creature, at - HALF)


# The seconds of the row the dinghy takes to go down, as a share of its way.
func _lowering(creature: Creature) -> float:
	var row_s: float = SquadPlan.row_time_s(creature.position / IslandLayout.TILE, creature.landing, creature.data.patrol.landing_speed_tiles_s)
	return clampf(LOWER_S / maxf(row_s, LOWER_S * 2.0), 0.0, 0.5)


# te-llevan-preso: the way the dinghy is drawn on: from beside the launch, once it is on the water, to its landing at the
# moment the boat's rule has it there.
func _way_px(creature: Creature) -> Vector2:
	var down: float = _lowering(creature)
	var share: float = clampf((clampf(creature.dinghy_t, 0.0, 1.0) - down) / (1.0 - down), 0.0, 1.0)
	var whole: float = 0.0
	for index: int in range(1, _way.size()):
		whole += _way[index - 1].distance_to(_way[index])
	var left: float = whole * (1.0 - share)
	# From the landing back.
	for index: int in range(_way.size() - 1, 0, -1):
		var leg: float = _way[index - 1].distance_to(_way[index])
		if left <= leg:
			return _way[index].move_toward(_way[index - 1], left)
		left -= leg
	return _way[0]


# How far from its own way it is drawn while the launch that lowers it is itself still sailing in (PatrolLook.Trip.IN):
# beside the hull as that is drawn, and less and less so as it rows off.
func _comes_with(creature: Creature) -> Vector2:
	var deck := creature.get_node_or_null(^"PatrolLook") as PatrolLook
	if deck == null or deck.trip != PatrolLook.Trip.IN or creature.squad_state != PatrolRoute.Squad.ROWING_IN:
		return Vector2.ZERO
	return (deck.position * (1.0 - clampf(creature.dinghy_t, 0.0, 1.0))).round()


# And it shows no sooner than the launch does.
func _launch_alpha(creature: Creature) -> float:
	var deck := creature.get_node_or_null(^"PatrolLook") as PatrolLook
	return deck.modulate.a if deck != null and deck.trip == PatrolLook.Trip.IN else 1.0


# How far it still has to go down to the water, 1 to 0 in even steps.
func _hung(creature: Creature) -> float:
	if not _beside.is_finite() or creature.squad_state == PatrolRoute.Squad.ASHORE:
		return 0.0
	return ceilf((1.0 - clampf(creature.dinghy_t / maxf(_lowering(creature), 0.001), 0.0, 1.0)) * LOWER_STEPS) / LOWER_STEPS


func _aloft_px(creature: Creature) -> float:
	return roundf(_hung(creature) * LOWER_PX)


# Swung out over the side, and in again: it comes up in steps while it is still high.
func _hung_alpha(creature: Creature) -> float:
	return clampf(2.0 - 1.8 * _hung(creature), 0.2, 1.0)


# A new squad call: a call window over one of this boat's soldiers. On a client the call can arrive
# a frame before the soldiers do, so a call with nobody to show over waits for one, up to PENDING_S.
func _speak(creature: Creature) -> void:
	var serial: int = creature.squad_serial
	if _serial < 0:
		_serial = serial
		return
	if serial != _serial:
		_serial = serial
		_pending_s = PENDING_S
	if _pending_s <= 0.0:
		return
	_pending_s -= get_process_delta_time()
	var session := CoopSession.of(creature)
	var lines := _lines(creature.data.patrol, creature.squad_call, CoopSession.locale_of(session))
	var caller := _caller(creature, session)
	if lines.is_empty() or caller == null or session == null:
		return
	_pending_s = 0.0
	last_call = session.called("%s_squad_%s" % [creature.data.id, PatrolRoute.Call.find_key(creature.squad_call)], lines)
	last_caller = caller
	calls_shown += 1
	session.show_call(caller, last_call)


static func _lines(patrol: PatrolData, call: int, locale: String) -> PackedStringArray:
	var english: bool = locale == "en"
	match call:
		PatrolRoute.Call.SPOT:
			return patrol.squad_spot_lines_en if english else patrol.squad_spot_lines_es
		PatrolRoute.Call.LEAVE:
			return patrol.squad_leave_lines_en if english else patrol.squad_leave_lines_es
	return patrol.squad_land_lines_en if english else patrol.squad_land_lines_es


# The soldier the call shows over: one giving chase for a spot call, else the one nearest the landing.
func _caller(creature: Creature, session: CoopSession) -> Node2D:
	if session == null or not is_inside_tree():
		return null
	var landing: Vector2 = IslandLayout.cell_center(creature.landing)
	var best: Node2D = null
	for node: Node in get_tree().get_nodes_in_group(FreeHandle.SOLDIER_GROUP):
		var soldier := node as Creature
		if soldier == null or soldier.is_queued_for_deletion() or CoopSession.of(soldier) != session:
			continue
		if creature.squad_call == PatrolRoute.Call.SPOT and soldier.state_id == SearchCapture.State.CHASE:
			return soldier
		if best == null or soldier.global_position.distance_to(landing) < best.global_position.distance_to(landing):
			best = soldier
	return best

