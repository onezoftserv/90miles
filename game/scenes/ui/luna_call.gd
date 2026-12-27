class_name LunaCall
extends CanvasLayer
## seguir-sin (ui-shell "Called back to the game"): what a player who left the keyboard finds on their screen. While
## the others ask to go on: a window over everything, the pause menu too, that asks whether they are still there,
## with the seconds, a bell and a taskbar that blinks. Once they have been taken along: what happened, in plain words,
## until they are back and have had time to read it. It also hears every key, button, touch and mouse move of this
## peer, whatever window it goes to, for the count of who is away (IdleWatch). Solo has none.

enum Shows { NOTHING, CALL, BROUGHT }

const NODE_NAME: StringName = &"LunaCall"
## Over the pause menu (10).
const LAYER: int = 11
const WIDE_PX: float = 260.0
const TOP_PX: float = 120.0
const BELL_EVERY_S: float = 6.0
const BELL: StringName = &"rite_bell"
## suena-y-tiembla: how long a phone shakes with each stroke of it.
const BUZZ_S: float = 0.5
## How long the word of what happened stays from the first thing they press.
const READ_S: float = 8.0
## A mouse that moves less than this in one go is a table that shook.
const MOUSE_PX: float = 3.0
const STICK: float = 0.5

var hud: RunHud = null
var shows: Shows = Shows.NOTHING

var panel: PanelContainer = PanelContainer.new()
var title: Label = Label.new()
var words: Label = Label.new()
var _bell_in_s: float = 0.0
# Seconds left to read, once they are back; INF before that.
var _read_s: float = INF


func _init() -> void:
	name = NODE_NAME
	layer = LAYER


func _ready() -> void:
	panel.theme_type_variation = &"HudPanel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size.x = WIDE_PX
	panel.visible = false
	add_child(panel)
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(rows)
	for label: Label in [title, words]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rows.add_child(label)
	title.add_theme_color_override(&"font_color", HudStyle.CREAM)
	var keeper: SeguirSin = SeguirSin.of(hud.session)
	keeper.called.connect(_on_called)
	keeper.called_off.connect(_on_called_off)
	keeper.brought.connect(_on_brought)


## What the friends who wait read over their keys, or "": the key that asks to go on, or the seconds of a call.
static func offer(keeper: SeguirSin, own: int, text: HudText, locale: String, device: InputLabels.Device) -> String:
	if not keeper.calling.is_empty():
		return text.line(&"go_on_calling", locale) % [_said(keeper, keeper.calling, locale), ceili(keeper.left_s)]
	if not keeper.may_ask(own):
		return ""
	return text.line(&"go_on_offer", locale) % [InputLabels.label_for(AnimaControl.GO_ON_ACTION, device, text, locale), _said(keeper, keeper.absent(), locale)]


static func _said(keeper: SeguirSin, peers: Array[int], locale: String) -> String:
	var names := PackedStringArray()
	for peer_id: int in peers:
		names.append(keeper.session.player_name(peer_id))
	return RouteStay.said(names, locale)


## Whether `event` means that somebody is at the keys.
static func is_somebody(event: InputEvent) -> bool:
	if event is InputEventMouseMotion:
		return (event as InputEventMouseMotion).relative.length() >= MOUSE_PX
	if event is InputEventJoypadMotion:
		return absf((event as InputEventJoypadMotion).axis_value) >= STICK
	return event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventScreenTouch or event is InputEventScreenDrag


func _input(event: InputEvent) -> void:
	if not is_somebody(event) or hud == null or not is_instance_valid(hud.session):
		return
	SeguirSin.of(hud.session).here()
	if shows == Shows.BROUGHT and _read_s == INF:
		_read_s = READ_S
	# The key that answers is not one that drops what is in hand.
	if shows == Shows.CALL and not event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if shows == Shows.NOTHING or hud == null or not is_instance_valid(hud.session):
		return
	if shows == Shows.CALL:
		_bell_in_s -= delta
		if _bell_in_s <= 0.0:
			_bell_in_s = BELL_EVERY_S
			PromiseMark.play_cue(BELL)
			# suena-y-tiembla: a phone left on a table is felt across the room.
			if TouchNames.on:
				PadShake.shake(Vector2.ONE, BUZZ_S)
	elif _read_s != INF:
		_read_s -= delta
		if _read_s <= 0.0:
			_show(Shows.NOTHING)
			return
	_write()


func _write() -> void:
	var text: HudText = HudText.load_default()
	var locale: String = CoopSession.locale_of(hud.session)
	if shows == Shows.CALL:
		var keeper: SeguirSin = SeguirSin.of(hud.session)
		title.text = text.line(&"luna_call", locale)
		words.text = Habla.said(text.line(&"luna_call_words", locale) % [_said(keeper, _waiting(), locale), ceili(keeper.left_s)], Habla.woman)
	else:
		title.text = Habla.said(text.line(&"luna_brought", locale), Habla.woman)
		words.text = Habla.said(text.line(&"luna_brought_words", locale), Habla.woman)
	panel.size = Vector2(WIDE_PX, 0.0)
	panel.position = Vector2((panel.get_viewport_rect().size.x - WIDE_PX) / 2.0, TOP_PX).round()


func _waiting() -> Array[int]:
	var there: Array[int] = []
	for peer_id: int in hud.session.peer_ids():
		if Anima.waits_ashore(hud.session.body(peer_id)):
			there.append(peer_id)
	return there


func _show(what: Shows) -> void:
	shows = what
	panel.visible = what != Shows.NOTHING
	if panel.visible:
		_write()


func _on_called(peers: Array[int], _by: int) -> void:
	if not peers.has(hud.local_peer):
		return
	_bell_in_s = 0.0
	_show(Shows.CALL)
	get_window().request_attention()


func _on_called_off(back: int) -> void:
	if shows == Shows.CALL:
		_show(Shows.NOTHING)
	elif back != 0 and back != hud.local_peer:
		hud.notice.show_line(HudText.load_default().line(&"go_on_back", CoopSession.locale_of(hud.session)) % hud.session.player_name(back), HudNotice.AUTO_S, HudNotice.Priority.ALERT)


func _on_brought(peers: Array[int]) -> void:
	if peers.has(hud.local_peer):
		_read_s = INF
		_show(Shows.BROUGHT)
	elif shows == Shows.CALL:
		_show(Shows.NOTHING)
