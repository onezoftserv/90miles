class_name CompanionLook
extends Node
## la-gente-tambien (art-pass "Companions walk with their legs"): how a companion on an island is drawn, a
## child of its CompanionBody on every peer. It reads what the body already has (its place, its state) and
## writes only to the figure, its shadow and its marks, never to the body:
## - its legs, its breath, its glances and its hands (PersonLife), wading and swimming where a player does;
## - beside the others of the party, never on top of them (CompanionSpread);
## - what it needs and what it fears, on its body;
## - across the board from a player who deals the dominoes (DominoTable), and at a build its skill helps
##   (HelpingHand);
## - its stone and its rope as they leave its hands (ThrowLook), and what it found, tossed to a player;
## - its care for a hurt player beside it (CaringHand);
## - its death: it falls as a player does, and lies.
## `step(delta)` is one frame; `_process` calls it and the tests drive it.

## It hits the ground: the sound's moment.
signal fell_down
## A stone leaves its hand, or its rope, or something it found (FIND).
signal threw(call: StringName)
## Its care has done a player some good (now and then while it lasts).
signal tended(player: PlayerBody)

const NODE_NAME: StringName = &"Look"
const SHADOW: NodePath = ^"Shadow"
const WATER: Shader = preload("res://scenes/art/waterline.gdshader")
const STONE: StringName = &"stone"
const ROPE: StringName = &"rope"
const FIND: StringName = &"find"
## What leaves this near its place, and nobody else's, came out of its hands.
const FROM_HAND_PX: float = 12.0
## A figure's feet line under its place.
const FEET_LINE_PX: float = 4.0

var life: PersonLife = null
## What it needs, as its body shows it now.
var need: NeedTell.Need = NeedTell.Need.NONE
var run_dust: RunDust = null
## The legs' and the figure's place beside the body's own (whole pixels).
var apart: Vector2 = Vector2.ZERO
var _body: CompanionBody = null
var _spread: CompanionSpread = CompanionSpread.new()
var _help: HelpingHand = HelpingHand.new()
var _care: CaringHand = CaringHand.new()
var _needs: BodyTellTuning = BodyTellTuning.standard()
var _tuning: PersonTuning = PersonTuning.standard()
var _water: ShaderMaterial = null
var _lying: LyingWater = null
## How deep in the water it is drawn now (px), 0 on dry ground.
var _sunk: int = 0
var _sits: bool = false
var _fear_s: float = 0.0
var _was_alive: bool = true
var _fall_s: float = -1.0


## The look of `body`, made once its figure is there; null with the art stripped.
static func give(body: CompanionBody) -> CompanionLook:
	if body.sprite == null or body.data == null:
		return null
	var frames: SpriteFrames = NpcLookData.frames_of(body.npc_id)
	if frames == null:
		return null
	var made := CompanionLook.new()
	made.name = NODE_NAME
	made._body = body
	made.life = PersonLife.new(hash(body.npc_id), frames)
	made.life.company = true
	made._was_alive = body.alive
	body.add_child(made)
	return made


func _ready() -> void:
	run_dust = RunDust.new()
	run_dust.name = &"RunDust"
	_body.add_child.call_deferred(run_dust)
	PersonVoice.hear_calls(_body, life.speak)
	_body.called.connect(_on_called)
	var session := CoopSession.of(_body)
	if session != null and not _body.data.companion.brings.is_empty():
		session.pickups.child_entered_tree.connect(_on_find)


func _process(delta: float) -> void:
	step(delta)


## One frame of the figure, from the body as it is now.
func step(delta: float) -> void:
	if _body == null or _body.sprite == null or not _body.is_visible_in_tree():
		return
	var drawn: Vector2 = _body.global_position
	life.let_go = _body.let_go_px()
	if not _body.alive:
		# cada-uno-en-su-sitio: it falls back to its own place, the same on every peer, and makes no room for whoever comes near.
		apart = _spread.go(delta, Vector2.ZERO)
	if _step_death(delta, apart):
		return
	_help.step(delta, _body)
	var helps: bool = _help.at != HelpingHand.NOWHERE
	var work: Vector2 = _help.way_to(drawn, _spread.tuning.reach_px) if helps else Vector2.ZERO
	var table := DominoTable.of(_body)
	if table != null:
		helps = false
		apart = _spread.go(delta, table.seat_px(_body))
	else:
		apart = _spread.step(delta, _place_in_party(), drawn, _others(), _dry, work)
	var sink: int = GroundLook.sink_at(_body, drawn)
	life.afloat = sink >= WaterPassage.SWIMS_FROM
	life.sunk_px = 0 if life.afloat else sink
	life.limps = _is_lame()
	life.heed = _away_from_fire(drawn) if _body.afraid else Vector2.ZERO
	_sit_at(table)
	var doing: StringName = &""
	if PersonVoice.talks(_body, _body.npc_id, _talks_in()):
		doing = BodyGesture.TALK
	elif helps:
		doing = BodyGesture.WORK
		work = _help.looks_at(drawn + apart) - drawn - apart
	need = _need()
	_care.step(delta, _body)
	if _care.told:
		TendMark.over(_care.patient)
		tended.emit(_care.patient)
	if doing == &"" and _care.hands_on and table == null:
		doing = BodyGesture.WORK
		work = _care.patient.global_position + _care.patient.drawn_off - drawn - apart
	if doing == &"" and need != NeedTell.Need.NONE:
		doing = NeedTell.GESTURES[need]
	life.step(delta, drawn + apart, _body, doing, work if doing == BodyGesture.WORK else Vector2.ZERO)
	if life.fronts() and not life.facing.moving():
		# At rest from the front it is mirrored as the host has it facing: the hand that throws.
		life.mirror = _body.facing_left
	var shift: Vector2 = apart + (table.lean_px(_body) if table != null and not life.facing.moving() else Vector2.ZERO)
	life.draw_on(_body.sprite, shift + Vector2(_tremble(delta), 0.0))
	StatusOverlays.turn(_body.sprite, life.fronts() and not life.facing.moving())
	_wet(sink)
	var shadow := _body.get_node_or_null(SHADOW) as DropShadow
	if shadow != null:
		shadow.position = shift + PersonLife.SHADOW
		shadow.visible = sink == 0
	if run_dust != null and run_dust.is_inside_tree():
		# A pixel behind the figure, so the body covers what its heels raise.
		run_dust.position = shift + Vector2.UP
		run_dust.step(delta, life.running() and sink == 0, PersonLife.way(life.facing.dir))


# At a game of dominoes it takes the seat across from the player, facing the board.
func _sit_at(table: DominoTable) -> void:
	if table != null:
		life.heed = table.facing_of(_body)
	if (table != null) == _sits:
		return
	_sits = table != null
	life.bounce.kick(life.bounce.tuning.stop_kick if _sits else life.bounce.tuning.start_kick)
	life.rest_in(&"sit_down" if _sits else &"idle_down")


# Its arm: the stone or the rope goes out as the call is heard, the body with it.
func _on_called(state: StringName) -> void:
	if (state != STONE and state != ROPE) or not _body.alive:
		return
	var from: Vector2 = _body.global_position + _body.sprite.position
	var made := ThrowLook.make(_body, state, from.round())
	if made == null:
		return
	life.bounce.kick(life.bounce.tuning.swing_kick)
	life.gesture.play(BodyGesture.SWING, made._to - from)
	threw.emit(state)


# Something it found flies to a player (CompanionKeeper): it comes out of its hands. Its place in the session is
# where the flight starts, on every peer.
func _on_find(node: Node) -> void:
	var item := node as WorldItem
	if item == null or not _body.alive or not item.fly_from.is_finite() or not _body.data.companion.brings.has(item.item_id):
		return
	var gap: float = item.fly_from.distance_to(_body.position)
	if gap > FROM_HAND_PX:
		return
	for player: Node in _body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		if player.multiplayer == _body.multiplayer and (player as PlayerBody).position.distance_to(item.fly_from) < gap:
			return
	life.bounce.kick(life.bounce.tuning.swing_kick)
	life.gesture.play(BodyGesture.SWING, item.position - item.fly_from)
	item.hand_px = -ThrowLook.HAND.y
	threw.emit(FIND)


## Its place in the party, from the bodies' order in their group, the same on every peer.
func _place_in_party() -> int:
	var before: int = 0
	for other: CompanionBody in _party():
		if String(other.name) < String(_body.name):
			before += 1
	return before


func _others() -> PackedVector2Array:
	var places := PackedVector2Array()
	for other: CompanionBody in _party():
		if other != _body and other.alive:
			places.append(other.global_position)
	return places


func _party() -> Array[CompanionBody]:
	var found: Array[CompanionBody] = []
	if _body.is_inside_tree():
		for node: Node in _body.get_tree().get_nodes_in_group(CompanionState.GROUP):
			var other := node as CompanionBody
			if other != null and other.multiplayer == _body.multiplayer and not other.is_queued_for_deletion():
				found.append(other)
	return found


func _dry(at: Vector2) -> bool:
	return GroundLook.is_dry(_body, at)


# Whether something it has slows its walk (Dayana's ankle).
func _is_lame() -> bool:
	if _body.statuses.is_empty() or _body.data.companion == null:
		return false
	for status: CompanionStatusData in _body.data.companion.statuses:
		if status != null and status.walk_speed_mult < 1.0 and _body.statuses.has(String(status.id)):
			return true
	return false


# The keeper of the standing people's talks, whose panel its words come out in.
func _talks_in() -> Node:
	var own: Node = _body.keeper()
	return own.get(&"keeper") as Node if own != null else null


# el-chino: it stands with its back to the nearest lit fire while that frightens it.
func _away_from_fire(at: Vector2) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	var best_px: float = INF
	for node: Node in _body.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and fire.multiplayer == _body.multiplayer and fire.global_position.distance_to(at) < best_px:
			best_px = fire.global_position.distance_to(at)
			best = at - fire.global_position
	return best


# Fear shakes it a pixel to either side, in bursts.
func _tremble(delta: float) -> float:
	if not _body.afraid or life.facing.moving() or life.afloat:
		_fear_s = 0.0
		return 0.0
	_fear_s += delta
	if fmod(_fear_s, _tuning.fear_every_s) >= _tuning.fear_burst_s:
		return 0.0
	return -1.0 if floori(_fear_s * _tuning.fear_steps_s) % 2 == 0 else 1.0


# body-tells "Meter idles": what it needs and its body asks for while it stands: the lines are the players'.
func _need() -> NeedTell.Need:
	var block: CompanionData = _body.data.companion
	if block == null or not block.has_meters or not _body.alive or _sits or life.facing.moving() or life.afloat:
		return NeedTell.Need.NONE
	if _body.thirst < _needs.thirst_below:
		return NeedTell.Need.PARCHED
	return NeedTell.Need.HUNGRY if _body.hunger < _needs.hunger_below else NeedTell.Need.NONE


# In water `sink` px deep: cut where the water stands on it (at a swimmer's line once it swims), with the ring
# round it.
func _wet(sink: int) -> void:
	if sink == _sunk:
		return
	_sunk = sink
	if sink > 0:
		if _water == null:
			_water = ShaderMaterial.new()
			_water.shader = WATER
		_water.set_shader_parameter(&"water_line_y", BodyArt.standard().water_line_y() + PlayerPose.SWIM_DROP_PX - minf(float(sink), PlayerPose.SWIM_DROP_PX))
	_body.sprite.material = _water if sink > 0 else null


# --- its death -------------------------------------------------------------------------------------

# A death seen on this peer: the players' own fall (BodyTellTuning), over its feet and to the side it faced;
# then it lies there, grey after a moment. One first seen dead lies at once. True while it is dead.
func _step_death(delta: float, shift: Vector2) -> bool:
	if _body.alive:
		if _fall_s >= 0.0:
			_body.sprite.offset = PlayerPose.OFFSET
		_was_alive = true
		_fall_s = -1.0
		return false
	if _fall_s < 0.0:
		# One the sea took was not on its feet: it does not topple over on the water, it is just still.
		_fall_s = INF if not _was_alive else (_needs.fall_s if _sunk > 0 else 0.0)
		_was_alive = false
		_wet(0)
		need = NeedTell.Need.NONE
	var before: float = _fall_s
	_fall_s += delta
	var sprite: Sprite2D = _body.sprite
	var side: float = -1.0 if _body.facing_left else 1.0
	var share: float = clampf(_fall_s / maxf(_needs.fall_s, 0.001), 0.0, 1.0)
	var shadow := _body.get_node_or_null(SHADOW) as DropShadow
	if shadow != null:
		shadow.visible = true
		shadow.position = shift + PersonLife.SHADOW
		shadow.size = DropShadow.Size.BODY if share >= 1.0 else DropShadow.Size.LARGE
	sprite.scale = Vector2.ONE
	sprite.position = shift
	sprite.offset = PlayerPose.OFFSET
	if share < 1.0:
		life.rest_in(NpcLookData.STILL_ANIMATION, _body.facing_left)
		sprite.texture = NpcLookData.frame_of(_body.npc_id)
		sprite.flip_h = _body.facing_left
		# se-te-ve-en-el-cuerpo: picture by picture, off its feet, as the players do.
		var turned: float = PlayerPose.fall_turn(share)
		sprite.rotation = side * PI / 2.0 * turned
		sprite.position = shift + PlayerPose.fall_slide(turned, side)
		sprite.modulate = Color.WHITE
		return true
	if before < _needs.fall_s:
		fell_down.emit()
		if _dry(_body.global_position):
			BeastFx.stamp(_body, _body.position + shift + Vector2(side * 6.0, FEET_LINE_PX), BeastFx.Kind.PUFF)
	sprite.rotation = 0.0
	# Lower by its offset: by its place it would be sorted in front of whoever stands beside it.
	sprite.offset = PlayerPose.sprite_offset(PlayerPose.Pose.DEAD)
	sprite.texture = NpcLookData.frames_of(_body.npc_id).get_frame_texture(&"dead", 0)
	sprite.flip_h = _body.facing_left
	sprite.modulate = _body.DEAD_TINT if _fall_s >= _needs.fall_s + _tuning.pale_after_s else Color.WHITE
	StatusOverlays.turn(sprite, false)
	_lie_in_water(delta, shift, shadow)
	return true


# tendio-en-la-arena: one who died in water lies in it, as the players do, and has no shadow on it.
func _lie_in_water(delta: float, shift: Vector2, shadow: DropShadow) -> void:
	var at: Vector2 = _body.global_position
	var there: int = LyingWater.deep(GroundLook.sink_at(_body, at)) if GroundLook.is_water(_body, at) else 0
	if _lying == null:
		if there == 0:
			return
		_lying = LyingWater.new()
		_body.add_child(_lying)
		_body.move_child(_lying, _body.sprite.get_index())
	if _lying.still(delta, there, _body.sprite, FEET_LINE_PX) and shadow != null:
		shadow.visible = false
