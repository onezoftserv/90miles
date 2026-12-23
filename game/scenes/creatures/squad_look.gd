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
## los-bichos-vivos: on a client, where the soldier and the dinghy are drawn between two synced places.
var _walk: DrawnGlide = null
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


func _ready() -> void:
	process_priority = 1
	add_to_group(GROUP)


func _process(delta: float) -> void:
	step(delta)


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
		dinghy_visible = out
		if out:
			var landing: Vector2 = IslandLayout.cell_center(creature.landing)
			dinghy_px = creature.global_position.lerp(landing, clampf(creature.dinghy_t, 0.0, 1.0))
		_draw_dinghy(creature, out, delta)
		_speak(creature)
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
		var at := Vector2(-1.0, roundf(_top_y - MARK_OVER_PX - life.life.bounce.hop_px()) - 7.0)
		draw_rect(Rect2(at - Vector2.ONE, Vector2(4.0, 9.0)), MARK_LINE)
		draw_rect(Rect2(at, Vector2(2.0, 4.0)), MARK)
		draw_rect(Rect2(at + Vector2(0.0, 5.0), Vector2(2.0, 2.0)), MARK)


# The soldier's figure: its look on first use, then the pose and facing of its drawn motion now.
func _draw_soldier(creature: Creature, delta: float) -> void:
	if soldier_sprite == null:
		_make_soldier(creature)
	if _walk == null and DrawnGlide.wanted(creature):
		_walk = DrawnGlide.new()
	_out = _out.move_toward(Vector2.ZERO, OUT_PX_S * delta)
	position = (_walk.follow(creature.position, delta) if _walk != null else Vector2.ZERO) + _out.round()
	if life != null:
		var captive := CaptiveLook.led_by(creature, LEASH_TILES)
		if captive == null and creature.state_id == SearchCapture.State.RETURN and is_instance_valid(_leads) and CaptiveLook.is_led(_leads) and _leads.movement_state == MovementStep.Move.DRAGGED:
			# The squad leaves with the one it holds: the rope stays till they sit in the boat.
			captive = _leads
		_leads = captive
		life.step(delta, creature, creature.global_position + position, captive.global_position - creature.global_position if captive != null else Vector2.ZERO)
		facing = life.life.facing
		pose = PlayerPose.Pose.STANDING if not facing.moving() else (PlayerPose.Pose.RUN if life.life.running() else PlayerPose.Pose.WALK)
		life.life.draw_on(soldier_sprite)
		run_dust.step(delta, pose == PlayerPose.Pose.RUN, PersonLife.way(facing.dir))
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
		var index: int = GuardacostasArt.node_number(String(creature.name)) % DinghyCrew.SEATS.size()
		return look.dinghy.place_of(index, look._on_sand) - creature.global_position
	return Vector2.ZERO


# The dinghy as a child of the boat's creature node, so it sorts by its own place on the beach.
func _draw_dinghy(creature: Creature, out: bool, delta: float) -> void:
	if not out:
		_row = null
		_rowed_in_s = INF
		if dinghy != null:
			dinghy.hide_dinghy()
		return
	if dinghy == null:
		dinghy = DinghyLook.new()
		dinghy.name = DinghyLook.NODE_NAME
		dinghy.add_to_group(&"art_view")
		creature.add_child(dinghy)
	var ashore: bool = creature.dinghy_t >= 1.0 and creature.squad_state == PatrolRoute.Squad.ASHORE
	if _row == null and DrawnGlide.wanted(creature):
		_row = DrawnGlide.new()
	var at: Vector2 = dinghy_px + (_row.follow(dinghy_px, delta) if _row != null else Vector2.ZERO)
	# la-gente-tambien: over sand nobody rows: its crew hauls it, and it lies on its keel as it goes.
	var rowing: bool = creature.squad_state != PatrolRoute.Squad.ASHORE
	var on_sand: bool = not GroundLook.is_water(creature, at)
	if on_sand and not _on_sand and creature.squad_state == PatrolRoute.Squad.ROWING_IN and _rowed_in_s == 0.0:
		beached.emit()
	_on_sand = on_sand
	_rowed_in_s = 0.0 if creature.squad_state == PatrolRoute.Squad.ROWING_IN else _rowed_in_s + delta
	dinghy.show_at(at, ashore or on_sand)
	dinghy.step_crew(delta, creature.data.patrol.squad_size if rowing else 0, on_sand)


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

