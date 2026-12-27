class_name CreatureTell
extends Node2D
## creature-tells ("Drawn windups", "Se cansan y se van"): the `Tell` child of creature.tscn, in
## `art_view`, on every peer. It reads its creature's synced `windup` and `state_id` and draws:
## - the windup before a hit, timed by the host. A creature whose own body gives the warning
##   (CreatureArtEntry.tell BODY, los-bichos-vivos) has only a small mark over its head, yellow then red,
##   from its entry's `mark_from`; for any other, a land creature raises two claws that redden and
##   blink just before the bite, and a water creature's fin rises, then dips as it lunges;
## - the give-up tell while the creature's state is `give_up`: three dots over it, one after the
##   other across the data's `give_up_s`, with the data's give-up sound once as it starts (only for a
##   creature on this peer's screen).
## It tints the look's sprite for both and writes nothing else: never the creature.
## CreatureRig processes no frames, so tests drive `step` themselves.

const GIVE_UP_STATE: StringName = &"give_up"
## It sorts just south of its creature, so it draws over the creature's look.
const SORT_PX: float = 1.0
## The tell's height over the creature's feet.
const HEAD_Y: float = -13.0
const CLAW_REACH_PX: float = 6.0
const CLAW_SPREAD_PX: float = 5.0
const FIN_MAX_PX: float = 9.0
## The last part of a windup blinks, and a fin dips through it.
const BLINK_FROM: float = 0.7
const BLINK_S: float = 0.08
const DOT_GAP_PX: float = 5.0
## que-se-vea-de-lejos: what is lit of a mark, a claw or a dot is two pixels wide: one is lost across a room.
const MARK_SIZE: Vector2 = Vector2(4.0, 10.0)
## A line that warns, and its outline under it.
const STROKE_PX: float = 2.0
const STROKE_LINE_PX: float = 4.0
const DOT_SIZE: Vector2 = Vector2(4.0, 4.0)
const OUTLINE: Color = Color(0.13333334, 0.1254902, 0.20392157)
const CALM: Color = Color(0.98431373, 0.94901961, 0.21176471)
const DANGER: Color = Color(0.85098039, 0.14117648, 0.14117648)
const BLINK: Color = Color(1.0, 1.0, 1.0)
const FIN: Color = Color(0.24705882, 0.24705882, 0.45490196)
const DOT: Color = Color(0.79607843, 0.85882353, 0.98823529)
## The look's sprite while it gives up, and at the blink of a windup.
const GIVE_UP_TINT: Color = Color(0.8, 0.8, 0.85)
const BLINK_TINT: Color = Color(1.0, 0.7, 0.7)
## A give-up sound is heard for a creature this near this peer's player (half the 640x360 view).
const HEAR_PX: Vector2 = Vector2(320.0, 180.0)

## What is drawn now: the windup (0 none, 1 the hit lands), whether it shows the give-up tell and
## how far through it is (0 to 1).
var windup_shown: float = 0.0
var giving_up: bool = false
var give_up_t: float = 0.0
## How many give-up tells have begun, and how many of them were heard here.
var give_ups: int = 0
var sounds_played: int = 0
## True when the windup is drawn as a fin (a creature that never walks on land).
var fin: bool = false
## True when the creature's own body gives the warning, and whether its mark shows now.
var by_body: bool = false
var marked: bool = false

var _head := Vector2(0.0, HEAD_Y)
var _clock_s: float = 0.0
var _give_up_s: float = 0.0
# Whether the last step had something to draw.
var _shown: bool = false
# The state last read, of which brain, and whether it is the giving up.
var _read_brain: CreatureBrain = null
var _read_state: int = -1
var _read_gives_up: bool = false


func _ready() -> void:
	process_priority = 2
	position = Vector2(0.0, SORT_PX)


func _process(delta: float) -> void:
	step(delta)


## Reads the creature as it is now, `delta` seconds after the last step, and redraws.
func step(delta: float) -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
		return
	_clock_s += delta
	fin = not creature.data.domains.has(CreatureData.Domain.LAND) and not creature.data.domains.has(CreatureData.Domain.AIR)
	var entry: CreatureArtEntry = _entry_of(creature)
	windup_shown = shown_of(creature, entry)
	_read_body(creature, entry)
	var now: bool = _is_giving_up(creature)
	if now and not giving_up:
		give_ups += 1
		_give_up_s = 0.0
		_play(creature)
	elif now:
		_give_up_s += delta
	giving_up = now
	var length_s: float = creature.data.give_up_s
	give_up_t = clampf(_give_up_s / length_s, 0.0, 1.0) if now and length_s > 0.0 else (1.0 if now else 0.0)
	_tint(creature)
	# noche-con-cuatro: with nothing to draw, now or just before, there is nothing to draw again.
	var shows: bool = windup_shown > 0.0 or giving_up
	if shows or _shown:
		queue_redraw()
	_shown = shows


# noche-con-cuatro: `state_of` is GIVE_UP_STATE, asked again only when the state is another one: it makes a
# list and two strings each time.
func _is_giving_up(creature: Creature) -> bool:
	if creature.brain != _read_brain or creature.state_id != _read_state:
		_read_brain = creature.brain
		_read_state = creature.state_id
		_read_gives_up = state_of(creature) == GIVE_UP_STATE
	return _read_gives_up


## lo-esquivaste: how much of a windup is drawn. At 1 the strike is on its way: it is drawn as let go of,
## though the host may hold its harm for the line of a friend it strikes at (CreatureWorld.line_wait_s), so
## that whoever was out of reach when they saw it strike is not hurt. Two have let go of nothing yet and are held
## at the end of their warning: one that runs in to bite (`entry`'s `bite_states`), until it runs, and a bird
## that has watched long enough to take the fish on a line, until it dives.
static func shown_of(creature: Creature, entry: CreatureArtEntry = null) -> float:
	if creature.windup < 1.0:
		return maxf(creature.windup, 0.0)
	var runs_in: bool = entry != null and not entry.bite_states.is_empty()
	return 1.0 if runs_in or creature.data.behavior == CreatureData.Behavior.CATCH_THIEF else 0.0


## The creature's synced state as its brain names it, in lower case.
static func state_of(creature: Creature) -> StringName:
	if creature.brain == null:
		return &""
	return _lower_name(creature.brain, creature.state_id)


## lo-esquivaste: the state it is drawn in: past a strike it has let go of (CreatureBrain.shown_state).
static func shown_state_of(creature: Creature) -> StringName:
	if creature.brain == null:
		return &""
	return _lower_name(creature.brain, creature.brain.shown_state(creature.state_id, creature.windup))


static func _lower_name(brain: CreatureBrain, state_id: int) -> StringName:
	var names: Array[StringName] = brain.names()
	return StringName(String(names[state_id]).to_lower()) if state_id >= 0 and state_id < names.size() else &""


## True in the blinking end of a windup, on the frames that blink.
func blinking() -> bool:
	return windup_shown >= BLINK_FROM and (HurtCues.reduce_flashes or fmod(_clock_s, BLINK_S * 2.0) < BLINK_S)


## How many of the give-up tell's three dots show now.
func dots() -> int:
	if not giving_up:
		return 0
	return clampi(int(give_up_t * 3.0) + 1, 1, 3)


## How high the fin stands now, in pixels: it rises through the windup and dips at its end.
func fin_height() -> float:
	return FIN_MAX_PX * rise_share(windup_shown)


## How much of its rise a fin (or a back, los-bichos-vivos) has made at `windup`, 0 to 1.
static func rise_share(windup: float) -> float:
	if windup < BLINK_FROM:
		return windup / BLINK_FROM
	return 1.0 - (windup - BLINK_FROM) / (1.0 - BLINK_FROM) * 0.6


# How its sheet is drawn; null without one.
static func _entry_of(creature: Creature) -> CreatureArtEntry:
	var look := creature.get_node_or_null(^"Look") as CreatureLook
	return look.art.entry(creature.data.id) if look != null and look.art != null and creature.data.sprite_frames != null else null


# Where the drawn head is, and whether its body gives the warning (los-bichos-vivos).
func _read_body(creature: Creature, entry: CreatureArtEntry) -> void:
	by_body = entry != null and entry.tell == CreatureArtEntry.Tell.BODY
	marked = by_body and windup_shown > 0.0 and windup_shown >= entry.mark_from
	position = Vector2(0.0, SORT_PX) + CreatureLook.offset_of(creature)
	_head = Vector2(0.0, entry.foot_px - entry.head_px - 2.0 if by_body else HEAD_Y)


func _draw() -> void:
	var top := _head - Vector2(0.0, SORT_PX)
	if by_body:
		if marked:
			_draw_mark(top)
	elif windup_shown > 0.0:
		if fin:
			_draw_fin(top)
		else:
			_draw_claws(top)
	if giving_up:
		for index: int in dots():
			var at := top + Vector2((index - 1) * DOT_GAP_PX, 0.0)
			draw_rect(Rect2(at - DOT_SIZE * 0.5, DOT_SIZE), OUTLINE)
			draw_rect(Rect2(at - DOT_SIZE * 0.5 + Vector2.ONE, DOT_SIZE - Vector2(2.0, 2.0)), DOT)


# A small mark over the head: a bar and a dot, yellow, red from the last part on, blinking white.
func _draw_mark(top: Vector2) -> void:
	var colour: Color = BLINK if blinking() and not HurtCues.reduce_flashes else (DANGER if windup_shown >= BLINK_FROM else CALM)
	draw_exclamation(self, top, OUTLINE, colour)


## que-se-vea-de-lejos: an exclamation mark in its outline, standing on `foot`: a bar two pixels wide and five tall, a
## gap and a dot. Every creature's mark is this one.
static func draw_exclamation(on: CanvasItem, foot: Vector2, outline: Color, colour: Color) -> void:
	var from: Vector2 = foot - Vector2(MARK_SIZE.x * 0.5, MARK_SIZE.y)
	on.draw_rect(Rect2(from, MARK_SIZE), outline)
	on.draw_rect(Rect2(from + Vector2.ONE, Vector2(MARK_SIZE.x - 2.0, 5.0)), colour)
	on.draw_rect(Rect2(from + Vector2(1.0, 7.0), Vector2(MARK_SIZE.x - 2.0, 2.0)), colour)


# Two claws lifting over the creature: yellow, then red, blinking white before the bite.
func _draw_claws(top: Vector2) -> void:
	var colour: Color = BLINK if blinking() else CALM.lerp(DANGER, windup_shown)
	var lift: float = roundf(CLAW_REACH_PX * windup_shown)
	for side: float in [-1.0, 1.0]:
		var base := top + Vector2(side * 3.0, 5.0)
		var tip := top + Vector2(side * CLAW_SPREAD_PX, 5.0 - lift)
		draw_line(base, tip, OUTLINE, STROKE_LINE_PX)
		draw_line(base, tip, colour, STROKE_PX)
		draw_rect(Rect2(tip - DOT_SIZE * 0.5, DOT_SIZE), OUTLINE)
		draw_rect(Rect2(tip - DOT_SIZE * 0.5 + Vector2.ONE, DOT_SIZE - Vector2(2.0, 2.0)), colour)


# A fin standing out of the water over the creature, with a red tip as the strike comes.
func _draw_fin(top: Vector2) -> void:
	var height: float = roundf(fin_height())
	if height <= 0.0:
		return
	var foot := top + Vector2(0.0, 6.0)
	var shape := PackedVector2Array([foot + Vector2(-4.0, 0.0), foot + Vector2(1.0, -height), foot + Vector2(4.0, 0.0)])
	draw_colored_polygon(shape, BLINK if blinking() else FIN)
	draw_polyline(PackedVector2Array([shape[0], shape[1], shape[2]]), OUTLINE, 1.0)
	draw_rect(Rect2(foot + Vector2(0.0, -height - 1.0), Vector2(2.0, 2.0)), CALM.lerp(DANGER, windup_shown))
	draw_line(foot + Vector2(-6.0, 0.0), foot + Vector2(6.0, 0.0), DOT, 1.0)


# The look's sprite: paler while it gives up, flushed at a windup's blink, itself otherwise.
func _tint(creature: Creature) -> void:
	var look := creature.get_node_or_null(^"Look") as CreatureLook
	if look == null or look.sprite == null:
		return
	if giving_up:
		look.sprite.modulate = GIVE_UP_TINT
	elif blinking():
		look.sprite.modulate = BLINK_TINT
	else:
		look.sprite.modulate = Color.WHITE


# The give-up sound, once, for a creature on this peer's screen (always in a rig with no session).
func _play(creature: Creature) -> void:
	var id: StringName = creature.data.give_up_sound_id
	if id.is_empty() or not _on_screen(creature):
		return
	sounds_played += 1
	AudioManager.play_sfx(id, creature.data.give_up_sound_db)


func _on_screen(creature: Creature) -> bool:
	var session := CoopSession.of(creature)
	if session == null:
		return true
	var ear: Variant = EarSpot.at(session, multiplayer.get_unique_id())
	if ear == null:
		return false
	var gap: Vector2 = (creature.global_position - (ear as Vector2)).abs()
	return gap.x <= HEAR_PX.x and gap.y <= HEAR_PX.y
