class_name ChangeFloats
extends Control
## survival-meters "Change floats over the body" (damage-feedback design D9, D13): over every player
## of the run, on every peer, a meter that moves at once floats its signed change ("+15 Sed") in
## that meter's colour, and a status that clears floats "Sin sangrado". The changes are sorted from
## the meters and statuses this peer already holds for each body (MeterWatch, StatusWatch), so a
## teammate's coconut floats too, and nothing is sent. A health hit and every drain float nothing
## (owner, Q3). Each float starts just above the head, or above the name tag while it shows, and rises
## float_rise_px over float_s while fading; those born together stand one over the other, float_stack_px
## apart. las-letras-en-su-sitio: a float is born where it stays: its place is chosen once and kept from the feet of
## its body, later ones find a place of their own, and one that a bubble, a prompt, a mark or a window comes over goes. Drawn in the HUD layer like the hidden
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
## las-letras-en-su-sitio: a float that something is written over goes in this many even steps of so many seconds.
const GO_STEPS: int = 3
const GO_STEP_S: float = 0.05
## las-letras-en-su-sitio: before this nobody has read it yet: it is born again in a free place, once.
const UNREAD_S: float = 0.25
## las-letras-en-su-sitio: a head that bobs or a bubble that pops up over it by less than this is not written over a float.
const TOUCH_PX: float = 2.0
const VIEW: Rect2 = Rect2(0.0, 0.0, VIEW_WIDTH_PX, 360.0)
## cada-letrero-en-su-sitio: the space between the body's feet and the floats that rise under it.
const UNDER_GAP_PX: float = 2.0
## las-letras-en-su-sitio: with words over the body and under it, a float rises beside it, this far from its middle.
const BESIDE_PX: float = 10.0

## The run's session (its players), or null.
var session: CoopSession = null
## Maps a point of the world's canvas into the HUD (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## cada-letrero-en-su-sitio: the HUD's windows, which a float is not drawn over (RunHud.panel_rects).
var avoid: Callable = func() -> Array[Rect2]: return []
## las-letras-en-su-sitio: the arrows at the view's edge that point at the friends, with their names, for what floats over
## a friend just past the edge rose in those same letters. lo-que-cambia-se-lee: and the raft's, the smoke and the rag
## (RunHud.edge_rects).
var pointing: Callable = func() -> Array[Rect2]: return []
## lo-que-cambia-se-lee: the windows of what is being called out and the plates of what the friends point at and say
## (RunHud.called_rects): words like a bubble's.
var called: Callable = func() -> Array[Rect2]: return []
## tu-sed-es-tuya: the player whose meters this HUD shows (RunHud.metered_body), or null: what changed for them is
## written even with no room for it.
var whose: Callable = func() -> PlayerBody: return null
## primero-lo-que-pasa: the marks over the players' heads (BodyMarks.marker_rects): the eye that fills as somebody sees
## them, the rope, a friend's ring. What changed is written over them, and goes where one comes up under it.
var marked: Callable = func() -> Array[Rect2]: return [] as Array[Rect2]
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
# las-letras-en-su-sitio: what was thrown to somebody and is still in the air.
var _thrown: Array[_Thrown] = []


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
	_thrown.clear()


## One frame: every body's changes are sorted, new floats made, every float moved on.
func step(delta: float) -> void:
	_land(delta)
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
	# In the reader's own seconds: a dead player reads them while the others sleep and the world races.
	for followed: _Followed in _bodies.values():
		_move(followed, EarClock.s(delta))
	for followed: _Followed in _bodies.values():
		_settle(followed)
	_give_way()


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
# las-letras-en-su-sitio: and as it lands in their hands: it takes as long as its picture does (CoopSession.show_tossed).
func _on_item_tossed(from_peer: int, to_peer: int, item_id: StringName, caught: bool) -> void:
	var item_name: String = PlantLooks.name_of(item_id, session, locale) if caught and is_instance_valid(session) else ""
	if item_name.is_empty():
		return
	var giver: PlayerBody = session.body(from_peer)
	var to: PlayerBody = session.body(to_peer)
	var thrown := _Thrown.new()
	thrown.to = weakref(to)
	thrown.text = _text.line(&"give_float", locale) % item_name
	if is_instance_valid(giver) and is_instance_valid(to):
		thrown.left_s = TossTuning.standard().fly_s(giver.global_position.distance_to(to.global_position))
	_thrown.append(thrown)


# What was in the air and has landed floats over whoever caught it.
func _land(delta: float) -> void:
	for thrown: _Thrown in _thrown:
		thrown.left_s -= delta
		if thrown.left_s <= 0.0:
			float_over(thrown.to.get_ref() as PlayerBody, thrown.text, HudStyle.CREAM)
	_thrown = _thrown.filter(func(thrown: _Thrown) -> bool: return thrown.left_s > 0.0)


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


# Its place is chosen with those born in the same frame (`_settle`); until then it is not drawn.
func _add(followed: _Followed, text: String, color: Color) -> void:
	var label := Label.new()
	label.visible = false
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


# Ages the floats over one body, drops the ones whose time is up and draws the others where they were born.
func _move(followed: _Followed, delta: float) -> void:
	var kept: Array[_Float] = []
	for item: _Float in followed.floats:
		item.age_s += delta
		if item.goes:
			item.gone_s += delta
		if item.age_s >= _tuning.float_s or item.gone_s >= GO_STEPS * GO_STEP_S - 0.001:
			item.label.queue_free()
			followed.labels.erase(item.label)
			continue
		kept.append(item)
	followed.floats = kept
	if followed.floats.is_empty() or not is_instance_valid(followed.player):
		return
	var feet: Vector2 = _feet(followed)
	for item: _Float in followed.floats:
		if item.settled:
			_draw_at(item, feet)


func _draw_at(item: _Float, feet: Vector2) -> void:
	var t: float = clampf(item.age_s / _tuning.float_s, 0.0, 1.0)
	var bottom: float = roundf(feet.y) - item.up_px - roundf(_tuning.float_rise_px * rise_at(t))
	item.label.position = Vector2(_left_at(item.side, feet.x, item.label.size.x), bottom - item.label.size.y)
	item.label.modulate.a = alpha_at(t) * (1.0 - floorf(item.gone_s / GO_STEP_S + 0.01) / float(GO_STEPS) if item.goes else 1.0)
	item.label.visible = true


# Where the figure's feet are drawn, in HUD pixels: the head bobs and the name tag comes and goes, and what is
# written over them would go with it.
func _feet(followed: _Followed) -> Vector2:
	return to_hud.call(followed.player.get_global_transform_with_canvas() * PlayerLook.off_of(followed.player))


# las-letras-en-su-sitio: a place for what was just born over one body, all of it as one block that rises together,
# the first on top. Right over the head, or over the bubbles, the prompt and the older floats that are there; where it
# would leave the picture or lie on a window of the HUD, under the feet by the same rule; with no room there either,
# beside the body; and with none at all it stays over it (la-carta-entera: a row each, going down where up leaves the
# picture), or is not written where the body is off the picture. It never moves the older ones, and rising by the same
# curve it never comes up to them. tu-sed-es-tuya: a friend's with no room is not written: they stand under a window of
# the HUD, and their "+9 Sed" over one's own meters read as one's own.
func _settle(followed: _Followed) -> void:
	var born: Array[_Float] = followed.floats.filter(func(item: _Float) -> bool: return not item.settled)
	if born.is_empty() or not is_instance_valid(followed.player):
		return
	var block := _Block.new()
	block.stack_px = _stack_px()
	block.rise_px = _tuning.float_rise_px
	block.rows = born.size()
	block.words = _said() + _pointed() + _names(followed) + _marks()
	for item: _Float in born:
		block.wide = maxf(block.wide, item.label.size.x)
		block.row_px = maxf(block.row_px, item.label.size.y)
	var feet: Vector2 = _feet(followed)
	block.left = left_of(feet.x, block.wide)
	var head: Vector2 = to_hud.call(followed.player.get_global_transform_with_canvas() * Vector2(0.0, _top_of(followed.player)))
	var windows: Array[Rect2] = []
	windows.assign(avoid.call())
	var over: float = roundf(head.y) - HEAD_GAP_PX
	block.bottom = over
	_clear_block(block, true)
	var crowded: bool = false
	var side: int = 0
	if not block.fits(windows):
		block.bottom = roundf(feet.y) + UNDER_GAP_PX + block.tall()
		_clear_block(block, false)
		if not block.fits(windows):
			side = _free_side(block, feet, roundf(head.y), windows + _others(followed))
			if side == 0:
				side = _free_side(block, feet, roundf(head.y), windows)
			crowded = side == 0
			if crowded:
				# la-carta-entera: over whatever is there, but not on the lines of a moment ago.
				block.bottom = over
				block.words = []
				_clear_block(block, true)
				if block.path().position.y < VIEW.position.y and VIEW.has_point(feet):
					# Off the top of the picture nobody reads it: then under them.
					block.bottom = maxf(over, VIEW.position.y + block.tall())
					_clear_block(block, false)
	# All of it off the picture it is in nobody's way, and it gives way like any other if its body comes in with it.
	var off: bool = crowded and not VIEW.has_point(feet)
	if (off and VIEW.intersects(block.path())) or (crowded and not off and _is_a_friends(followed.player)):
		for item: _Float in born:
			followed.floats.erase(item)
			followed.labels.erase(item.label)
			item.label.queue_free()
		return
	for i: int in born.size():
		var item: _Float = born[i]
		item.settled = true
		item.crowded = crowded and not off
		item.side = side
		item.up_px = roundf(feet.y) - block.bottom + (born.size() - 1 - i) * _stack_px()
		_draw_at(item, feet)


# Whether `player` is somebody else than whose meters are on show.
func _is_a_friends(player: PlayerBody) -> bool:
	var own: PlayerBody = whose.call()
	return own != null and own != player


# las-letras-en-su-sitio: the side of a body that stands at `feet` (1: its right, -1: its left) where `block` can rise
# from their height, clear of `kept_clear` and of all that is written, and puts it there; 0 with no room at either.
func _free_side(block: _Block, feet: Vector2, head_y: float, kept_clear: Array[Rect2]) -> int:
	for side: int in [1, -1] as Array[int]:
		block.left = _left_at(side, feet.x, block.wide)
		block.bottom = roundf(feet.y)
		_clear_block(block, true)
		# Higher than the head it is beside nobody.
		if block.bottom > head_y and block.fits(kept_clear):
			return side
	block.left = left_of(feet.x, block.wide)
	return 0


# Where the other bodies are drawn, in HUD pixels.
func _others(but: _Followed) -> Array[Rect2]:
	var found: Array[Rect2] = []
	for followed: _Followed in _bodies.values():
		if followed == but or not is_instance_valid(followed.player):
			continue
		var feet: Vector2 = _feet(followed)
		var head: Vector2 = to_hud.call(followed.player.get_global_transform_with_canvas() * Vector2(0.0, _top_of(followed.player)))
		found.append(Rect2(feet.x - InteractPrompt.BODY_HALF_WIDTH_PX, head.y, InteractPrompt.BODY_HALF_WIDTH_PX * 2.0, feet.y - head.y))
	return found


# The names over the other bodies: two riders side by side lose the same energy to a rock, and one's line was written on
# the other's name.
func _names(but: _Followed) -> Array[Rect2]:
	var found: Array[Rect2] = []
	for followed: _Followed in _bodies.values():
		if followed == but or not is_instance_valid(followed.player) or not _is_named(followed.player):
			continue
		var tag := followed.player.get_node(NodePath(TAG_NAME)) as NameTag
		var words: Rect2 = tag.name_rect(tag.raised_px())
		var from: Vector2 = to_hud.call(tag.get_global_transform_with_canvas() * (words.position - tag.global_position))
		found.append(Rect2(from, (to_hud.call(tag.get_global_transform_with_canvas() * (words.end - tag.global_position)) as Vector2) - from))
	return found


# Whether `player` has their name over them, or will in this same frame: the tag hears of a hurt after what floats.
func _is_named(player: PlayerBody) -> bool:
	var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag
	return tag != null and tag.label != null and (tag.visible or player.meters.health < SurvivalMeters.MAX_VALUE)


# Takes `block` up (`upwards`) or down until nothing said or offered lies on it and no older float would be met.
func _clear_block(block: _Block, upwards: bool) -> void:
	var older: Array[_Float] = []
	for followed: _Followed in _bodies.values():
		older.append_array(followed.floats.filter(func(item: _Float) -> bool: return item.settled and not item.goes))
	# Past one of them the next may be in the way.
	for _pass: int in block.words.size() + older.size() + 1:
		var was: float = block.bottom
		for plate: Rect2 in block.words:
			if plate.intersects(block.path()):
				block.bottom = floorf(plate.position.y) - HEAD_GAP_PX if upwards else ceilf(plate.end.y) + UNDER_GAP_PX + block.tall()
		for item: _Float in older:
			var row: Rect2 = _row(item.label)
			var left_px: float = _tuning.float_rise_px * (1.0 - rise_at(clampf(item.age_s / _tuning.float_s, 0.0, 1.0)))
			if block.meets(row, left_px):
				block.bottom = row.position.y - block.stack_px + block.row_px if upwards else row.end.y - left_px + block.tall()
		if block.bottom == was:
			return


# las-letras-en-su-sitio: a bubble, a prompt or a window that comes over a float, and another body that walks up with
# words of its own, find it going, where it is. One that nobody can have read yet is born again beside them, once.
func _give_way() -> void:
	var words: Array[Rect2] = []
	var taken: Array[Rect2] = []
	for followed: _Followed in _bodies.values():
		if followed.floats.is_empty():
			continue
		if words.is_empty():
			words = written() + _pointed() + _marks()
		var again: bool = false
		var a_friends: bool = _is_a_friends(followed.player)
		for item: _Float in followed.floats:
			# cada-flecha-su-nombre: written with no room for whoever was watched until now, it is on another's meters.
			item.goes = item.goes or (item.crowded and a_friends)
			if item.goes or item.crowded:
				continue
			var mine: Rect2 = item.label.get_rect().grow(-TOUCH_PX)
			var row: Rect2 = _row(item.label).grow(-TOUCH_PX)
			if words.any(func(plate: Rect2) -> bool: return plate.intersects(mine)) or taken.any(func(other: Rect2) -> bool: return other.intersects(row)):
				again = again or (item.age_s < UNREAD_S and not item.reborn)
				item.goes = true
		if again:
			for item: _Float in followed.floats:
				if item.age_s < UNREAD_S and not item.reborn:
					item.reborn = true
					item.goes = false
					item.settled = false
					item.age_s = 0.0
			_settle(followed)
		for item: _Float in followed.floats:
			taken.append(_row(item.label))


# The row a float is written in: as tall as the floats are stacked.
func _row(label: Label) -> Rect2:
	return Rect2(label.position, Vector2(label.size.x, _stack_px()))


# que-se-vea-de-lejos: how far apart the rows of floats stand: a row of the letters of now.
func _stack_px() -> float:
	return _tuning.float_stack_px + Letra.row_px() - Letra.ROW_PX[Letra.Size.NORMAL]


## el-ingles-al-dia: where a float `width` wide starts, centred on `center` and moved in when an end of it
## would fall off the view, so a player at the edge of the picture reads the whole
## "No more hallucinations". Over a body off the picture nothing is moved in: `_settle` writes such a
## line whole beside the body, or not at all.
static func left_of(center: float, width: float) -> float:
	var left: float = roundf(center - width / 2.0)
	if center < 0.0 or center > VIEW_WIDTH_PX:
		return left
	return clampf(left, 0.0, maxf(VIEW_WIDTH_PX - width, 0.0))


# Where what is `wide` starts on one `side` of a body that stands at `x` (1: its right, -1: its left), or over it (0).
static func _left_at(side: int, x: float, wide: float) -> float:
	if side == 0:
		return left_of(x, wide)
	return roundf(x) + BESIDE_PX if side > 0 else roundf(x) - BESIDE_PX - wide


## What is written over the world now, in HUD pixels: every speech bubble, the interact prompt and the
## HUD's windows the floats keep clear of. Whatever else is drawn over the world asks it too.
func written() -> Array[Rect2]:
	var found: Array[Rect2] = _said()
	found.append_array(avoid.call())
	return found


func _marks() -> Array[Rect2]:
	var found: Array[Rect2] = []
	found.assign(marked.call())
	return found


# por-encima-de-lo-dicho: the bubbles, the prompt, the calls and the friends' plates of it.
func _said() -> Array[Rect2]:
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
	found.append_array(called.call())
	return found


# las-letras-en-su-sitio: every arrow and sign at the view's edge, and what is beside it.
func _pointed() -> Array[Rect2]:
	var found: Array[Rect2] = []
	found.append_array(pointing.call())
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
# shows, else the head (as BodyMarks places the hidden mark). las-letras-en-su-sitio: or while it is about to (`_is_named`).
func _top_of(player: PlayerBody) -> float:
	var look := player.get_node_or_null(^"BodyLook") as BodyLook
	var top: float = (look.head_y() if look != null else 0.0) + PlayerLook.off_of(player).y
	var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag
	if _is_named(player):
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


# One float: its label, its age, and how far over the body's feet its foot was born.
class _Float:
	extends RefCounted

	var label: Label
	var age_s: float = 0.0
	var up_px: float = 0.0
	var settled: bool = false
	## Beside the body, for want of room over and under it: 1 on its right, -1 on its left.
	var side: int = 0
	## Born over something, for want of room: that does not send it away.
	var crowded: bool = false
	var reborn: bool = false
	## Something else is written there now: it goes, and since when.
	var goes: bool = false
	var gone_s: float = 0.0

	func _init(made: Label) -> void:
		label = made


# What was thrown, on its way: who catches it, what floats over them then, and when.
class _Thrown:
	extends RefCounted

	var to: WeakRef
	var text: String = ""
	var left_s: float = 0.0


# The floats born together, in HUD pixels: the foot of the lowest as it is born, and the way they all rise.
class _Block:
	extends RefCounted

	var left: float = 0.0
	var wide: float = 0.0
	var bottom: float = 0.0
	var row_px: float = 0.0
	var stack_px: float = 0.0
	var rise_px: float = 0.0
	var rows: int = 0
	## What is said, offered and pointed at now, and the names of the other bodies.
	var words: Array[Rect2] = []

	## From its foot at birth to its head at the end of its rise.
	func tall() -> float:
		return row_px + (rows - 1) * stack_px + rise_px

	## All it will be drawn on.
	func path() -> Rect2:
		return Rect2(left, bottom - tall(), wide, tall())

	func fits(windows: Array[Rect2]) -> bool:
		var there: Rect2 = path()
		return VIEW.grow(0.5).encloses(there) and not windows.any(func(window: Rect2) -> bool: return window.intersects(there))

	## Whether it would be written on an older float, now in `row` and `left_px` short of its place, at any time.
	func meets(row: Rect2, left_px: float) -> bool:
		if row.position.x >= left + wide or row.end.x <= left:
			return false
		var foot: float = bottom - row_px + stack_px
		return foot > row.position.y and bottom - tall() < row.end.y - left_px
