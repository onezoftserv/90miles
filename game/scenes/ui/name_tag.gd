class_name NameTag
extends Node2D
## ui-shell "HUD layout": a teammate's name and a thin health strip over their head, shown only
## while their health is not full (Shattered Pixel Dungeon and DCSS overhead bars), and the name alone while they are
## `lost`: in the dark, or one head among others in the water (cual-es-cual). It is in the colour of their clothes.
## Every frame it follows its player's head anchor (art-pass "Head anchor"; design.md P4): its origin 2 px above
## the anchor, so the strip ends on the anchor and covers no hair.
## con-nombre-y-apellido: the name has the game's dark line around it and the strip a frame, two pixels of
## health in it that turn orange and red where the teammate's own Salud row does. The night and the rain do
## not dim them: a hurt friend is found by them. They are drawn on a layer of their own that goes with the
## world, over the dark (NightDarkness) and the sky's tint and under the HUD. Friends hurt side by side have
## their names one over another, never one on another, and none over what somebody says.

## The origin sits this far above the player's head anchor.
const ANCHOR_GAP_PX: float = 2.0
## The label's top below the origin, as name_tag.tscn places it.
const LABEL_TOP_PX: float = -12.0
const LABEL_LEFT_PX: float = -40.0
## que-se-vea-de-lejos: half as wide as the longest name in large letters may be.
const LARGE_HALF_PX: float = 60.0
const STRIP_WIDTH: float = 16.0
const LOOK_NAME: StringName = &"BodyLook"
const GROUP: StringName = &"name_tags"
## Clear pixels between two names side by side, their dark lines among them.
const BETWEEN_NAMES_PX: float = 3.0
## cual-es-cual: a name that showed because its player was hard to make out stays this long after, so it does not blink
## at the edge of the light or of the water.
const LINGER_S: float = 1.0
## con-ojos-frescos: a sign this far into a name only touches it.
const TOUCH_PX: float = 2.0
## como-lo-traes: the clear pixels between a name and the edge of the picture.
const EDGE_PX: float = 2.0

## Set again when the name reaches the host after the spawn (a join during the run).
var player_name: String = "":
	set(value):
		player_name = value
		if label != null:
			label.text = player_name
var meters: SurvivalMeters
## cual-es-cual: whether the player is hard to make out on this screen now (HardToSee.is_so).
var lost: Callable = Callable()
# The seconds left of a name that shows for that.
var _lost_s: float = 0.0

## A layer takes neither its parent's place nor its being shown: `refresh` gives it both.
@onready var over: CanvasLayer = $Over
@onready var label: Label = $Over/Label
@onready var strip: ColorRect = $Over/Strip
@onready var _fill: ColorRect = $Over/Strip/Fill


## The top of the label of `player`'s tag as placed on its current anchor, in the player's own
## pixels, whether the tag shows or not (the interact prompt sits above it; design.md P5).
static func label_top_over(player: Node) -> float:
	var look := player.get_node_or_null(NodePath(LOOK_NAME)) as BodyLook
	var anchor: float = look.head_anchor_y() if look != null else 0.0
	return anchor - ANCHOR_GAP_PX + top_px()


## que-se-vea-de-lejos: the label's top below the origin now: large letters stand on the same strip.
static func top_px() -> float:
	return LABEL_TOP_PX - (Letra.row_px() - Letra.ROW_PX[Letra.Size.NORMAL])


func _ready() -> void:
	add_to_group(GROUP)
	label.text = player_name
	var body := get_parent() as PlayerBody
	if body != null:
		label.add_theme_color_override(&"font_color", TeammateBlock.ink_of(body.look_slot))
	_dress()
	refresh()


func _process(delta: float) -> void:
	_lost_s = maxf(_lost_s - delta, 0.0)
	_dress()
	refresh()


func refresh() -> void:
	if get_parent() != null:
		var body := get_parent() as PlayerBody
		position = Vector2(0.0, label_top_over(get_parent()) - top_px()) + (PlayerLook.off_of(body) if body != null else Vector2.ZERO)
	if meters == null:
		_carry()
		return
	var health: float = meters.health
	if lost.is_valid() and lost.call():
		_lost_s = LINGER_S
	elif meters.dead:
		_lost_s = 0.0
	# te-llevan-preso: whoever the guard is taking is not where their body waits.
	var who := get_parent() as PlayerBody
	visible = (is_hurt() or _lost_s > 0.0) and not (who != null and who.led_away)
	# A name wider than the label makes it grow to the right only: its middle is what stands over the head.
	label.position = Vector2(roundf(aside_px() - label.size.x / 2.0), top_px() - _raise_px())
	_carry()
	_give_way()
	# Whole pixels, and a sliver of health is still one (SPD HealthBar.level).
	_fill.size.x = clampf(ceilf(STRIP_WIDTH * health / SurvivalMeters.MAX_VALUE), 0.0, STRIP_WIDTH)
	_fill.color = color_at(health)


## Whether the strip has something to say.
func is_hurt() -> bool:
	return meters != null and meters.health < SurvivalMeters.MAX_VALUE


## con-nombre-y-apellido: how far the name stands over its own place, clear of another's.
func raised_px() -> float:
	return top_px() - label.position.y


## como-lo-traes: how far to the side the name stands so that no edge of the picture cuts it: a hurt friend at the
## edge had half a name for as long as they stood there. Whoever goes out of the picture takes their name along
## (whole_row).
func aside_px() -> float:
	return aside_of(self, Letra.width_px(label.text))


## The same for a name `wide` px, about the middle of `by`.
static func aside_of(by: CanvasItem, wide: float) -> float:
	if not by.is_inside_tree():
		return 0.0
	var here: Transform2D = by.get_global_transform_with_canvas()
	var scale_x: float = maxf(here.get_scale().x, 0.01)
	var half: float = wide / 2.0
	var to_left: float = here.origin.x / scale_x - EDGE_PX
	var to_right: float = by.get_viewport_rect().size.x / scale_x - EDGE_PX - here.origin.x / scale_x
	return roundf(clampf(half - to_left, 0.0, half) - clampf(half - to_right, 0.0, half))


## como-lo-traes: whether all of a row at `words`, a rect on the screen of the world, is in the picture that `by` is in:
## half a row of letters is not read. The picture is of whole pixels, and one over the edge already cuts the capitals.
## ningun-nombre-tapao: from side to side too. A name steps aside while its body is in the picture (aside_of); past the
## edge it was cut for as long as they stood there, beside the friend's arrow, which has their name where there is another
## friend to take them for. A dead friend's crab has no arrow, and goes out of the picture with no name.
static func whole_row(words: Rect2, by: CanvasItem) -> bool:
	return Rect2(Vector2.ZERO, by.get_viewport_rect().size).encloses(Rect2(words.position.round(), words.end.round() - words.position.round()))


## con-nombre-y-apellido: where the words of the name are, in world pixels, with the name raised `up` pixels.
func name_rect(up: float = 0.0) -> Rect2:
	var wide: float = Letra.width_px(label.text)
	return Rect2(global_position + Vector2(aside_px() - wide / 2.0, top_px() - up), Vector2(wide, Letra.row_px()))


## como-lo-traes: where the strip of health is, in world pixels.
func strip_rect() -> Rect2:
	return Rect2(global_position + strip.position, strip.size)


# que-se-vea-de-lejos: the name in the letters of now, its label as large as they need.
func _dress() -> void:
	if Letra.is_large() == label.has_theme_font_override(&"font"):
		return
	Letra.dress(label)
	var half: float = LARGE_HALF_PX if Letra.is_large() else -LABEL_LEFT_PX
	label.size = Vector2(half * 2.0, Letra.row_px())


# How far the name goes up so it covers no other: whoever stands nearest the viewer keeps their place, and the
# others go over them, a row at a time.
func _raise_px() -> float:
	if not is_visible_in_tree():
		return 0.0
	var tags: Array[NameTag] = []
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var tag := node as NameTag
		if tag != null and tag.is_visible_in_tree() and tag.get_viewport() == get_viewport():
			tags.append(tag)
	tags.sort_custom(_stands_before)
	var taken: Array[Rect2] = []
	# como-lo-traes: nor does a strip lie on anybody's letters: with two people on one spot, the one behind had
	# theirs over the name of the one in front. The clear pixels between two names are not asked of a strip.
	for tag: NameTag in tags:
		if tag.is_hurt():
			taken.append(tag.strip_rect().grow_individual(-BETWEEN_NAMES_PX, 0.0, -BETWEEN_NAMES_PX, 0.0))
	for tag: NameTag in tags:
		var up: float = up_from(taken, tag.name_rect())
		if tag == self:
			return up
		taken.append(tag.name_rect(up))
	return 0.0


## How far a name at `words` goes up, a row at a time, to lie on none of `taken`.
static func up_from(taken: Array[Rect2], words: Rect2) -> float:
	var up: float = 0.0
	var moved: bool = true
	while moved:
		moved = false
		for other: Rect2 in taken:
			# Only ever higher: rounded, a name can touch the one it has just been set on, for good.
			var over_it: float = words.position.y - other.position.y + words.size.y
			if over_it > up and other.grow_individual(BETWEEN_NAMES_PX, 0.0, BETWEEN_NAMES_PX, 0.0).intersects(Rect2(words.position - Vector2(0.0, up), words.size)):
				up = over_it
				moved = true
	return up


## cada-nombre-se-lee: where the names over the heads are that `by` is seen with, in world pixels, and their strips.
static func all_drawn(by: CanvasItem) -> Array[Rect2]:
	var drawn: Array[Rect2] = []
	for node: Node in by.get_tree().get_nodes_in_group(GROUP):
		var tag := node as NameTag
		if tag == null or not tag.is_visible_in_tree() or tag.get_viewport() != by.get_viewport():
			continue
		if tag.label.visible:
			drawn.append(tag.name_rect(tag.raised_px()))
		if tag.strip.visible:
			drawn.append(tag.strip_rect().grow_individual(-BETWEEN_NAMES_PX, 0.0, -BETWEEN_NAMES_PX, 0.0))
	return drawn


static func _stands_before(a: NameTag, b: NameTag) -> bool:
	if a.global_position.y != b.global_position.y:
		return a.global_position.y > b.global_position.y
	return a.global_position.x < b.global_position.x


# The layer where the tag is, and shown only while it is.
func _carry() -> void:
	over.visible = is_visible_in_tree()
	over.offset = global_position


# una-sola-cuenta: what somebody says is read whole. A name on its own layer would be drawn over the words, so what
# a bubble covers of it goes while they last. con-ojos-frescos: under a sign of the HUD (the prompt, the plate of
# what a friend points at) name and strip go together: half a name read as a smudge, and the strip as the sign's.
func _give_way() -> void:
	var name_free: bool = true
	var strip_free: bool = true
	if over.visible:
		var here: Transform2D = get_global_transform_with_canvas()
		var words: Rect2 = here * Rect2(name_rect(raised_px()).position - global_position, name_rect().size)
		var bar: Rect2 = here * strip.get_rect()
		name_free = whole_row(words, self) and not under_words(words, get_parent())
		strip_free = not under_words(bar, get_parent())
		if name_free and under_a_sign(words, self):
			name_free = false
			strip_free = false
	label.visible = name_free
	strip.visible = strip_free and is_hurt()


## Whether what somebody other than `whose` says covers `words`, a rect on the screen of the world. Their own words
## stand over their name already.
static func under_words(words: Rect2, whose: Node) -> bool:
	for node: Node in whose.get_tree().get_nodes_in_group(SpeechBubble.GROUP):
		var bubble := node as SpeechBubble
		if bubble == null or bubble.get_parent() == whose or not bubble.is_visible_in_tree() or bubble.get_viewport() != whose.get_viewport():
			continue
		if bubble.screen_rect().intersects(words):
			return true
	return false


## Whether the prompt, a plate of the HUD or a window open over the run (the crafting list, a sign's paper) that `by` is
## seen under covers `words`, a rect on the screen of the world. A sign that only touches them takes nothing.
static func under_a_sign(words: Rect2, by: Node) -> bool:
	var mine: CoopSession = CoopSession.of(by)
	for node: Node in by.get_tree().get_nodes_in_group(InteractPrompt.GROUP):
		var prompt := node as InteractPrompt
		if prompt == null or mine == null or prompt.session != mine:
			continue
		var from: Vector2 = prompt.to_hud.call(words.position)
		var drawn := Rect2(from, (prompt.to_hud.call(words.end) as Vector2) - from)
		if prompt.is_visible_in_tree() and prompt.modulate.a > 0.0 and _covers(prompt.prompt_rect(), drawn):
			return true
		# una-vuelta-mas: nor is half a name left out at the side of the clock or of the meters.
		for plate: Rect2 in prompt.plates.call() + prompt.words_avoid.call():
			if _covers(plate, drawn):
				return true
	return false


# Whether `plate` lies on `drawn` by more than its rim. One that has just been made, or has no words yet, is all rim.
static func _covers(plate: Rect2, drawn: Rect2) -> bool:
	var inside: Rect2 = plate.grow(-TOUCH_PX)
	return inside.has_area() and inside.intersects(drawn)


## con-nombre-y-apellido: the strip's colour at `health`, by the steps of the meters' rows.
static func color_at(health: float) -> Color:
	if health <= MeterBar.CRITICAL_LOW:
		return HudStyle.ALERT
	return HudStyle.ORANGE if health <= MeterBar.WARN_LOW else HudStyle.GREEN
