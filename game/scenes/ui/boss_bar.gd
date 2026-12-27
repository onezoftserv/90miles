class_name BossBar
extends CanvasLayer
## el-tigre: a bodied boss's bar at the top of the screen on every peer (Don't Starve Together's
## boss health bar): its name, its health, and one line of what it does now, shown while this
## peer's player is near it. The boss creature adds it as its child; drawing only, it reads the
## synced creature (`health_left`, the state) and changes nothing. la-cara-del-jefe: drawn in a window of the
## HUD's with the boss's face (`BossPlate`).
## la-pantalla-responde: the bar arrives, takes a blow, shakes when the boss is enraged and thins out
## (BigBarCue). A boss that dies leaves its bar behind for that last moment.

## la-pantalla-responde: the bar has just come up, and the boss has just been enraged. For a sound.
signal arrived
signal raged

const NODE_NAME: StringName = &"BossBar"
## Above the run HUD (layer 3), under menus.
const LAYER: int = 4
## Shown while this peer's player is this many tiles from the boss.
const NEAR_TILES: float = 18.0
## la-jefa-avisa: under the clock, journey and objective rows (y 4 to 42), so it never covers the rows it used
## to draw across. la-cara-del-jefe: this is the window's top; a note or a card of the libreta under those rows
## pushes it down while it is up, so the rest of the time it leaves the world round the player alone.
const TOP_PX: float = 46.0
const GAP_PX: float = 2.0
## la-barra: the bars on show (the hurricane's too), which the speech bubbles and the marks over the
## world keep clear of (RunHud.panel_rects). Each answers `drawn_rect`.
const GROUP: StringName = &"boss_bars"
## The keys of `CreatureData.bar_lines` that are not a state of the boss's brain.
const ASLEEP: StringName = &"asleep"
const ENRAGED: StringName = &"enraged"
const WINDUP: StringName = &"windup"
const DEFAULT: StringName = &"default"
## The lines drawn in the warning colour: what is about to hurt.
const WARNINGS: Array[StringName] = [ENRAGED, WINDUP, &"rise", &"circle", &"strike"]
## la-cara-del-jefe: the lines of a boss that is out of the fight for now.
const OUT: Array[StringName] = [ASLEEP, &"driven_off"]
## la-pantalla-responde: how long the bar shakes when the boss is enraged.
const RAGE_S: float = 0.3

## What is drawn now (tests read these).
var shown: bool = false
var share: float = 1.0
var line: String = ""
## The key of `line` among the boss's bar lines.
var line_key: StringName = DEFAULT

## la-cara-del-jefe: the window it is drawn in.
var plate: BossPlate = BossPlate.new()
## cada-golpe-a-su-tiempo: of a bar whose boss is gone: where the blow that ended it struck (global pixels), until it is
## seen to land; INF: there is nothing to wait for.
var _blow_at: Vector2 = Vector2.INF
var _longest_by: Dictionary[String, String] = {}


func _init() -> void:
	name = NODE_NAME
	layer = LAYER
	# que-le-falta: the creatures of an island everybody left are at rest (IslandRest); a bar resting with its
	# boss would stay up, as it was, the whole crossing.
	process_mode = Node.PROCESS_MODE_ALWAYS
	plate.theme_type_variation = BossPlate.HEALTH_BAR
	plate.visible = false
	add_child(plate)


func _ready() -> void:
	add_to_group(GROUP)
	var creature := get_parent() as Creature
	if creature != null:
		plate.face = creature.data.bar_face
		plate.notch = TigerHunt.RAGE_SHARE if creature.data.bar_lines.has(ENRAGED) else -1.0


func _process(delta: float) -> void:
	var was_shown: bool = shown
	var was_drawn: bool = plate.visible
	var was_raging: bool = _raging()
	step()
	_see_last_blow()
	_answer(delta, was_shown, was_drawn, was_raging)


func _raging() -> bool:
	return plate.notch >= 0.0 and share < plate.notch


# la-pantalla-responde: what the window draws follows what it reads in its own time.
func _answer(delta: float, was_shown: bool, was_drawn: bool, was_raging: bool) -> void:
	plate.answer(delta, shown)
	if shown and not was_shown:
		# One that comes back before its bar had gone has not come up again.
		if not was_drawn:
			arrived.emit()
	elif shown and _raging() and not was_raging:
		HudPop.jolt(plate, RAGE_S)
		raged.emit()
	elif not shown and not plate.visible and not get_parent() is Creature:
		queue_free()


# la-pantalla-responde: the boss is slain or gone, and its bar with it. Another one, on its own, shows the
# last blow and thins out where the boss was.
func _exit_tree() -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null or not shown or creature.get_parent() == null:
		return
	var left: float = 0.0 if creature.slain else clampf(creature.health_left / maxf(float(creature.data.health), 1.0), 0.0, 1.0)
	_say_goodbye.call_deferred(creature.get_parent().get_instance_id(), plate.twin(), left, creature.global_position)


static func _say_goodbye(where_id: int, last_plate: BossPlate, left: float, blow_at: Vector2) -> void:
	var where := instance_from_id(where_id) as Node
	if where == null or not where.is_inside_tree() or where.is_queued_for_deletion():
		last_plate.free()
		return
	var last := BossBar.new()
	last.plate.free()
	last.plate = last_plate
	last.add_child(last_plate)
	last.share = left
	last.line = last_plate.line if left > 0.0 else ""
	last._blow_at = blow_at
	# After the arms that swing: it empties in the frame of the spark.
	last.process_priority = 1
	where.add_child(last, false, Node.INTERNAL_MODE_BACK)
	# Now, not a frame later: the blow's part is drawn from the first.
	last._see_last_blow()


# cada-golpe-a-su-tiempo: until the stroke that killed the boss is seen to land its bar stands as it was; then it shows
# what that blow took, and goes.
func _see_last_blow() -> void:
	if not _blow_at.is_finite():
		return
	shown = SwingArc.until_blow(self, _blow_at) > 0.0
	if shown:
		return
	_blow_at = Vector2.INF
	plate.say(plate.title, line, share, plate.mood if share > 0.0 else BossPlate.Mood.OUT, false)
	plate.answer(0.0, false)


## Reads the boss and this peer's player and redraws.
func step() -> void:
	var creature := get_parent() as Creature
	# cada-golpe-a-su-tiempo: nor of one that has just been killed: its last blow is still on its way (`_see_last_blow`).
	if creature == null or creature.data == null or creature.slain:
		return
	var local := _local_player(creature)
	# que-le-falta: whoever has left the island has left its boss too (their body stays by its shore).
	var session := CoopSession.of(creature)
	var away: bool = local != null and session != null and session.off_island(session.peer_of(local))
	shown = local != null and not away and local.global_position.distance_to(creature.global_position) <= NEAR_TILES * CreatureNav.TILE
	share = clampf(creature.health_left / maxf(float(creature.data.health), 1.0), 0.0, 1.0)
	line_key = key_of(creature)
	var locale: String = CoopSession.locale_of(session)
	line = HudText.pick(creature.data.bar_lines.get(line_key, PackedStringArray()), locale)
	plate.visible = shown
	if shown:
		plate.say(creature.data.get_display_name(locale), line, share, mood_of(line_key), WARNINGS.has(line_key))
		place(plate, _longest(creature.data, locale))


# The longest of a boss's lines in `locale`, worked out once for each language.
func _longest(data: CreatureData, locale: String) -> String:
	if not _longest_by.has(locale):
		var lines := PackedStringArray()
		for key: StringName in data.bar_lines:
			lines.append(HudText.pick(data.bar_lines[key], locale))
		_longest_by[locale] = BossPlate.longest(lines)
	return _longest_by[locale]


## Which of its bar lines `creature` reads now, from what every peer holds: asleep, else about to
## hit, else what it is doing, else furious under half its health, else its usual one. A moment it has no line for falls to
## the next.
static func key_of(creature: Creature) -> StringName:
	var lines: Dictionary[StringName, PackedStringArray] = creature.data.bar_lines
	if creature.asleep and lines.has(ASLEEP):
		return ASLEEP
	if creature.windup > 0.0 and lines.has(WINDUP):
		return WINDUP
	var state: StringName = CreatureTell.state_of(creature)
	if lines.has(state):
		return state
	if lines.has(ENRAGED) and creature.health_left < float(creature.data.health) * TigerHunt.RAGE_SHARE:
		return ENRAGED
	return DEFAULT


## The face a bar line goes with. A furious boss is not about to hurt all the time, so its window stays as it was
## and turns red for each blow.
static func mood_of(key: StringName) -> BossPlate.Mood:
	if OUT.has(key):
		return BossPlate.Mood.OUT
	return BossPlate.Mood.ABOUT_TO_HURT if key != ENRAGED and WARNINGS.has(key) else BossPlate.Mood.CALM


## Where the bar's window is on screen; an empty rect while it does not show.
func drawn_rect() -> Rect2:
	return plate.get_global_rect() if shown and plate.is_visible_in_tree() else Rect2()


## Puts `piece`, a window with room for `text` under its bar, in its place on the view (BossPlate.stand:
## las-letras-en-su-sitio, one that gives way to a card goes there in steps).
static func place(piece: BossPlate, text: String) -> void:
	piece.stand(rect_of(piece.get_viewport_rect().size.x, text, top_px(piece, text)))


## Where the window of `piece` starts, with room for `text` under its bar: TOP_PX, or under the libreta's card, the
## note or the paper being read that is up there.
static func top_px(piece: Control, text: String) -> float:
	var top: float = TOP_PX + ObjectiveRow.drop_px()
	if not piece.is_inside_tree():
		return top
	var width: float = piece.get_viewport_rect().size.x
	for up: Rect2 in _above(piece):
		if up.intersects(rect_of(width, text, top)):
			top = maxf(top, up.end.y + GAP_PX)
	return top


# The paper being read, the note and the card that stand under the HUD's rows now, from the top down (the card goes
# under the note).
static func _above(piece: Control) -> Array[Rect2]:
	var up: Array[Rect2] = []
	for node: Node in piece.get_tree().get_nodes_in_group(SignNote.GROUP):
		var paper := node as SignNote
		if paper != null and paper.is_open():
			up.append(paper.card_rect())
	for node: Node in piece.get_tree().get_nodes_in_group(NoteLabel.GROUP):
		var note := node as Control
		if note != null and note.is_visible_in_tree():
			up.append(note.get_global_rect())
	for node: Node in piece.get_tree().get_nodes_in_group(LibretaCard.AVOID_GROUP):
		var card := node as Control
		if card != null and card.get_parent() is LibretaCard and card.is_visible_in_tree():
			up.append(card.get_global_rect())
	return up


## The window of a bar on a view `width` wide, its top at `top`, with room for `text` under the bar.
static func rect_of(width: float, text: String, top: float = TOP_PX) -> Rect2:
	var room: Vector2 = BossPlate.size_of(text)
	return Rect2(Vector2(floorf((width - room.x) / 2.0), top), room)


# This peer's own player in the boss's session, or null.
func _local_player(creature: Creature) -> PlayerBody:
	if not creature.is_inside_tree():
		return null
	for node: Node in creature.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body != null and body.local_player and body.player_input.enabled:
			return body
	return null
