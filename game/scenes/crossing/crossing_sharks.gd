class_name CrossingSharks
extends Node2D
## del-agua-a-la-balsa (art-pass "A shark's pass is seen"): the sharks of a crossing's passes, drawn on every
## peer from what it has: the plan, the clock, the fins' places, who is in the water, the vessel. Each pass is a
## SharkPass; this node gives it its pictures (the reef shark's frames, or the tiger's for her pass) through one
## sprite, its foam and splashes, and hides the look of the creature that stands for it, which goes on moving,
## striking and leaving as the rules have it. One who comes in the middle of a pass finds it where it is; a pass
## already gone over to its strike on a swimmer is left to that creature's own look, and so is one whose shark was
## killed. Drawing only. `Sharks` in crossing.tscn, over the sea and under the decks.

## A shark comes up beside the vessel, or comes up again. For sound, as the rest: `at` is a place in the session.
signal surfaced(at: Vector2)
## It rushes.
signal lunged(at: Vector2)
## Its jaws close on the hull (`swimmer` false) or on somebody in the water.
signal bit(at: Vector2, swimmer: bool)
## A rider sent it off.
signal fled(at: Vector2)

const WATERLINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")
const TIGER_ID: StringName = &"el_tigre"
const BITE: StringName = &"strike"
## Frames a second it swims at, and at which its tail beats as it rushes or flees.
const SWIM_FPS: float = 5.0
const RUSH_FPS: float = 10.0
## Seconds between two marks it leaves on the water.
const FOAM_EVERY_S: float = 0.3
## The alpha of a body that far under, in steps.
const DEPTHS: Array[Vector2] = [Vector2(0.3, 1.0), Vector2(0.6, 0.75), Vector2(0.8, 0.5), Vector2(1.0, 0.25)]
## A clock that jumps farther than this in a frame is one just received.
const JUMP_S: float = 0.6
## The creature that stands for a pass is this near its place while it waits.
const NEAR_PX: float = 28.0
## A row of boards: how long the shark takes from the board it went round to the one the strike took.
const OVER_S: float = 0.14


## One pass on this player's screen.
class Shown:
	extends RefCounted
	var pass_look: SharkPass = null
	var data: CreatureData = null
	var entry: CreatureArtEntry = null
	var size: FishSize = null
	var sprite: AnimatedSprite2D = null
	var turn: SideTurn = SideTurn.new()
	var creature: Creature = null
	var edge: Vector2 = Vector2.ZERO
	var side: float = 1.0
	var from_s: float = 0.0
	var last_t: float = -INF
	var part: SharkPass.Part = SharkPass.Part.GONE
	var clock_s: float = 0.0
	var foam_s: float = 0.0
	## Its shark was killed: nothing of it is drawn any more.
	var felled: bool = false
	## The small shark that stood for the tiger was killed before her strike: she has had enough, and goes.
	var driven: bool = false
	## Whether it is known which hull the strike took (a row of boards learns it from the strike itself).
	var seated: bool = false


@export var art: CreatureArt

var marks: SeaMarks = null
# Beat index -> its pass.
var _shown: Dictionary[int, Shown] = {}
var _last_s: float = NAN
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	# la-misma-suerte: drawn only, and still its dice are seeded, each by itself.
	_rng.seed = get_instance_id()
	add_to_group(&"art_view")
	# After the creatures' looks, which it hides.
	process_priority = 3


func _ready() -> void:
	marks = SeaMarks.new(null, true)
	marks.name = &"Marks"
	add_child(marks)


func _process(delta: float) -> void:
	step(delta)


## The sharks of `crossing`, or null (a crossing built without its looks).
static func of(crossing: Crossing) -> CrossingSharks:
	return crossing.get_node_or_null(^"Sharks") as CrossingSharks if crossing != null else null


## cuando-toca-el-agua: whether `creature` only stands for a pass drawn here: what the pass does is told by these signals,
## and the creature's own look, which is hidden, tells the same.
static func stands_in(session: CoopSession, creature: Creature) -> bool:
	for crossing: Crossing in Crossing.under_way(session):
		var sharks: CrossingSharks = of(crossing)
		if sharks != null and sharks._is_taken(creature):
			return true
	return false


## The pass of beat `index` as it is drawn now, or null.
func shown(index: int) -> Shown:
	return _shown.get(index) as Shown


## The box round what is drawn of the pass of beat `index` now, in session coordinates (no area: nothing).
func drawn_box(index: int) -> Rect2:
	var pass_shown := shown(index)
	if pass_shown == null or pass_shown.sprite == null or not pass_shown.sprite.visible:
		return Rect2()
	var sprite: AnimatedSprite2D = pass_shown.sprite
	var picture: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var used: Rect2i = picture.get_image().get_used_rect()
	var x: float = picture.get_size().x - used.end.x if sprite.flip_h else float(used.position.x)
	return Rect2(sprite.global_position - picture.get_size() / 2.0 + Vector2(x, used.position.y), Vector2(used.size))


## One frame: every pass whose fin has been seen.
func step(delta: float) -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null or crossing.plan == null or marks == null:
		return
	var now: float = crossing.elapsed_s
	var runs_on: bool = not is_nan(_last_s) and now >= _last_s and now - _last_s <= JUMP_S
	marks.drift = Vector2(0.0, crossing.tuning.scroll_tiles_per_s * Crossing.TILE_PX * crossing.route.speed_multiplier)
	for index: int in crossing.fins:
		var beat := crossing.plan.beat_at(index)
		if beat == null:
			continue
		var t: float = now - beat.time_s
		if not _shown.has(index) and not crossing.shooed.has(index) and _can_meet(crossing, index, t, runs_on):
			_shown[index] = _meet(crossing, index, beat, t, runs_on)
		var pass_shown := shown(index)
		if pass_shown != null and pass_shown.sprite != null:
			_step_pass(crossing, index, pass_shown, t, delta)
	_last_s = now
	marks.step(delta)


# Whether the pass of beat `index` can be drawn from here on: from its warning, or, by one whose clock was just set
# (who comes in the middle of it), as far as it has come, unless it has struck a swimmer this peer cannot know of.
func _can_meet(crossing: Crossing, index: int, t: float, runs_on: bool) -> bool:
	if t < 0.0:
		return not runs_on or t < SharkPass.BACK_FROM
	return not runs_on and t < SharkPass.END and _rules_shark(crossing, crossing.fins[index]) != null


# A fin just seen: its shark, its side of the hull and the room it has there.
func _meet(crossing: Crossing, index: int, beat: CrossingBeat, t: float, runs_on: bool) -> Shown:
	var made := Shown.new()
	made.data = GameState.content.get_entry(&"creatures", TIGER_ID if crossing.is_boss_pass(index) else CreatureThreats.SHARK_ID) as CreatureData
	if made.data == null or made.data.sprite_frames == null or art == null:
		return made
	made.entry = art.entry(made.data.id)
	made.size = FishSize.of(made.data, made.entry)
	var spot: Vector2 = crossing.fins[index]
	made.side = 1.0 if beat.side() == CrossingBeat.Side.EAST else -1.0
	made.edge = spot - Vector2(made.side * Crossing.TILE_PX, 0.0)
	made.seated = not crossing.is_board_route()
	var lead: float = -crossing.tuning.shark_lead_s - (crossing.tuning.vigia_lead_s if crossing.warned_early(index) else 0.0)
	var from_s: float = maxf(lead, -beat.time_s)
	if runs_on and t > from_s + JUMP_S:
		# Warned later than its time (the blood of a fish called it).
		from_s = t
	made.from_s = from_s
	made.pass_look = _pass_at(crossing, made)
	made.sprite = _make_sprite(made)
	return made


# The pass of `made` at the side of its hull as it is drawn: a picture reaches past the deck the rules know, whose edge
# is `made.edge`, and jaws at that one would close inside the planks.
static func _pass_at(crossing: Crossing, made: Shown) -> SharkPass:
	var deck: Rect2 = crossing.deck_rect()
	var past: float = 0.0 if crossing.is_board_route() else (CrossingArt.drawn_hull(crossing, deck).size.x - deck.size.x) / 2.0
	var edge: Vector2 = made.edge + Vector2(made.side * past, 0.0)
	return SharkPass.new(made.size, edge, made.side, _room(crossing, edge, made.side), made.from_s)


# The open water from the hull's edge at `edge` out to its `side`, up to the next hull or the end of the sea.
static func _room(crossing: Crossing, edge: Vector2, side: float) -> float:
	var room: float = crossing.sea_rect().end.x - edge.x if side > 0.0 else edge.x - crossing.sea_rect().position.x
	for deck: Rect2 in CrossingArt.drawn_decks(crossing):
		var gap: float = deck.position.x - edge.x if side > 0.0 else edge.x - deck.end.x
		if gap > 0.0:
			room = minf(room, gap)
	return room


func _make_sprite(made: Shown) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = made.data.sprite_frames
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.visible = false
	var water := ShaderMaterial.new()
	water.shader = WATERLINE_SHADER
	# How much of a body shows through the water, where the art says so.
	var through: Variant = made.entry.get(&"under_water")
	if through != null:
		water.set_shader_parameter(&"under_water", through)
	sprite.material = water
	add_child(sprite)
	return sprite


func _step_pass(crossing: Crossing, index: int, pass_shown: Shown, t: float, delta: float) -> void:
	var look: SharkPass = pass_shown.pass_look
	if pass_shown.felled:
		# What comes back for the strike shows with its own look.
		pass_shown.sprite.visible = false
		return
	if look.over(t) or crossing.finished:
		if pass_shown.sprite.visible:
			pass_shown.sprite.visible = false
		_hide_creature(crossing, index, pass_shown, t)
		return
	if (crossing.shooed.has(index) or pass_shown.driven) and not look.fleeing():
		look.flee(t)
		fled.emit(look.at)
		marks.throws.splash(look.at, true)
		marks.crown(look.at, 6, pass_shown.side * 20.0, _rng)
	if t < 0.0 and not look.fleeing():
		_choose(crossing, pass_shown, t)
	elif not pass_shown.seated and not look.fleeing():
		look = _seat(crossing, pass_shown, t)
	look.look(t)
	_draw_shark(pass_shown, t, delta)
	_tell(crossing, pass_shown, t)
	_leave_foam(pass_shown, delta)
	_hide_creature(crossing, index, pass_shown, t)
	pass_shown.last_t = maxf(pass_shown.last_t, t)


# Before the strike: the swimmer it would take, by the rule's own order and conditions, or the hull if it floats.
func _choose(crossing: Crossing, pass_shown: Shown, t: float) -> void:
	var shark := GameState.content.get_entry(&"creatures", CreatureThreats.SHARK_ID) as CreatureData
	var prey := Vector2.INF
	var side: float = pass_shown.side
	for peer: int in crossing.peers():
		var body := crossing.body_of(peer)
		if body != null and crossing.rider_state(peer) == Crossing.Rider.IN_WATER and PatrolCircleStrike.qualifies(body, shark):
			prey = body.global_position + CrossingRide.beside(crossing, peer, body.global_position) + Vector2(0.0, PlayerLook.FEET_PX)
			var off: float = body.global_position.x - crossing.deck_rect_of(peer).get_center().x
			side = signf(off) if absf(off) > 1.0 else pass_shown.side
			break
	pass_shown.pass_look.choose(t, prey, side, prey != Vector2.INF or _afloat_at(crossing, pass_shown.edge))


# Whether a hull still floats with its side at `edge`: the board it goes round can go down while another floats.
static func _afloat_at(crossing: Crossing, edge: Vector2) -> bool:
	for deck: Rect2 in CrossingArt.drawn_decks(crossing):
		if not crossing.is_board_route() or _has_side_at(deck, edge):
			return true
	return false


static func _has_side_at(deck: Rect2, edge: Vector2) -> bool:
	return minf(absf(deck.position.x - edge.x), absf(deck.end.x - edge.x)) < Crossing.TILE_PX * 0.25


# A row of boards: a rock on the way can have moved the turn on, and then the strike took another board than the one
# the fin was warned at. The rules put their shark beside the one it took, with its windup gone; until that is here
# (a client hears it a moment later) no jaws close.
func _seat(crossing: Crossing, pass_shown: Shown, t: float) -> SharkPass:
	var look: SharkPass = pass_shown.pass_look
	if look.hunting() or t > SharkPass.BITE_HOLD_S:
		pass_shown.seated = true
		return look
	if not is_instance_valid(pass_shown.creature) or pass_shown.creature.windup > 0.0:
		return look
	pass_shown.seated = true
	var edge: Vector2 = pass_shown.creature.position - Vector2(pass_shown.side * Crossing.TILE_PX, 0.0)
	# Afloat or not: the strike itself may have sunk it.
	var struck: bool = crossing.boards.keys().any(func(peer: int) -> bool: return _has_side_at(crossing.deck_rect_of(peer), edge))
	if not struck or absf(edge.x - pass_shown.edge.x) < Crossing.TILE_PX * 0.25:
		return look
	look.look(t)
	var was: Vector2 = look.at
	var deep: float = look.depth
	pass_shown.edge = edge
	pass_shown.pass_look = _pass_at(crossing, pass_shown)
	pass_shown.pass_look.slip_from(was, deep, t, OVER_S)
	return pass_shown.pass_look


func _draw_shark(pass_shown: Shown, t: float, delta: float) -> void:
	var look: SharkPass = pass_shown.pass_look
	var sprite: AnimatedSprite2D = pass_shown.sprite
	var frames: SpriteFrames = sprite.sprite_frames
	pass_shown.clock_s += delta
	var names: PackedStringArray = frames.get_animation_names()
	var facing: Vector2 = pass_shown.turn.step(look.heading, SideTurn.has_views(names, &"circle"), delta)
	if look.bite >= 0 and names.has(String(BITE)):
		facing = look.heading
		sprite.animation = BITE
		sprite.frame = mini(look.bite, frames.get_frame_count(BITE) - 1)
	else:
		var animation: StringName = CreatureAnim.pick(names, &"circle", facing, true)
		if animation == &"":
			sprite.visible = false
			return
		var fps: float = RUSH_FPS if look.part == SharkPass.Part.FLEEING or look.part == SharkPass.Part.DRAWING_BACK else SWIM_FPS
		sprite.animation = animation
		sprite.frame = floori(pass_shown.clock_s * fps) % frames.get_frame_count(animation)
	sprite.flip_h = CreatureAnim.flipped(sprite.animation, facing)
	sprite.visible = look.depth < 1.0
	# The fin rises through its windup, as the rules' own does, and all of it goes down as it dives.
	var warn_s: float = maxf(pass_shown.data.windup_s, 0.01)
	var warns: bool = look.strikes and t < 0.0 and t > -warn_s and not look.fleeing()
	var low: float = roundf(look.depth * (pass_shown.size.over_px + 2.0)) - (roundf(3.0 * (1.0 + t / warn_s)) if warns and look.bite < 0 else 0.0)
	var height: float = frames.get_frame_texture(sprite.animation, sprite.frame).get_size().y
	# Its place is where its body is on the water: the water line of its picture stands there.
	sprite.position = (look.at + Vector2(0.0, low - pass_shown.entry.water_line_px + height / 2.0)).round() - global_position
	(sprite.material as ShaderMaterial).set_shader_parameter(&"water_line_y", pass_shown.entry.water_line_px - height / 2.0 - low)
	var blinks: bool = warns and 1.0 + t / warn_s >= CreatureTell.BLINK_FROM and (HurtCues.reduce_flashes or fmod(pass_shown.clock_s, CreatureTell.BLINK_S * 2.0) < CreatureTell.BLINK_S)
	sprite.modulate = Color(CreatureTell.BLINK_TINT if blinks else Color.WHITE, _alpha(look.depth))
	if is_instance_valid(pass_shown.creature):
		# A blow that lands on the rules' shark lights up the one that is seen (HitFlash).
		sprite.modulate *= pass_shown.creature.modulate


static func _alpha(depth: float) -> float:
	for row: Vector2 in DEPTHS:
		if depth < row.x:
			return row.y
	return 0.0


# What is heard, and the water thrown up, as each part of the pass begins.
func _tell(crossing: Crossing, pass_shown: Shown, t: float) -> void:
	var look: SharkPass = pass_shown.pass_look
	if t <= pass_shown.last_t or (look.part == SharkPass.Part.BITING and not pass_shown.seated):
		# Told already, by a clock since set back a little; or it is not known yet whom it bites.
		return
	var was: SharkPass.Part = pass_shown.part
	pass_shown.part = look.part
	if look.part == was or t - pass_shown.last_t > JUMP_S:
		return
	match look.part:
		SharkPass.Part.CIRCLING, SharkPass.Part.AGAIN:
			if was == SharkPass.Part.COMING or was == SharkPass.Part.AWAY:
				marks.ring(look.at)
				surfaced.emit(look.at)
		SharkPass.Part.RUSHING:
			marks.foam(look.at)
			if look.hunting():
				marks.ring(look.at)
			lunged.emit(look.at)
		SharkPass.Part.BITING:
			var on: Vector2 = look.prey if look.hunting() else pass_shown.edge
			var side: float = look.prey_side if look.hunting() else pass_shown.side
			var hits := CrossingHits.of(crossing)
			var throws: SeaThrows = marks.throws if look.hunting() or hits == null else hits.throws
			throws.splash(on + Vector2(side * 4.0, 3.0), false, 0.0, side < 0.0)
			marks.crown(on + Vector2(side * 6.0, 2.0), 7, side * 14.0, _rng)
			marks.foam(on + Vector2(side * 12.0, 4.0))
			bit.emit(on, look.hunting())


# The water it parts: loose foam at its back while it shows, a ring over it while it is under.
func _leave_foam(pass_shown: Shown, delta: float) -> void:
	var look: SharkPass = pass_shown.pass_look
	pass_shown.foam_s -= delta
	if pass_shown.foam_s > 0.0 or look.part == SharkPass.Part.GONE:
		return
	pass_shown.foam_s = FOAM_EVERY_S * (0.5 if look.part == SharkPass.Part.FLEEING or look.part == SharkPass.Part.RUSHING else 1.0)
	if look.depth >= 0.8:
		marks.ring(look.at, 0.0, 2)
	else:
		var back: Vector2 = -look.heading.normalized() * (pass_shown.size.tail_px if absf(look.heading.x) >= absf(look.heading.y) else pass_shown.size.half_wide_px)
		marks.foam(look.at + back.round())


# The creature the rules keep for this pass has its own look put out, while this one stands for it.
func _hide_creature(crossing: Crossing, index: int, pass_shown: Shown, t: float) -> void:
	if not is_instance_valid(pass_shown.creature):
		pass_shown.creature = null
		# One sent off has none any more, and must not take the next one's.
		if t > SharkPass.END or pass_shown.pass_look.fleeing():
			return
		pass_shown.creature = _rules_shark(crossing, crossing.fins[index] if t < 0.0 or not pass_shown.pass_look.hunting() else pass_shown.pass_look.prey)
		if pass_shown.creature != null:
			_heed(crossing, index, pass_shown)
	if pass_shown.creature == null:
		return
	for part: NodePath in [^"Look", ^"Tell", ^"Mood"]:
		var drawn := pass_shown.creature.get_node_or_null(part) as CanvasItem
		if drawn != null:
			drawn.visible = false
	# What marks that animal (the bar of the notes taken on it) goes with the drawing.
	var look := pass_shown.creature.get_node_or_null(^"Look") as CreatureLook
	if look != null:
		look.stands_in = pass_shown.sprite
	if look != null and pass_shown.pass_look.part != SharkPass.Part.GONE:
		look.motion.offset = pass_shown.pass_look.at - pass_shown.creature.global_position
		# And what is left of it if it is killed lies where it was seen.
		look.position = look.motion.offset


# The shark of the rules that waits near `near` and stands for no pass yet, or null.
func _rules_shark(crossing: Crossing, near: Vector2) -> Creature:
	var session := crossing.session()
	if session == null:
		return null
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and creature.data != null and creature.data.id == CreatureThreats.SHARK_ID and not _is_taken(creature) and creature.position.distance_to(near) <= NEAR_PX:
			return creature
	return null


# Its shark killed, a pass is over: the rules bring nothing more, and it is drawn no more. The tiger is not dead by that:
# the small shark that stood for her leaves nothing on the water, and she turns and goes as one that was sent off. If she
# has struck by then, she goes the way she goes.
func _heed(crossing: Crossing, index: int, pass_shown: Shown) -> void:
	var look := pass_shown.creature.get_node_or_null(^"Look") as CreatureLook
	if look == null:
		return
	if crossing.is_boss_pass(index):
		look.felled.connect(func() -> void:
			_clear_fallen(crossing)
			pass_shown.driven = pass_shown.last_t < 0.0)
	else:
		look.felled.connect(func() -> void: pass_shown.felled = true)


func _clear_fallen(crossing: Crossing) -> void:
	var session := crossing.session()
	var last: Node = session.entities.get_child(-1) if session != null and session.entities.get_child_count() > 0 else null
	if last is FallenLook:
		(last as FallenLook).visible = false


func _is_taken(creature: Creature) -> bool:
	for index: int in _shown:
		if _shown[index].creature == creature:
			return true
	return false
