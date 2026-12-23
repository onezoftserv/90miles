class_name AnimaControl
extends Control
## anima (ui-shell "Ánima keys"): the dead local player's hands. While they watch a teammate as one
## of the dead (never while only waiting on the shore, never solo), three keys ask the host for the
## three things an ánima may do, at the spot they look at: interact points, use warns, give nudges.
## The spot is the mouse's place in the world on a keyboard, or the walk stick's lean from the
## watched teammate on a gamepad, kept within reach of that teammate. It also shows one hint line
## over the watching line, with each key dimmed by nothing: the host alone keeps the cooldowns, and
## an ask too soon is simply not answered. It sends asks and draws its own cursor; nothing else.
## las-teclas-del-anima: the hint, and the line over it that says whether they come back, each stand on the
## plate of the bag's line (hidden for the dead) and draw their keys as key caps.

const NODE_NAME: StringName = &"AnimaControl"
const ACTIONS: Array[StringName] = [&"interact", &"use_item", &"give_item"]
## de-cangrejo: the key that turns the ánima into a crab and back, and what the three keys ask as one.
const CRAB_ACTION: StringName = &"attack"
const CRAB_ASKS: Array[Cangrejos.Ask] = [Cangrejos.Ask.CARRY, Cangrejos.Ask.SNAP, Cangrejos.Ask.JOKE]
const WALK_AGAIN_S: float = 0.1
## Between the watching panel and the hint's plate, and between that and the plate over it.
const PLATE_GAP_PX: float = 2.0

var hud: RunHud = null
var tuning: AnimaTuning = AnimaTuning.standard()
## The asks sent, newest last: [act, at] (tests read it).
var asked: Array[Array] = []

var _hint: Label = Label.new()
# el-que-vuelve: whether the local player comes back at the next landing.
var _returns: Label = Label.new()
var _toward: Vector2 = Vector2.ZERO
var _walk_in_s: float = 0.0


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_hint.name = &"Hint"
	_returns.name = &"Returns"
	for label: Label in [_hint, _returns]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_color_override(&"font_color", HudStyle.CREAM)
		label.add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
		label.add_theme_constant_override(&"outline_size", 2)
		label.visible = false
		if hud != null:
			label.add_theme_stylebox_override(&"normal", hud.strip.item_line_panel.get_theme_stylebox(&"panel"))
		label.add_to_group(RunHud.AVOID_GROUP)
		add_child(label)


## Whether the local player is an ánima now: dead, in co-op, and watching a living teammate.
func active() -> bool:
	if hud == null or not is_instance_valid(hud) or hud.solo or not is_instance_valid(hud.session):
		return false
	var own: PlayerBody = hud.spectate.own
	if not is_instance_valid(own) or own.meters == null or not own.meters.dead:
		return false
	return hud.spectate.active()


## de-cangrejo: whether the local player walks as a crab now.
func as_crab() -> bool:
	return active() and _crabs().has(hud.local_peer)


func _crabs() -> Cangrejos:
	return Cangrejos.of(hud.session)


## The spot the ánima looks at, in session coordinates: `wanted` (a global position) kept within
## reach of the watched teammate.
func spot(wanted: Vector2) -> Vector2:
	var watched: PlayerBody = hud.spectate.watched()
	if watched == null:
		return Vector2.ZERO
	var reach_px: float = tuning.reach_tiles * Anima.TILE_PX
	var lean: Vector2 = (wanted - watched.global_position).limit_length(reach_px)
	return hud.session.to_local(watched.global_position + lean)


## The Anima.Act `event` presses, or -1.
static func act_of(event: InputEvent) -> int:
	if event is InputEventJoypadMotion:
		return -1
	for act: int in ACTIONS.size():
		if event.is_action_pressed(ACTIONS[act]):
			return act
	return -1


## Asks the host to do `act` at the spot looked at now. Returns whether an ask was sent.
func ask(act: int) -> bool:
	if not active() or not Anima.is_act(act):
		return false
	if as_crab():
		_crabs().ask(CRAB_ASKS[act])
		return true
	var at: Vector2 = spot(_wanted())
	asked.append([act, at])
	hud.session.ask_anima(act, at)
	return true


## The hint line for `device` in `locale`.
func hint_text(device: InputLabels.Device, text: HudText, locale: String) -> String:
	var keys: Array[String] = []
	for action: StringName in ACTIONS:
		keys.append(InputLabels.label_for(action, device, text, locale))
	if as_crab():
		keys.append(InputLabels.label_for(CRAB_ACTION, device, text, locale))
		return text.line(&"crab_keys_full" if _crabs().carries(hud.local_peer) else &"crab_keys", locale) % keys
	return tuning.hint(locale) % keys


## el-que-vuelve: what the dead player reads of coming back, in `locale`; de-cangrejo: and the key to walk
## as a crab meanwhile.
func returns_text(text: HudText, locale: String) -> String:
	var waits: bool = ComeBack.waits(hud.spectate.own) and ComeBack.has_landing(hud.session)
	var line: String = text.line(&"returns_next" if waits else &"returns_no_more", locale)
	if as_crab() or not _crabs().may_come(hud.local_peer):
		return line
	return line + "  " + text.line(&"crab_come", locale) % InputLabels.label_for(CRAB_ACTION, hud.device, text, locale)


func hint_shown() -> bool:
	return _hint.visible


func _process(delta: float) -> void:
	var on: bool = active() and hud.input_open()
	_step_crab(delta, on)
	var view: AnimaView = AnimaView.of(hud.session) if hud != null and is_instance_valid(hud) else null
	if view != null:
		view.cursor_shown = on and not as_crab()
		if on:
			view.cursor_at = spot(_wanted())
	if _hint.visible != on:
		_hint.visible = on
		_returns.visible = on
	if not on:
		return
	var text := HudText.load_default()
	var locale: String = CoopSession.locale_of(hud.session)
	_hint.text = hint_text(hud.device, text, locale)
	_returns.text = returns_text(text, locale)
	var top: float = hud.watching_panel.position.y
	for label: Label in [_hint, _returns]:
		# As wide as its words, in the middle of the watching line.
		label.size = label.get_minimum_size()
		top -= label.size.y + PLATE_GAP_PX
		label.position = Vector2(roundf(hud.watching_panel.position.x + (hud.watching_panel.size.x - label.size.x) * 0.5), top)


# de-cangrejo: the key, the walk (said again while it lasts) and whose view it is.
func _step_crab(delta: float, on: bool) -> void:
	if hud == null or not is_instance_valid(hud) or not is_instance_valid(hud.session) or hud.spectate == null:
		return
	var crab: bool = as_crab()
	hud.spectate.crab = _crabs().looks[hud.local_peer] if crab else null
	if on and Input.is_action_just_pressed(CRAB_ACTION):
		_crabs().ask(Cangrejos.Ask.GO if crab else Cangrejos.Ask.COME, hud.session.peer_of(hud.spectate.watched()))
	if not crab:
		_toward = Vector2.ZERO
		return
	var toward: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down") if on else Vector2.ZERO
	_walk_in_s -= delta
	if toward != _toward or (_walk_in_s <= 0.0 and toward != Vector2.ZERO):
		_toward = toward
		_walk_in_s = WALK_AGAIN_S
		_crabs().walk(toward)


func _input(event: InputEvent) -> void:
	if not active() or not hud.input_open():
		return
	var act: int = act_of(event)
	if act >= 0 and ask(act):
		get_viewport().set_input_as_handled()


# Where the player means, as a global position: the mouse on a keyboard, the walk stick's lean
# from the watched teammate on a gamepad.
func _wanted() -> Vector2:
	var watched: PlayerBody = hud.spectate.watched()
	if watched == null:
		return Vector2.ZERO
	if hud.device == InputLabels.Device.KEYBOARD:
		return watched.get_global_mouse_position()
	var lean: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return watched.global_position + lean * tuning.reach_tiles * Anima.TILE_PX
