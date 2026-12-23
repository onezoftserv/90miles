class_name BossBar
extends CanvasLayer
## el-tigre: a bodied boss's bar at the top of the screen on every peer (Don't Starve Together's
## boss health bar): its name, its health, and one line of what it does now, shown while this
## peer's player is near it. The boss creature adds it as its child; drawing only, it reads the
## synced creature (`health_left`, the state) and changes nothing. la-cara-del-jefe: drawn in a window of the
## HUD's with the boss's face (`BossPlate`).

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

## What is drawn now (tests read these).
var shown: bool = false
var share: float = 1.0
var line: String = ""
## The key of `line` among the boss's bar lines.
var line_key: StringName = DEFAULT

## la-cara-del-jefe: the window it is drawn in.
var plate: BossPlate = BossPlate.new()
var _longest_by: Dictionary[String, String] = {}


func _init() -> void:
	name = NODE_NAME
	layer = LAYER
	# que-le-falta: the creatures of an island everybody left are at rest (IslandRest); a bar resting with its
	# boss would stay up, as it was, the whole crossing.
	process_mode = Node.PROCESS_MODE_ALWAYS
	plate.theme_type_variation = BossPlate.HEALTH_BAR
	add_child(plate)


func _ready() -> void:
	add_to_group(GROUP)
	var creature := get_parent() as Creature
	if creature != null:
		plate.face = creature.data.bar_face
		plate.notch = TigerHunt.RAGE_SHARE if creature.data.bar_lines.has(ENRAGED) else -1.0


func _process(_delta: float) -> void:
	step()


## Reads the boss and this peer's player and redraws.
func step() -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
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


## Puts `piece`, a window with room for `text` under its bar, in its place on the view.
static func place(piece: Control, text: String) -> void:
	var at: Rect2 = rect_of(piece.get_viewport_rect().size.x, text, top_px(piece, text))
	piece.position = at.position
	piece.size = at.size


## Where the window of `piece` starts, with room for `text` under its bar: TOP_PX, or under the libreta's card, the
## note or the paper being read that is up there.
static func top_px(piece: Control, text: String) -> float:
	var top: float = TOP_PX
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
