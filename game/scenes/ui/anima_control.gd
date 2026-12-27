class_name AnimaControl
extends Control
## anima (ui-shell "Ánima keys"): the dead local player's hands. While they watch a teammate as one
## of the dead, or alive from the next shore (desde-la-otra-orilla; never solo), three keys ask the host for the
## three things an ánima may do, at the spot they look at: interact points, use warns, give nudges.
## The spot is the mouse's place in the world on a keyboard, or the walk stick's lean from the
## watched teammate on a gamepad, kept within reach of that teammate. It also shows one hint line
## over the watching line, with each key dimmed by nothing: the host alone keeps the cooldowns, and
## an ask too soon is simply not answered. It sends asks and draws its own cursor; nothing else.
## con-nombre-y-apellido: the hint and the line about coming back stand in a window as wide as they are, on
## the watching panel's, with the keys as caps.
## quien-mira-se-entera: the notices stand over that window.

## un-no-tambien-se-oye: the ánima asks the host for `act` (Anima.Act), told first: a host has its answer at once. A crab's
## claws are the same warning, and answered the same way. For a sound.
signal asks(act: int)

const NODE_NAME: StringName = &"AnimaControl"
const ACTIONS: Array[StringName] = [&"interact", &"use_item", &"give_item"]
## de-cangrejo: the key that turns the ánima into a crab and back, and what the three keys ask as one.
const CRAB_ACTION: StringName = &"attack"
const CRAB_ASKS: Array[Cangrejos.Ask] = [Cangrejos.Ask.CARRY, Cangrejos.Ask.SNAP, Cangrejos.Ask.JOKE]
## seguir-sin: the key that asks to go on without a friend who is away from the keyboard.
const GO_ON_ACTION: StringName = &"rest"
const WALK_AGAIN_S: float = 0.1
## How far short of the host's reach a spot stays, in tiles: on the very edge the host, for whom the friend stands a
## step further on, would refuse it without a word.
const EDGE_TILES: float = 0.5
## The window's foot over the watching panel's top.
const GAP_PX: float = 2.0
## quien-mira-se-entera: the notice's foot over this window's top; the two frames take 3 px of it.
const NOTICE_GAP_PX: float = 5.0

var hud: RunHud = null
var tuning: AnimaTuning = AnimaTuning.standard()
## The asks sent, newest last: [act, at] (tests read it).
var asked: Array[Array] = []

## The window with both lines.
var panel: PanelContainer = PanelContainer.new()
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
	panel.name = &"Panel"
	panel.theme_type_variation = &"HudPanelThin"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.visible = false
	add_child(panel)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override(&"separation", 3)
	panel.add_child(lines)
	for label: Label in [_returns, _hint]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lines.add_child(label)


## Whether the local player may help so now: dead or waiting on the next shore, in co-op, and watching a
## living teammate.
func active() -> bool:
	if hud == null or not is_instance_valid(hud) or hud.solo or not is_instance_valid(hud.session):
		return false
	var own: PlayerBody = hud.spectate.own
	# Under the host-lost screen the body is already gone: a freed one can't go into a typed argument.
	return is_instance_valid(own) and Anima.may_help(own) and hud.spectate.active()


## desde-la-otra-orilla: whether they do it alive, from the next shore: no crab, and nothing about coming back.
func from_afar() -> bool:
	return active() and Anima.waits_ashore(hud.spectate.own)


## de-cangrejo: whether the local player walks as a crab now.
func as_crab() -> bool:
	return active() and _crabs().has(hud.local_peer)


## Whether the crab's key does anything now: it makes one, or ends it.
func offers_crab() -> bool:
	return active() and (as_crab() or _crabs().may_come(hud.local_peer))


func _crabs() -> Cangrejos:
	return Cangrejos.of(hud.session)


## The spot the ánima looks at, in session coordinates: `wanted` (a global position) kept within
## reach of the watched teammate.
func spot(wanted: Vector2) -> Vector2:
	var watched: PlayerBody = hud.spectate.watched()
	if watched == null:
		return Vector2.ZERO
	var reach_px: float = (tuning.reach_tiles - EDGE_TILES) * Anima.TILE_PX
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
		if CRAB_ASKS[act] == Cangrejos.Ask.SNAP:
			asks.emit(Anima.Act.WARN)
		_crabs().ask(CRAB_ASKS[act])
		return true
	var at: Vector2 = spot(_wanted())
	asked.append([act, at])
	asks.emit(act)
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
	return tuning.hint(locale, from_afar()) % keys


## el-que-vuelve: what the dead player reads of coming back, in `locale`; de-cangrejo: and the key to walk
## as a crab meanwhile.
func returns_text(text: HudText, locale: String) -> String:
	var waits: bool = ComeBack.waits(hud.spectate.own) and ComeBack.has_landing(hud.session)
	var line: String = text.line(&"returns_next" if waits else &"returns_no_more", locale)
	if as_crab() or not _crabs().may_come(hud.local_peer):
		return line
	return line + "  " + text.line(&"crab_come", locale) % InputLabels.label_for(CRAB_ACTION, hud.device, text, locale)


## seguir-sin: what whoever waits on the next shore reads of going on without a friend who is away, or "".
func go_on_text(locale: String) -> String:
	return LunaCall.offer(SeguirSin.of(hud.session), hud.local_peer, HudText.load_default(), locale, hud.device)


## seguir-sin: whether that key does anything now.
func offers_go_on() -> bool:
	return from_afar() and SeguirSin.of(hud.session).may_ask(hud.local_peer)


func hint_shown() -> bool:
	return panel.visible


func _process(delta: float) -> void:
	var on: bool = active() and hud.input_open()
	_step_crab(delta, on)
	var view: AnimaView = AnimaView.of(hud.session) if hud != null and is_instance_valid(hud) else null
	if view != null:
		view.cursor_shown = on and not as_crab()
		if on:
			view.cursor_at = spot(_wanted())
	if panel.visible and not on:
		hud.notice.stand_over(INF)
	panel.visible = on
	if not on:
		return
	Letra.dress(_hint)
	Letra.dress(_returns)
	_hint.text = hint_text(hud.device, HudText.load_default(), CoopSession.locale_of(hud.session))
	_returns.text = go_on_text(CoopSession.locale_of(hud.session)) if from_afar() else returns_text(HudText.load_default(), CoopSession.locale_of(hud.session))
	_returns.visible = not _returns.text.is_empty()
	var under: Control = hud.watching_panel
	panel.size = panel.get_combined_minimum_size()
	panel.position = Vector2(under.position.x + (under.size.x - panel.size.x) / 2.0, under.position.y - GAP_PX - panel.size.y).round()
	hud.notice.stand_over(panel.position.y - NOTICE_GAP_PX)


# de-cangrejo: the key, the walk (said again while it lasts) and whose view it is.
func _step_crab(delta: float, on: bool) -> void:
	if hud == null or not is_instance_valid(hud) or not is_instance_valid(hud.session) or hud.spectate == null:
		return
	var crab: bool = as_crab()
	hud.spectate.crab = _crabs().looks[hud.local_peer] if crab else null
	if on and not from_afar() and Input.is_action_just_pressed(CRAB_ACTION):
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
	# seguir-sin: whether anybody is away is the keeper's to say.
	if from_afar() and event.is_action_pressed(GO_ON_ACTION) and (not event is InputEventJoypadMotion or Input.is_action_just_pressed_by_event(GO_ON_ACTION, event)):
		SeguirSin.of(hud.session).ask()
		get_viewport().set_input_as_handled()
		return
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
