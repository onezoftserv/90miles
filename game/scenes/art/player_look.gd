class_name PlayerLook
extends Node2D
## How a player is drawn (art-pass "Player frames and anchor", "Player poses", "Player facing",
## "Swimmers at the water line", "Clothing colours", "Player look slots"; design.md D1-D3, D6, D19,
## C1, C2): the composite of its look slot's look on `Sprite`, in the pose its body's states pick,
## turned by its drawn motion; the dive ripple on `Ripple`; the swim ring on `SwimRing` (art-sprite-
## polish D1), centred on the water line the body is cut at; the shadow; and the hurt blink on a hit
## (survival-meters "Hurt cue on the body"; damage-feedback design D4), from the health this peer
## holds for the body. Drawing only (`art_view`,
## set in the scene): every frame it reads the body's states and position and writes nothing back.
## `step(delta)` is one frame; `_process` calls it and the tests drive it.

## la-gente-se-mueve: the frame of a gesture or a gait that is heard has just been shown (the blade going in,
## an arm entering the water, the hands coming down on the work, a bite, a foot landing). `gesture` is the
## animation without its facing (`row`, `stroke`, `work`, `swing`, `use`, `run`, `walk`). Drawing only: the
## sounds listen, nothing here plays one.
signal gesture_beat(gesture: StringName, frame: int)

## la-gente-se-mueve: the frames of each animation that are heard.
const BEATS: Dictionary[StringName, Array] = {
	&"row": [1], &"stroke": [1, 3], &"work": [1], &"swing": [1], &"use": [1], &"run": [0, 3], &"walk": [0, 3], &"carry": [0, 3],
}
const RIPPLE_ANIMATION: StringName = &"dive"
const SWIM_RING_ANIMATION: StringName = &"swim"
## el-que-se-agarra: the float a player carries that is drawn round them in the water.
const TUBE_ITEM: StringName = &"inner_tube"
## la-mano-a-la-vista: a guest's bag has heard by then that the tube they gave is gone.
const TUBE_GONE_S: float = 1.0
## art-sprite-polish D5 ("Cover over a crouched body"): the rows of a Brush tile that hold the bush's
## front, drawn over the body so a crouched player is covered to about the chin and a standing one
## to mid-thigh; the rows above stay behind it.
const BUSH_FRONT_TOP: int = 4
const BUSH_FRONT_ROWS: int = 11
## el-roce (Don't Starve Together's grass that rustles as you pass): a body that walks or runs into a
## bush shakes its front rows sideways, a step every RUSTLE_STEP_S, in whole pixels. A crouched or
## crawling body slips in without a rustle: the careful gait stays quiet to the eye too.
const RUSTLE_STEP_S: float = 0.05
const RUSTLE_STEPS: PackedFloat32Array = [0.0, 1.0, -1.0, 1.0, -1.0, 1.0, 0.0]
## el-roce: no bush cell.
const NO_BUSH: Vector2i = Vector2i(-1048576, -1048576)
const TILE_PX: float = 16.0
## art-sprite-polish D2 ("A swimmer north of the deck goes under it"): the look's z while it swims
## just north of a drawn deck or board, between the crossing's sea (-40) and its deck (-20), so the
## planks hide the body under them and only the head shows above; 0 everywhere else.
const UNDER_DECK_Z: int = -21
## se-te-ve-en-el-cuerpo: one who is dragged, over the ground and under whoever stands on it.
const DRAGGED_Z: int = -1
## A body turned sideways that braces itself stands with its feet apart: this frame of the walk, this much lower, so
## both are on the ground.
const BRACED_FRAME: int = 1
const BRACED_PX: float = 2.0
## el-rebote: the figure's drawn height, the feet line under the body's origin, and the rise of
## thirst or hunger in one frame that reads as a drink or a meal.
const FIGURE_PX: float = 28.0
const FEET_PX: float = 4.0
const USE_JUMP: float = 3.0
## la-gente-se-mueve D4: a thing nearer than this to the body's middle has no side to face.
const FACE_PX: float = 4.0

## The pose drawn now.
var pose: PlayerPose.Pose = PlayerPose.Pose.STANDING
## The look of the body's slot, and its composite.
var look_data: PlayerLookData = null
var composed: ComposedLook = null
var facing: Facing = Facing.new()
var _art: BodyArt = null
var _slot: int = -1
var _material: ShaderMaterial = null
## la-pinta: the pinta the look was last composed with.
var _pinta: String = ""
var _tuning: HurtCueTuning = HurtCues.tuning()
var _health_watch: MeterWatch = MeterWatch.of_health()
var _blink: HurtBlink = HurtBlink.new(_tuning.blink_s, _tuning.blink_hz)
## se-te-ve-en-el-cuerpo: how much longer the body swings.
var _swing_left_s: float = 0.0
## The Brush tile the bush front copies now, [source, atlas coords, alternative]; [] while hidden.
var bush_tile: Array = []
## el-roce: the bush cell the body is in (NO_BUSH: none), and the seconds its rustle has run (-1:
## still).
var bush_cell: Vector2i = NO_BUSH
var rustle_s: float = -1.0
var _brush: TileMapLayer = null
## body-tells "Meter idles": the need this body shows while it stands, and the marks that draw it.
var need_tell: NeedTell = NeedTell.new()
## The need the body shows now (a gesture that ranks under all the others).
var need: NeedTell.Need = NeedTell.Need.NONE
## body-tells "Death moment": seconds left of the fall, and of the stillness after it.
var _fall_left_s: float = 0.0
var _still_left_s: float = 0.0
var _was_upright: bool = false
## el-rebote: the drawn body's squash and stretch (a hit, a take, setting off and stopping, a use,
## the idle breath), and what it saw last frame to tell those apart.
var bounce: BodyBounce = BodyBounce.new()
## la-polvareda: the sand a running body kicks up at its heels.
var run_dust: RunDust = null
## las-manos-en-la-obra: the prints it leaves on the sand.
var sand_prints: SandPrints = SandPrints.new()
## se-te-ve-en-el-cuerpo: what the wind and the current do with it.
var stance: WindStance = WindStance.new()
## la-gente-se-mueve: what the body does with itself (work, a swing, a drink, a blink), and the frame its
## last beat was told for.
var gesture: BodyGesture = BodyGesture.new()
## las-manos-en-la-obra: what its hands hold and do: a tool, a line in the water, a meal, a thing on the bench.
var hands: HandsLook = HandsLook.new()
var _shown: StringName = &""
## la-gente-tambien: what others do to this body, and what it says with itself.
var acts: PlayerActs = PlayerActs.new()
var _shown_frame: int = -1
var _was_moving: bool = false
var _tube_gone_s: float = 0.0
## la-mano-a-la-vista: how many tubes were in the hand when it was last drawn in the water.
var _tubes_seen: int = 0
## la-mano-a-la-vista: how long until a cup thrown to them is in their hand, and whether they have drunk it by the numbers.
var _sip_in_s: float = 0.0
var _sip_waits: bool = false
## la-balsa-se-mece: how far the planks under this body are drawn from their place (CrossingRide sets it, every
## frame of a crossing), so the figure stands on them. The body itself never moves.
var ride_px: Vector2 = Vector2.ZERO
## la-ultima-mirada: the part of it that is not the sea's: how far off the hull's picture a swimmer beside it is drawn.
var beside_px: Vector2 = Vector2.ZERO
## del-agua-a-la-balsa: this figure's dealings with the water: the way in and out, wading, what it leaves on it.
var water: BodyWater = null
var _last_thirst: float = -1.0
var _last_hunger: float = -1.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var ripple: AnimatedSprite2D = $Ripple
@onready var swim_ring: AnimatedSprite2D = $SwimRing
@onready var tube_back: Sprite2D = $TubeBack
@onready var tube_front: Sprite2D = $TubeFront
@onready var shadow: DropShadow = $Shadow
@onready var bush_front: Sprite2D = $BushFront


func _ready() -> void:
	_art = BodyArt.standard()
	_material = sprite.material as ShaderMaterial
	var frame_top: int = _art.feet_y - _art.feet_row - 1
	var water_line_y: float = float(_art.water_row + frame_top + _art.swim_drop_px)
	if _material != null:
		_material.set_shader_parameter(&"water_line_y", water_line_y)
	# The ring's middle row on the line the body is cut at (its offset centres it, in the scene).
	swim_ring.position = Vector2(0.0, water_line_y)
	tube_back.position = swim_ring.position
	tube_front.position = swim_ring.position
	add_child(hands)
	add_child(sand_prints)
	add_child(stance)
	run_dust = RunDust.new()
	run_dust.name = &"RunDust"
	add_child(run_dust)
	water = BodyWater.new(self)
	step(0.0)


func _exit_tree() -> void:
	acts.stop_listening()


# mirando-pa-otro-lado: one that never entered the tree (the lobby only asks for its clothes) has not taken them in
# as children, so nobody else frees them.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for own: Variant in [hands, sand_prints, stance]:
			if is_instance_valid(own) and (own as Node).get_parent() == null:
				(own as Node).free()


func _process(delta: float) -> void:
	step(delta)
	acts.place(self)


## One frame: follows the body's slot, drawn position and states now.
func step(delta: float) -> void:
	var body := get_parent() as PlayerBody
	if body == null:
		return
	if body.look_slot != _slot or body.pinta != _pinta:
		_pinta = body.pinta
		_show_slot(body.look_slot)
	# se-ve-al-preso: off whoever leads it, or beside the hull it got out of: where it stands is asked by all the rest.
	acts.captive.follow(delta, body)
	water.read(body, delta)
	# camina-parejo: a figure let back to where its body stands walks nowhere, and turns to nothing.
	var let_go: Vector2 = body.net.motion.let_go if body.net != null else Vector2.ZERO
	var meters := body.get_node_or_null(^"SurvivalMeters") as SurvivalMeters
	var dead: bool = meters != null and meters.dead
	var down: bool = BodyLook.is_down(body)
	facing.lies = down or dead
	facing.observe(stance.of_its_own(body.global_position + body.drawn_off + acts.captive.apart - let_go + water.way(), body, facing, delta), delta)
	water.face()
	position = ride_px + body.drawn_off + acts.captive.apart_px + water.lag()
	pose = water.pose_for(PlayerPose.pick(body.movement_state, body.stealth_state, down, dead, facing.moving(), BodyLook.seat_of(body)))
	acts.step(delta, self, body)
	_step_fall(delta)
	_step_need(body, meters, delta)
	hands.read(body, self, delta)
	_step_gesture(body, delta)
	_draw_pose(body.heavy_hands)
	hands.show_over(body, self, delta)
	_tell_beat()
	# la-cama D7: asleep in a bed, the body is the sleeper the bed draws under its net.
	if body.rest_state == PlayerBody.REST_BED:
		sprite.visible = false
		shadow.visible = false
	_draw_tube(body, delta)
	if _north_of_a_deck(body):
		z_index = UNDER_DECK_Z
	else:
		# se-te-ve-en-el-cuerpo: who is dragged lies behind whoever drags them.
		z_index = DRAGGED_Z if acts.drag != null and acts.drag.puller != null else acts.captive.sorts_by(body)
	water.finish(delta, _material, tube_back.visible)
	_draw_bush_front(body)
	_rustle(delta)
	_draw_hurt(meters, delta)
	_draw_bounce(meters, delta)
	if run_dust != null:
		run_dust.step(delta, pose == PlayerPose.Pose.RUN and facing.moving(), _dir_vector(facing.dir), body.terrain.terrain_at(body.cell()))
	stance.step(delta, braced(), body.terrain.terrain_at(body.cell()))
	sand_prints.step(delta, body, pose in [PlayerPose.Pose.WALK, PlayerPose.Pose.RUN, PlayerPose.Pose.CROUCH])


# Composes (or takes from the cache) the slot's look and colours the clothing in the slot's row.
func _show_slot(slot: int) -> void:
	_slot = slot
	look_data = Pinta.apply(_art.look_for_slot(slot), _pinta)
	composed = LookComposer.compose(look_data)
	sprite.sprite_frames = composed.frames
	if _material != null:
		# Row 0 of player_ramps.png is the key ramp.
		_material.set_shader_parameter(&"slot_row", clampi(slot, 0, NetPeers.MAX_PLAYERS - 1) + 1)


# la-gente-se-mueve D3, D4: what the body does with itself now, from what this peer already has: a teammate's
# or its own hold (WorkShown), the bench, the paddle, a line said over it. It faces what it works on.
func _step_gesture(body: PlayerBody, delta: float) -> void:
	var upright: bool = pose in [PlayerPose.Pose.STANDING, PlayerPose.Pose.WALK, PlayerPose.Pose.RUN] and not falling()
	var doing: StringName = &""
	var at: Vector2 = Vector2.ZERO
	if upright and not facing.moving():
		var sea: Crossing = water.crossing
		var peer: int = sea.peer_of(body) if sea != null else 0
		var side: int = sea.paddling_side(peer) if sea != null else 0
		if side != 0:
			doing = BodyGesture.ROW
			at = Vector2(side * TILE_PX, 0.0)
		elif sea != null and sea.ropes.hands.has(peer):
			# jalen-parejo: at the raft's rope, for as long as they pull.
			doing = BodyGesture.WORK
			at = sea.ropes.spot_of(sea, sea.ropes.hands[peer]) - body.global_position
		elif acts.duel.doing != &"":
			doing = acts.duel.doing
			at = acts.duel.toward
		elif is_instance_valid(acts.batting):
			# al-bate: a pitch is on its way to them.
			doing = BodyGesture.SWING
			at = acts.batting.toward
		elif hands.doing != &"":
			doing = hands.doing
			at = hands.toward
		elif acts.hands_full:
			# se-te-ve-en-el-cuerpo: whoever holds the rope lets go of it for no word and no need.
			pass
		elif body.has_node(NodePath(CoopSession.BUBBLE_NAME)):
			doing = BodyGesture.TALK
		elif NeedTell.GESTURES.has(need) and not body.heavy_hands and not braced():
			doing = NeedTell.GESTURES[need]
	gesture.asked_frame = hands.frame if doing != &"" and doing == hands.doing else -1
	if doing == BodyGesture.DUEL:
		gesture.asked_frame = acts.duel.frame
	elif doing == BodyGesture.SWING:
		gesture.asked_frame = 0
	gesture.step(delta, upright, facing.moving(), doing, at)
	if hands.offered.gift != null and gesture.now == BodyGesture.TAKE:
		# la-mano-a-la-vista: whoever takes something keeps turned to the one they hold something out to.
		facing.turn(hands.toward)
	elif gesture.now != &"" and gesture.toward.length() >= FACE_PX:
		facing.turn(gesture.toward)
	elif hands.doing == BodyGesture.FISH and not facing.moving():
		# In the shallows only the head shows: it looks at the water it fishes.
		facing.turn(hands.toward)
	elif hands.offered.gift != null and not facing.moving():
		# se-te-ve-en-el-cuerpo: one who crouches already gives from there.
		facing.turn(hands.toward)


# The gesture's animation now, or &"" when the pose itself shows (or the look has no such frames).
func _gesture_animation() -> StringName:
	if gesture.now == &"" or sprite.sprite_frames == null:
		return &""
	var found: StringName = BodyGesture.animation(gesture.now, Facing.row_name(facing.dir))
	return found if sprite.sprite_frames.has_animation(found) else &""


# Tells a frame that is heard as it first shows.
func _tell_beat() -> void:
	if sprite.animation == _shown and sprite.frame == _shown_frame:
		return
	_shown = sprite.animation
	_shown_frame = sprite.frame
	var named: StringName = StringName(String(_shown).get_slice("_", 0))
	if sprite.visible and BEATS.has(named) and BEATS[named].has(_shown_frame):
		gesture_beat.emit(named, _shown_frame)


# Holds `animation` at `frame`, its own clock stopped.
func _hold_frame(animation: StringName, frame: int) -> void:
	if sprite.is_playing() or sprite.animation != animation:
		sprite.stop()
		sprite.animation = animation
	sprite.frame = mini(frame, sprite.sprite_frames.get_frame_count(animation) - 1)


func _draw_pose(heavy: bool = false) -> void:
	var body_shown: bool = PlayerPose.shows_body(pose)
	sprite.visible = body_shown
	shadow.visible = PlayerPose.shows_shadow(pose) and not acts.captive.seated
	var shadow_size: DropShadow.Size = DropShadow.Size.BODY if PlayerPose.lies(pose) else DropShadow.Size.LARGE
	if shadow.size != shadow_size:
		shadow.size = shadow_size
	_show_ripple(PlayerPose.shows_ripple(pose))
	_show_swim_ring(PlayerPose.shows_swim_ring(pose))
	if _material != null:
		_material.set_shader_parameter(&"water_line_on", PlayerPose.shows_water_line(pose))
	if not body_shown or sprite.sprite_frames == null:
		return
	# body-tells "Death moment": while it falls the figure is still its standing frame, turning
	# over its feet toward the side it last faced; then it lies still for the hold.
	var drawn: PlayerPose.Pose = PlayerPose.Pose.STANDING if falling() else pose
	var moving: bool = facing.moving() or water.keeps_up()
	var animation: StringName = PlayerPose.animation(drawn, facing.dir, moving)
	if (heavy or acts.hands_full) and drawn in [PlayerPose.Pose.STANDING, PlayerPose.Pose.WALK, PlayerPose.Pose.RUN]:
		animation = StringName("carry_" + String(Facing.row_name(facing.dir)))
	if not sprite.sprite_frames.has_animation(animation):
		return
	sprite.offset = PlayerPose.sprite_offset(drawn)
	sprite.rotation = fall_angle()
	sprite.flip_h = PlayerPose.flip_h(drawn, facing.dir, facing.last_side)
	if acts.held != &"" and sprite.sprite_frames.has_animation(acts.held):
		_hold_frame(acts.held, acts.held_frame)
		return
	# se-te-ve-en-el-cuerpo: hands that hold a load or a rope do nothing else, but a blow bends any body, and a blade is
	# always in a hand.
	var free: bool = gesture.now in [BodyGesture.HURT, BodyGesture.SWING] or not (heavy or acts.hands_full)
	var doing: StringName = _gesture_animation() if free else &""
	if water.flails():
		_hold_frame(BodyGesture.animation(BodyGesture.CHEER, Facing.row_name(facing.dir)), water.flail_frame())
		return
	if holds_out() and PlayerPose.shows_water_line(pose):
		# de-mano-a-mano: treading water, one arm goes out over it and back.
		_hold_frame(PlayerPose.animation(PlayerPose.Pose.FLOAT, facing.dir), 0 if hands.offered.reaches() else 1)
		return
	if holds_out() and hands.offered.kneels() and drawn == PlayerPose.Pose.STANDING:
		_hold_frame(PlayerPose.animation(PlayerPose.Pose.CROUCH, facing.dir), 0)
		return
	var firm: bool = braced() and facing.dir in [Facing.Dir.LEFT, Facing.Dir.RIGHT] and not (heavy or acts.hands_full)
	if doing != &"" and not (firm and gesture.now in [BodyGesture.BLINK, BodyGesture.LOOK]):
		_hold_frame(doing, gesture.frame)
		return
	if firm:
		_hold_frame(&"walk_side", BRACED_FRAME)
		sprite.offset.y += BRACED_PX
		return
	var fps: float = PlayerPose.fps(drawn, moving, facing.speed()) if _still_left_s <= 0.0 else 0.0
	if fps <= 0.0:
		_hold_frame(animation, 1 if drawn == PlayerPose.Pose.SITTING and gesture.eyes_shut else PlayerPose.still_frame(pose))
		return
	sprite.speed_scale = fps / maxf(sprite.sprite_frames.get_animation_speed(animation), 0.001)
	if not sprite.is_playing() or sprite.animation != animation:
		sprite.play(animation)


# The island Brush layer's tile at the body's cell, its front rows only, at the cell (not on the
# body, so the bush does not walk with the player), while the body is drawn on land. The cell is
# the layer's own cell under the body's drawn position: `body.cell()` on an island at the origin.
func _draw_bush_front(body: PlayerBody) -> void:
	bush_tile = []
	var was_in: Vector2i = bush_cell
	bush_cell = NO_BUSH
	var brush := _brush_layer(body)
	if brush != null and PlayerPose.shows_body(pose) and not PlayerPose.shows_water_line(pose):
		var cell: Vector2i = brush.local_to_map(brush.to_local(body.global_position + body.drawn_off + acts.captive.apart_px))
		var source: int = brush.get_cell_source_id(cell)
		var atlas_source := brush.tile_set.get_source(source) as TileSetAtlasSource if source >= 0 else null
		# se-te-ve-en-el-cuerpo: a building's floor lies over the bushes that were there: none grows through it.
		if atlas_source != null and not body.terrain.is_indoors(cell):
			var atlas: Vector2i = brush.get_cell_atlas_coords(cell)
			bush_tile = [source, atlas, brush.get_cell_alternative_tile(cell)]
			bush_front.texture = TerrainArt.data().front_sheet(source, atlas_source.texture)
			bush_front.region_rect = Rect2(Vector2(atlas) * TILE_PX + Vector2(0.0, BUSH_FRONT_TOP), Vector2(TILE_PX, BUSH_FRONT_ROWS))
			var top_left: Vector2 = brush.to_global(brush.map_to_local(cell)) - Vector2(TILE_PX, TILE_PX) / 2.0
			bush_front.global_position = top_left + Vector2(0.0, BUSH_FRONT_TOP)
			_fill_bush_front(brush)
			bush_cell = cell
			if cell != was_in and pose in [PlayerPose.Pose.WALK, PlayerPose.Pose.RUN]:
				rustle_s = 0.0
	if bush_cell == NO_BUSH:
		rustle_s = -1.0
	bush_front.visible = not bush_tile.is_empty()


# la-isla-de-nuevo: the bush front is filled as the layer it copies is (wind/brush.gdshader), its leaves
# shake with it, and the wind that goes over the layer goes over it (la-tierra-viva).
func _fill_bush_front(brush: TileMapLayer) -> void:
	var ground := brush.material as ShaderMaterial
	if ground == null:
		return
	var own := bush_front.material as ShaderMaterial
	if own == null or own.shader != ground.shader:
		own = ground.duplicate() as ShaderMaterial
		bush_front.material = own
	own.set_shader_parameter(&"origin", brush.global_position + Vector2(rustle_px(), 0.0))
	LandWindDriver.copy(ground, own)


## el-roce: the bush front's sideways shake now, in whole pixels (0 when still).
func rustle_px() -> float:
	if rustle_s < 0.0:
		return 0.0
	return RUSTLE_STEPS[mini(floori(rustle_s / RUSTLE_STEP_S), RUSTLE_STEPS.size() - 1)]


# el-roce: ages the rustle and shifts the bush front by it.
func _rustle(delta: float) -> void:
	if rustle_s < 0.0:
		return
	bush_front.position.x += rustle_px()
	rustle_s += delta
	if rustle_s >= RUSTLE_STEP_S * RUSTLE_STEPS.size():
		rustle_s = -1.0


# The Brush layer of the island this body is on: the `Terrain` view of a node beside one of the
# body's ancestors (the island sits beside the session in the shell and the tests), found once.
# art-sprite-polish D2: true while the pose is wet (SWIM or FLOAT), the body rides a running crossing
# with a drawn deck or board, and it is north of that deck's or board's top edge within its x span
# widened by the sprite's half-width. Swimmers are drawn SWIM_DROP_PX lower than their feet, so a
# swimmer just north of the top edge would otherwise be drawn over the deck's top rows.
func _north_of_a_deck(body: PlayerBody) -> bool:
	if not water.in_water():
		return false
	var session := CoopSession.of(body)
	if session == null:
		return false
	var reach: float = 0.0
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation):
		reach = sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_size().x / 2.0
	for child: Node in session.get_children():
		var crossing := child as Crossing
		if crossing == null or crossing.finished or not crossing.peers().has(crossing.peer_of(body)):
			continue
		var at: Vector2 = crossing.to_local(body.global_position)
		for deck: Rect2 in CrossingArt.drawn_decks(crossing):
			if at.y < deck.position.y and at.x >= deck.position.x - reach and at.x <= deck.end.x + reach:
				return true
	return false


# el-que-se-agarra: a swimmer on a broken raft's tube, or with an inner tube of their own in hand,
# is drawn in it: its far side behind the body, its near side over the chest. It hides the dashed
# ring the water draws round a plain swimmer.
# la-mano-a-la-vista: not in the one they give away.
func _draw_tube(body: PlayerBody, delta: float) -> void:
	_tube_gone_s = maxf(_tube_gone_s - delta, 0.0)
	var shown: bool = PlayerPose.shows_swim_ring(pose) and on_a_tube(body, not _gives_tube(body))
	tube_back.visible = shown
	tube_front.visible = shown
	if shown:
		swim_ring.visible = false


## la-mano-a-la-vista: what they held out has gone to somebody (TakeFly). If it was the tube they swim in, a guest's bag
## hears of it a moment later, and has it still. Of two one stays, also when the bag has heard before this is drawn.
func let_go_of(item_id: StringName) -> void:
	if item_id == TUBE_ITEM and not multiplayer.is_server() and _tubes_seen <= 1:
		_tube_gone_s = TUBE_GONE_S


# Whether the last tube in the hand of `body` goes to somebody else: held out to them, or already on its way.
func _gives_tube(body: PlayerBody) -> bool:
	var slot: int = ToolVerbs.held_slot(body)
	_tubes_seen = body.inventory.slots[slot].count if slot != ToolVerbs.NO_SLOT and body.inventory.slots[slot].item_id == TUBE_ITEM else 0
	if _tubes_seen != 1:
		_tube_gone_s = 0.0
		return false
	var gift: Giving.Gift = hands.offered.gift
	return _tube_gone_s > 0.0 or (gift != null and gift.to_peer != 0 and gift.item_id == TUBE_ITEM)


## la-ultima-mirada: how far from the place of `body` its figure is drawn, by all that takes it off it: whoever drags it,
## the hull it hangs on, its way over the side and back. What is written over it goes there; the rock of the sea stays out.
## se-ve-al-preso: and whoever leads it, the hull it got out of, and the guard's boat it sits in.
static func off_of(body: PlayerBody) -> Vector2:
	var rider := BoatRider.of(body)
	if rider != null:
		return rider.off()
	var off: Vector2 = DragLook.off_of(body)
	var look := body.get_node_or_null(^"Look") as PlayerLook
	if look == null or look.water == null:
		return off
	return off + look.beside_px + (look.water.lag() if look.water.passage.figure != WaterPassage.Figure.TOTTER else Vector2.ZERO)


## Whether `body` floats on an inner tube: its own (`with_own`), or one of a broken raft's on its crossing.
static func on_a_tube(body: PlayerBody, with_own: bool = true) -> bool:
	var own: ItemData = ToolVerbs.held_item(body) if with_own else null
	if own != null and own.id == TUBE_ITEM:
		return true
	var session := CoopSession.of(body)
	if session == null:
		return false
	for child: Node in session.get_children():
		var crossing := child as Crossing
		if crossing != null and not crossing.finished and crossing.clinging(crossing.peer_of(body)):
			return true
	return false


func _brush_layer(body: PlayerBody) -> TileMapLayer:
	if is_instance_valid(_brush):
		return _brush
	_brush = null
	var at: Node = body.get_parent()
	while at != null and _brush == null:
		for child: Node in at.get_children():
			var view := child as TerrainView
			if view == null:
				view = child.get_node_or_null(^"Terrain") as TerrainView
			if view != null:
				_brush = view.get_node_or_null(^"Brush") as TileMapLayer
				break
		at = at.get_parent()
	return _brush


## body-tells "Death moment": whether the figure is falling now (it went down or died on its feet).
func falling() -> bool:
	return _fall_left_s > 0.0 and PlayerPose.lies(pose)


## Whether the fallen figure is in its still hold (the fall included).
func held_still() -> bool:
	return _still_left_s > 0.0 and PlayerPose.lies(pose)


## The sprite's turn now: 0 upright, a quarter turn toward the last side faced as the fall ends.
func fall_angle() -> float:
	if not falling():
		return 0.0
	var tuning: BodyTellTuning = need_tell.tuning
	var share: float = 1.0 - clampf(_fall_left_s / maxf(tuning.fall_s, 0.001), 0.0, 1.0)
	return _fall_side() * PI / 2.0 * PlayerPose.fall_turn(share)


func _fall_side() -> float:
	return -1.0 if facing.last_side == Facing.Dir.LEFT else 1.0


## se-te-ve-en-el-cuerpo: whether it stands against what carries it: on its feet on dry ground, going nowhere of its own.
func braced() -> bool:
	return stance.carries() and pose == PlayerPose.Pose.STANDING and not facing.moving() and not water.holds()


# A body on its feet that goes down or dies falls, then lies still for the hold. A body first seen
# lying (a late joiner's view, a rejoin), one that goes down in the water and one that is dragged
# do not fall.
func _step_fall(delta: float) -> void:
	var fell: bool = falling()
	_fall_left_s = maxf(_fall_left_s - delta, 0.0)
	if fell and not falling():
		_thud()
	_still_left_s = maxf(_still_left_s - delta, 0.0)
	var lying: bool = PlayerPose.lies(pose)
	if not lying:
		_fall_left_s = 0.0
		_still_left_s = 0.0
	elif _was_upright and pose != PlayerPose.Pose.DRAGGED and need_tell.tuning != null:
		_fall_left_s = need_tell.tuning.fall_s
		_still_left_s = need_tell.tuning.fall_s + need_tell.tuning.hold_s
	_was_upright = PlayerPose.shows_body(pose) and not lying and not PlayerPose.shows_water_line(pose) and not water.holds()


# las-manos-en-la-obra D12: the falling body meets the ground: its dust opens round it.
func _thud() -> void:
	var body := get_parent() as PlayerBody
	if PlayerPose.lies(pose) and body.get_parent() is Node2D:
		PropPop.thud(body.get_parent() as Node2D, body.position + body.drawn_off + Vector2(0.0, 2.0), GroundDust.colours(body.terrain.terrain_at(body.cell())))


# body-tells "Meter idles": the worst need shows only on a body that stands, and on no sleeper in a bed, who is
# not drawn (la-cama D7).
func _step_need(body: PlayerBody, meters: SurvivalMeters, delta: float) -> void:
	need = NeedTell.Need.NONE
	if need_tell.tuning == null:
		return
	if pose == PlayerPose.Pose.STANDING and meters != null and body.rest_state != PlayerBody.REST_BED:
		need = need_tell.observe(meters, delta)
	else:
		need_tell.reset()


## The body's hurt blink (a hit starts it again).
func hurt_blink() -> HurtBlink:
	return _blink


# A hit on this peer's copy of the body starts the blink; the frame is drawn, then the blink moves on.
func _draw_hurt(meters: SurvivalMeters, delta: float) -> void:
	if meters != null and MeterWatch.sort_health(_health_watch, meters, delta) == MeterWatch.Change.HIT:
		_blink.start()
		bounce.kick(bounce.tuning.hit_kick)
		gesture.play(BodyGesture.HURT)
	var hides: bool = _blink.hidden(HurtCues.reduce_flashes)
	# se-te-ve-en-el-cuerpo: a swing is not seen to come from nobody: its body turns white where it would go.
	var swings: bool = _swing_left_s > 0.0 or gesture.now == BodyGesture.SWING
	_swing_left_s = maxf(_swing_left_s - delta, 0.0)
	# What it holds goes and comes with it; a line in the water stays there.
	hands.visible = not hides or swings or hands.fishing.kind != FishingLook.Kind.NONE
	if _material != null:
		var reduce: bool = HurtCues.reduce_flashes
		_material.set_shader_parameter(&"hurt_white", _blink.white(reduce) or (hides and swings))
		# A body that falls or lies is never hidden: the fall is the thing to see (las-manos-en-la-obra D12).
		_material.set_shader_parameter(&"hurt_hidden", hides and not swings and not PlayerPose.lies(pose))
		_material.set_shader_parameter(&"hurt_tint", _tuning.tint_color if _blink.tinted(reduce) else Color(0.0, 0.0, 0.0, 0.0))
	_blink.advance(delta)


## la-gente-se-mueve: the way the body is drawn facing, for a swing that hit nothing.
func facing_way() -> Vector2:
	return _dir_vector(facing.dir)


# la-polvareda: the drawn facing as a unit vector, so the dust lands behind the run.
static func _dir_vector(dir: Facing.Dir) -> Vector2:
	match dir:
		Facing.Dir.UP:
			return Vector2.UP
		Facing.Dir.LEFT:
			return Vector2.LEFT
		Facing.Dir.RIGHT:
			return Vector2.RIGHT
	return Vector2.DOWN


## el-rebote: the body took something from the ground (TakeFly calls this as the item reaches the
## hands): a dip. se-te-ve-en-el-cuerpo: `toward` where it came from, which the body turns to.
func bounce_take(toward: Vector2 = Vector2.ZERO) -> void:
	bounce.kick(bounce.tuning.take_kick)
	gesture.play(BodyGesture.TAKE, toward.normalized() * FACE_PX * 2.0)


## se-te-ve-en-el-cuerpo: something is on its way to its hands from `toward`: a body that stands looks there.
func look_for(toward: Vector2) -> void:
	if toward.length() >= FACE_PX and not facing.moving() and gesture.now not in [BodyGesture.SWING, BodyGesture.HURT]:
		facing.turn(toward)


## la-mano-a-la-vista: a cup thrown to them is in their hand in `seconds`: they take it, and drink then and not before.
func sip_comes(seconds: float) -> void:
	_sip_in_s = seconds + BodyGesture.ONCE_S[BodyGesture.TAKE]


# They lift it to the mouth. la-mano-a-la-vista: a hand that holds something out lifts nothing, or what it holds would be gone.
func _drink() -> void:
	bounce.kick(bounce.tuning.use_kick)
	if hands.offered.gift == null:
		gesture.play(BodyGesture.USE)


## el-rebote: a tick of work landed on what the body works (WorkFx calls this): a beat.
func bounce_work() -> void:
	bounce.kick(bounce.tuning.work_kick)
	gesture.strike()


## el-rebote: the body swung (SwingArc calls this as it appears): a lunge; la-gente-se-mueve: `toward` what it
## swung at. se-te-ve-en-el-cuerpo: aimed well past FACE_PX, for a direction's length is a hair under 1 as often as
## not, and then the body threw over its shoulder.
func bounce_swing(toward: Vector2 = Vector2.ZERO) -> void:
	bounce.kick(bounce.tuning.swing_kick)
	gesture.shake_off()
	gesture.play(BodyGesture.SWING, toward.normalized() * FACE_PX * 2.0)
	_swing_left_s = BodyGesture.ONCE_S[BodyGesture.SWING]


## se-te-ve-en-el-cuerpo: whether the body can still be seen to hold what it swings (SwingArc asks): not once a blow
## has bent it, it goes down, or the water closed over it.
func holds_swing() -> bool:
	return gesture.now != BodyGesture.HURT and PlayerPose.shows_body(pose) and not PlayerPose.lies(pose)


## se-te-ve-en-el-cuerpo: whether it holds something out to somebody now (OfferLook): on its feet or crouched, and still.
## de-mano-a-mano: or in the water with its head out; and while it takes what comes the other way.
## la-mano-a-la-vista: with no energy left it does so from where it crawls.
func holds_out() -> bool:
	if hands.offered.gift == null or facing.moving():
		return false
	if PlayerPose.shows_water_line(pose):
		return water.passage.figure == WaterPassage.Figure.POSE
	return pose in [PlayerPose.Pose.CROUCH, PlayerPose.Pose.CRAWL] or (pose == PlayerPose.Pose.STANDING and gesture.now in [BodyGesture.WORK, BodyGesture.TAKE])


## las-manos-en-la-obra: how much lower than on a standing body the hands are drawn, in px: a crouched one's,
## a swimmer's, a wader's.
func hands_drop() -> float:
	if PlayerPose.shows_water_line(pose):
		return PlayerPose.SWIM_DROP_PX - 2.0
	if water != null and water.passage.wading():
		# del-agua-a-la-balsa: on its feet in the shallows, as deep as the figure stands.
		return float(mini(water.passage.sink_px(), int(PlayerPose.SWIM_DROP_PX) - 2))
	return 3.0 if pose in [PlayerPose.Pose.CROUCH, PlayerPose.Pose.CRAWL] else 0.0


## la-gente-se-mueve: the body throws its arms up (a landing, a win).
func cheer() -> void:
	gesture.play(BodyGesture.CHEER)


## el-rebote: whether the pose takes squash and stretch: a figure on its feet (standing, walking,
## running, crouched), never falling, lying, swimming or under water.
func bounces() -> bool:
	if falling() or water.holds():
		return false
	return pose in [PlayerPose.Pose.STANDING, PlayerPose.Pose.WALK, PlayerPose.Pose.RUN, PlayerPose.Pose.CROUCH]


# el-rebote: kicks the spring on setting off, stopping and a use (thirst or hunger jumping up at
# once: a drink or a meal), moves it on and scales the sprite about its feet line.
func _draw_bounce(meters: SurvivalMeters, delta: float) -> void:
	var moving: bool = facing.moving()
	_sip_in_s = maxf(_sip_in_s - delta, 0.0)
	if not bounces():
		bounce.reset()
		_sip_waits = false
		_was_moving = moving
		sprite.scale = Vector2.ONE
		# The figure comes off its feet as it falls, or its head would land a step away from where it then lies.
		sprite.position = PlayerPose.fall_slide(absf(sprite.rotation) / (PI / 2.0), _fall_side())
		return
	if moving and not _was_moving:
		bounce.kick(bounce.tuning.start_kick)
	elif _was_moving and not moving:
		bounce.kick(bounce.tuning.stop_kick)
	_was_moving = moving
	if meters != null:
		var used: bool = (_last_thirst >= 0.0 and meters.thirst - _last_thirst >= USE_JUMP) or (_last_hunger >= 0.0 and meters.hunger - _last_hunger >= USE_JUMP)
		if (used or _sip_waits) and not meters.dead:
			_sip_waits = _sip_in_s > 0.0
			if not _sip_waits:
				_drink()
		_last_thirst = meters.thirst
		_last_hunger = meters.hunger
	bounce.step(delta, pose == PlayerPose.Pose.STANDING and not moving)
	var drawn: Vector2 = bounce.scale(FIGURE_PX)
	sprite.scale = drawn
	# Pivot on the feet line, FEET_PX under the body's origin, so the feet never leave the ground.
	sprite.position = Vector2(0.0, roundf(FEET_PX * (1.0 - drawn.y)) - bounce.hop_px())


func _show_swim_ring(shown: bool) -> void:
	swim_ring.visible = shown
	if shown and not swim_ring.is_playing():
		swim_ring.play(SWIM_RING_ANIMATION)
	elif not shown and swim_ring.is_playing():
		swim_ring.stop()


func _show_ripple(shown: bool) -> void:
	ripple.visible = shown
	if shown and not ripple.is_playing():
		ripple.play(RIPPLE_ANIMATION)
	elif not shown and ripple.is_playing():
		ripple.stop()
