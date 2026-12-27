class_name SuertesRow
extends Label
## a-quien-le-toca (ui-shell "The hands on screen"): the line over the bag while the local player is dared
## to rock, paper, scissors or plays it: who dares and the key that takes it while the two are in reach, then the three hands with
## their keys and the seconds left. While a hand is to be chosen the three keys choose it and do nothing
## else. Never solo.

const NODE_NAME: StringName = &"SuertesRow"
const ACTIONS: Array[StringName] = [&"interact", &"use_item", &"give_item"]
const HEIGHT_PX: float = 10.0
## con-nombre-y-apellido: between this window and the item line under it, and the notice over it.
const GAP_PX: float = 2.0
const HUD_WIDTH_PX: float = 640.0

var hud: RunHud = null
var _held_body: PlayerBody = null


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_color_override(&"font_color", HudStyle.CREAM)
	add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
	add_theme_constant_override(&"outline_size", 2)
	visible = false


func _ready() -> void:
	add_theme_stylebox_override(&"normal", hud.strip.item_line_panel.get_theme_stylebox(&"panel"))


func _keeper() -> Suertes:
	return Suertes.of(hud.session) if hud != null and is_instance_valid(hud) and is_instance_valid(hud.session) else null


## Whether the three keys choose a hand now.
func choosing() -> bool:
	var keeper := _keeper()
	return keeper != null and keeper.against != 0 and keeper.chosen == Suertes.NONE and keeper.choose_left_s > 0.0 and hud.input_open()


## What the line says now, or "".
func line(text: HudText, locale: String) -> String:
	var keeper := _keeper()
	if keeper == null:
		return ""
	if keeper.against != 0:
		if keeper.choose_left_s <= 0.0:
			return ""
		if keeper.chosen != Suertes.NONE:
			return text.line(&"suertes_waits", locale) % hud.session.player_name(keeper.against)
		var keys: Array[String] = []
		for action: StringName in ACTIONS:
			keys.append(InputLabels.label_for(action, hud.device, text, locale))
		return text.line(&"suertes_hands", locale) % keys + "  %d" % ceili(keeper.choose_left_s)
	# Out of reach the give key throws or sets down again, as the item line says, until they stand together.
	if keeper.dared_by != 0 and keeper.may_play(hud.local_peer) and hud.strip.give_receiver() != null:
		return text.line(&"suertes_dared", locale) % [hud.session.player_name(keeper.dared_by), InputLabels.label_for(&"give_item", hud.device, text, locale)]
	return ""


func _process(_delta: float) -> void:
	var says: String = line(HudText.load_default(), CoopSession.locale_of(hud.session)) if _keeper() != null else ""
	if visible and says.is_empty():
		hud.notice.stand_over(INF)
	visible = not says.is_empty()
	text = says
	if visible:
		Letra.dress(self)
		size = get_combined_minimum_size()
		var under: float = hud.strip.item_line_panel.position.y if hud.strip.item_line_panel.visible else hud.strip.strip_rect().position.y
		position = Vector2(roundf((HUD_WIDTH_PX - size.x) * 0.5), under - GAP_PX - size.y)
		hud.notice.stand_over(position.y - GAP_PX)
	# The press that chose does nothing else either: the keys come back once let go.
	_hold_keys(choosing() or (_held_body != null and ACTIONS.any(func(action: StringName) -> bool: return Input.is_action_pressed(action))))


# The press goes to the hand, not to what the player stands by.
func _hold_keys(on: bool) -> void:
	hud.strip.hands_taken = on
	if on == (_held_body != null):
		return
	if on:
		_held_body = hud.session.body(hud.local_peer)
		_held_body.hold_interact(self)
	else:
		if is_instance_valid(_held_body):
			_held_body.release_interact(self)
		_held_body = null


func _exit_tree() -> void:
	if is_instance_valid(_held_body):
		_held_body.release_interact(self)


func _input(event: InputEvent) -> void:
	# primero-lo-que-pasa: the press that gets this player up shows no hand.
	if event.is_echo() or not choosing() or PlayerInput.is_to_get_up(event, hud.session.body(hud.local_peer)):
		return
	for hand: int in ACTIONS.size():
		if event.is_action_pressed(ACTIONS[hand]):
			_keeper().choose(hand)
			get_viewport().set_input_as_handled()
			return
