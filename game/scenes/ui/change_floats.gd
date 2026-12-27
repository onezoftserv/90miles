class_name ChangeFloats
extends Control
## survival-meters "Change floats over the body" (damage-feedback design D9, D13): over every player
## of the run, on every peer, a meter that moves at once floats its signed change ("+15 Sed") in
## that meter's colour, and a status that clears floats "Sin sangrado". The changes are sorted from
## the meters and statuses this peer already holds for each body (MeterWatch, StatusWatch), so a
## teammate's coconut floats too, and nothing is sent. A health hit and every drain float nothing
## (owner, Q3). Each float starts just above the head, or above the name tag while it shows, rises
## float_rise_px over float_s while fading, and a newer float pushes the ones still showing over
## that body up by float_stack_px (SPD's FloatingText.push). Drawn in the HUD layer like the hidden
## mark, so the night tint and the Suave filter leave it alone; nothing shows while a screen is over
## the run. Drawing only.

## Space between a float's bottom edge and the head or the name tag.
const HEAD_GAP_PX: float = 3.0
const OUTLINE_PX: int = 2
## letra-clara: the share of a float's time it shows whole before it fades.
const HOLD_SHARE: float = 0.6
const TAG_NAME: StringName = &"NameTag"
## The HUD's width (ui-shell "HUD layout").
const VIEW_WIDTH_PX: float = 640.0
## la-pantalla-responde: floats on show give way to a prompt or a bubble this fast.
const GIVE_WAY_PX_PER_S: float = 240.0
const VIEW_HEIGHT_PX: float = 360.0
## cada-letrero-en-su-sitio: the space between the body's feet and the floats that rise under it.
const UNDER_GAP_PX: float = 2.0

## The run's session (its players), or null.
var session: CoopSession = null
## Maps a point of the world's canvas into the HUD (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## cada-letrero-en-su-sitio: the HUD's windows, which a float is not drawn over (RunHud.panel_rects).
var avoid: Callable = func() -> Array[Rect2]: return []
## Nothing shows while a screen is over the run.
var screen_shown: bool = false:
	set(value):
		screen_shown = value
		visible = not value
## ultima-vuelta: the language of its words, asked each time (unless one was set by hand): the pause menu may change it
## in the middle of a run.
var locale: String = "":
	get:
		return CoopSession.locale_of(session) if locale.is_empty() else locale

var _tuning: HurtCueTuning = HurtCues.tuning()
var _text: HudText = HudText.load_default()
# Per body (by instance id): its watches and its floats.
var _bodies: Dictionary[int, _Followed] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	step(delta)


## Follows the players of `run_session` from now on, forgetting any before.
func bind(run_session: CoopSession) -> void:
	if is_instance_valid(session) and session.item_handed.is_connected(_on_item_handed):
		session.item_handed.disconnect(_on_item_handed)
		session.item_sipped.disconnect(_on_item_sipped)
		session.item_tossed.disconnect(_on_item_tossed)
	session = run_session
	if is_instance_valid(session):
		session.item_handed.connect(_on_item_handed)
		session.item_sipped.connect(_on_item_sipped)
		session.item_tossed.connect(_on_item_tossed)
	for followed: _Followed in _bodies.values():
		followed.free_floats()
	_bodies.clear()


## One frame: every body's changes are sorted, new floats made, every float moved on.
func step(delta: float) -> void:
	var seen: Dictionary[int, bool] = {}
	if is_instance_valid(session):
		for peer_id: int in session.peer_ids():
			var player := session.body(peer_id)
			if not is_instance_valid(player) or not player.is_inside_tree():
				continue
			var key: int = player.get_instance_id()
			seen[key] = true
			var followed: _Followed = _bodies.get(key)
			if followed == null:
				followed = _Followed.new(player, _tuning)
				_bodies[key] = followed
			_sort(followed, delta)
	for key: int in _bodies.keys():
		if not seen.has(key):
			_bodies[key].free_floats()
			_bodies.erase(key)
	var taken: Array[Rect2] = []
	for followed: _Followed in _bodies.values():
		_move(followed, delta)
		_clear_neighbours(followed, taken)


## The texts floating over `player` now, oldest first.
func texts_over(player: PlayerBody) -> PackedStringArray:
	var texts := PackedStringArray()
	var followed: _Followed = _bodies.get(player.get_instance_id()) if is_instance_valid(player) else null
	if followed != null:
		for label: Label in followed.labels:
			texts.append(label.text)
	return texts


## The colour of the float reading `text` over `player`, or transparent.
func color_of(player: PlayerBody, text: String) -> Color:
	var label := _label(player, text)
	return label.get_theme_color(&"font_color") if label != null else Color.TRANSPARENT


## Where the float reading `text` over `player` sits, in HUD pixels, or an empty rect.
func rect_of(player: PlayerBody, text: String) -> Rect2:
	var label := _label(player, text)
	return label.get_rect() if label != null else Rect2()


## How many floats are drawn now.
func shown_count() -> int:
	if not is_visible_in_tree():
		return 0
	var count: int = 0
	for followed: _Followed in _bodies.values():
		count += followed.labels.size()
	return count


## Floats `text` in `color` over `player` now (coop-hands "Hand-over": "+1 Coco"). Nothing for a
## body this peer does not show.
func float_over(player: PlayerBody, text: String, color: Color) -> void:
	if not is_instance_valid(player) or not player.is_inside_tree():
		return
	var key: int = player.get_instance_id()
	var followed: _Followed = _bodies.get(key)
	if followed == null:
		followed = _Followed.new(player, _tuning)
		_bodies[key] = followed
	_add(followed, text, color)


# coop-hands "Hand-over": the host moved one unit; "-1 <item>" floats over the giver and
# "+1 <item>" over the receiver, on every peer.
func _on_item_handed(from_peer: int, to_peer: int, item_id: StringName) -> void:
	if not is_instance_valid(session):
		return
	# fruta-roja: an unnamed plant floats as its run's look.
	var item_name: String = PlantLooks.name_of(item_id, session, locale)
	if item_name.is_empty():
		return
	float_over(session.body(from_peer), _text.line(&"gave_float", locale) % item_name, HudStyle.CREAM)
	float_over(session.body(to_peer), _text.line(&"give_float", locale) % item_name, HudStyle.CREAM)


# la-cama-de-verdad: the friend drank it there and carries nothing: the cup leaves one, and the other says so.
func _on_item_sipped(from_peer: int, to_peer: int, item_id: StringName) -> void:
	if not is_instance_valid(session):
		return
	var item_name: String = PlantLooks.name_of(item_id, session, locale)
	if item_name.is_empty():
		return
	float_over(session.body(from_peer), _text.line(&"gave_float", locale) % item_name, HudStyle.CREAM)
	float_over(session.body(to_peer), _text.line(&"sip_float", locale), HudStyle.CREAM)


# ahi-te-va: only whoever caught it reads "+1 <item>"; over the thrower stands what they call out.
func _on_item_tossed(_from_peer: int, to_peer: int, item_id: StringName, caught: bool) -> void:
	var item_name: String = PlantLooks.name_of(item_id, session, locale) if caught and is_instance_valid(session) else ""
	if not item_name.is_empty():
		float_over(session.body(to_peer), _text.line(&"give_float", locale) % item_name, HudStyle.CREAM)


func _label(player: PlayerBody, text: String) -> Label:
	var followed: _Followed = _bodies.get(player.get_instance_id()) if is_instance_valid(player) else null
	if followed == null:
		return null
	for label: Label in followed.labels:
		if label.text == text:
			return label
	return null


# Sorts this frame's changes on one body into new floats.
func _sort(followed: _Followed, delta: float) -> void:
	var player: PlayerBody = followed.player
	var meters: SurvivalMeters = player.meters
	var gone: bool = player.left_island
	for meter: int in followed.watches:
		var watch: MeterWatch = followed.watches[meter]
		var change: MeterWatch.Change = watch.observe(meters.value(meter as DataEnums.Meter), meters.dead or gone, delta)
		if change == MeterWatch.Change.JUMP or (change == MeterWatch.Change.HIT and meter != DataEnums.Meter.HEALTH):
			var amount: int = roundi(watch.last_change)
			if amount != 0:
				_add(followed, "%+d %s" % [amount, _text.meter_word(meter as DataEnums.Meter, locale)], _tuning.meter_colors.get(meter, Color.WHITE))
	var cured: int = followed.statuses.observe(meters.status_flags, meters.dead or gone)
	for status: DataEnums.Status in StatusWatch.statuses(cured):
		_add(followed, _text.line(&"cured", locale) % _text.status_word(status, locale), _tuning.cure_color)


func _add(followed: _Followed, text: String, color: Color) -> void:
	for older: _Float in followed.floats:
		older.lift_px += _stack_px()
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Letra.dress(label)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
	label.add_theme_constant_override(&"outline_size", OUTLINE_PX)
	add_child(label)
	label.size = label.get_minimum_size()
	followed.floats.append(_Float.new(label))
	followed.labels.append(label)


# Ages, rises, fades and places the floats over one body; drops the ones whose time is up.
func _move(followed: _Followed, delta: float) -> void:
	var kept: Array[_Float] = []
	for item: _Float in followed.floats:
		item.age_s += delta
		if item.age_s >= _tuning.float_s:
			item.label.queue_free()
			followed.labels.erase(item.label)
			continue
		kept.append(item)
	followed.floats = kept
	if followed.floats.is_empty() or not is_instance_valid(followed.player):
		return
	var canvas: Transform2D = followed.player.get_global_transform_with_canvas()
	var anchor: Vector2 = to_hud.call(canvas * Vector2(followed.player.drawn_off.x, 0.0))
	var top: Vector2 = to_hud.call(canvas * Vector2(0.0, _top_of(followed.player)))
	var foot := Vector2(anchor.x, roundf(top.y))
	var clear_px: float = foot.y - _over_words(followed, foot, roundf(anchor.y))
	var alone: bool = followed.floats.size() == 1 and followed.floats[0].age_s <= delta
	followed.clear_px = clear_px if alone else move_toward(followed.clear_px, clear_px, GIVE_WAY_PX_PER_S * delta)
	top.y = foot.y - roundf(followed.clear_px)
	for item: _Float in followed.floats:
		var t: float = clampf(item.age_s / _tuning.float_s, 0.0, 1.0)
		var bottom: float = roundf(top.y) - HEAD_GAP_PX - item.lift_px - roundf(_tuning.float_rise_px * rise_at(t))
		var label_size: Vector2 = item.label.size
		item.label.position = Vector2(left_of(anchor.x, label_size.x), bottom - label_size.y)
		item.label.modulate.a = alpha_at(t)


# cada-uno-en-su-renglon: two riders side by side lose energy to the same wave, and a unit handed over floats
# over both: the two lines were written one on the other. The floats of one body, all together, go up clear of
# the rows of the bodies before it (`taken`), which gets theirs too.
func _clear_neighbours(followed: _Followed, taken: Array[Rect2]) -> void:
	var up: float = 0.0
	for _pass: int in taken.size():
		var more: float = 0.0
		for label: Label in followed.labels:
			var mine: Rect2 = _row(label, up)
			for theirs: Rect2 in taken:
				if theirs.intersects(mine):
					more = maxf(more, mine.end.y - theirs.position.y)
		if more <= 0.0:
			break
		up += more
	for label: Label in followed.labels:
		label.position.y -= up
		taken.append(_row(label))


# The row a float is written in, `up` pixels higher than it stands: as tall as the floats are stacked.
func _row(label: Label, up: float = 0.0) -> Rect2:
	return Rect2(label.position.x, label.position.y - up, label.size.x, _stack_px())


# que-se-vea-de-lejos: how far a float pushes the ones before it up: a row of the letters of now.
func _stack_px() -> float:
	return _tuning.float_stack_px + Letra.row_px() - Letra.ROW_PX[Letra.Size.NORMAL]


## el-ingles-al-dia: where a float `width` wide starts, centred on `center` and moved in when an end of it
## would fall off the view, so a player at the edge of the picture reads the whole
## "No more hallucinations". The floats of a body off the picture stay off it.
static func left_of(center: float, width: float) -> float:
	var left: float = roundf(center - width / 2.0)
	if center < 0.0 or center > VIEW_WIDTH_PX:
		return left
	return clampf(left, 0.0, maxf(VIEW_WIDTH_PX - width, 0.0))


# por-encima-de-lo-dicho: where the floats of `followed` start from: `foot` (HUD pixels), or over the
# speech bubbles, the interact prompt and (cada-letrero-en-su-sitio) the HUD's windows that stand where the
# floats would be drawn. With no room for the floats over the words they rise from under the body, to its
# feet at `feet_y`; and with words there too they stay on the body.
func _over_words(followed: _Followed, foot: Vector2, feet_y: float) -> float:
	var wide: float = 0.0
	var tall: float = 0.0
	for item: _Float in followed.floats:
		wide = maxf(wide, item.label.size.x)
		tall = maxf(tall, HEAD_GAP_PX + item.lift_px + _tuning.float_rise_px + item.label.size.y)
	var words: Array[Rect2] = written()
	var y: float = foot.y
	# Over one of them the next may be in the way.
	for _pass: int in words.size():
		var column := Rect2(left_of(foot.x, wide), y - tall, wide, tall)
		var covered: Array[Rect2] = words.filter(func(plate: Rect2) -> bool: return plate.intersects(column))
		if covered.is_empty():
			break
		for plate: Rect2 in covered:
			y = minf(y, floorf(plate.position.y))
	if y >= tall:
		return y
	var under: float = feet_y + UNDER_GAP_PX + tall
	var below := Rect2(left_of(foot.x, wide), under - tall, wide, tall)
	if below.end.y <= VIEW_HEIGHT_PX and not words.any(func(plate: Rect2) -> bool: return plate.intersects(below)):
		return under
	return foot.y


## What is written over the world now, in HUD pixels: every speech bubble, the interact prompt and the
## HUD's windows the floats keep clear of. Whatever else is drawn over the world asks it too.
func written() -> Array[Rect2]:
	var found: Array[Rect2] = []
	for node: Node in get_tree().get_nodes_in_group(SpeechBubble.GROUP):
		var bubble := node as SpeechBubble
		if bubble != null and bubble.label != null and bubble.is_visible_in_tree() and not bubble.is_queued_for_deletion():
			var drawn: Rect2 = bubble.screen_rect()
			var from: Vector2 = to_hud.call(drawn.position)
			found.append(Rect2(from, (to_hud.call(drawn.end) as Vector2) - from))
	for node: Node in get_tree().get_nodes_in_group(InteractPrompt.GROUP):
		var prompt := node as InteractPrompt
		if prompt != null and prompt.is_visible_in_tree():
			found.append(prompt.prompt_rect())
	found.append_array(avoid.call())
	return found


## letra-clara: the share of its rise a float has made at `t` (0 to 1 of its time): it pops up fast and
## slows (ease-out), so it leaves the head at once and then holds still enough to read.
static func rise_at(t: float) -> float:
	var left: float = 1.0 - clampf(t, 0.0, 1.0)
	return 1.0 - left * left


## letra-clara: a float's opacity at `t`: whole, outline included, for its first HOLD_SHARE, then it
## fades out (SPD's FloatingText holds its first half).
static func alpha_at(t: float) -> float:
	if t <= HOLD_SHARE:
		return 1.0
	return clampf(1.0 - (t - HOLD_SHARE) / (1.0 - HOLD_SHARE), 0.0, 1.0)


# The topmost drawn point over the body's origin, in its own pixels: the name tag's label while it
# shows, else the head (as BodyMarks places the hidden mark).
func _top_of(player: PlayerBody) -> float:
	var look := player.get_node_or_null(^"BodyLook") as BodyLook
	var top: float = (look.head_y() if look != null else 0.0) + player.drawn_off.y
	var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag
	if tag != null and tag.visible and tag.label != null:
		top = minf(top, tag.position.y + tag.label.position.y)
	return top


# One body followed: a watch per meter, a status watch and its floats.
class _Followed:
	extends RefCounted

	var player: PlayerBody
	var watches: Dictionary[int, MeterWatch] = {}
	var statuses: StatusWatch = StatusWatch.new()
	var floats: Array[_Float] = []
	var labels: Array[Label] = []
	var clear_px: float = 0.0

	func _init(body: PlayerBody, tuning: HurtCueTuning) -> void:
		player = body
		for meter: int in DataEnums.Meter.values():
			if meter != DataEnums.Meter.NONE:
				watches[meter] = MeterWatch.new(tuning.change_margin, tuning.steady_forget_s)

	func free_floats() -> void:
		for label: Label in labels:
			if is_instance_valid(label):
				label.queue_free()
		labels.clear()
		floats.clear()


# One float: its label, its age and how far newer ones pushed it up.
class _Float:
	extends RefCounted

	var label: Label
	var age_s: float = 0.0
	var lift_px: float = 0.0

	func _init(made: Label) -> void:
		label = made
