class_name MenuSounds
extends Node
## los-avisos: one under the game's shell, for as long as the game runs. It hears what the player does in every
## menu without any screen knowing: it hooks the buttons, sliders, windows and papers as they come into the tree
## (SceneTree.node_added), so a new screen has its sounds the day it is made.
## - Of what happens in a frame only one thing is heard, the one that says most: the paper unfolding and not the
##   button that asked for it, nothing when the screen plays a sound of its own.
## - It plays on voices the solo pause does not freeze (AudioManager.play_ui).
## It reads the interface and changes nothing.

## How much each kind of sound says, the least first.
enum Weight {
	MOVE,
	PRESS,
	WINDOW,
	BACK,
	PAPER,
}

var tuning: MenuSoundTuning = null
## Where the sounds go: the AudioManager service unless a test hands it its own.
var audio: Node = null
## Sounds played, in order (tests read them).
var played: Array[StringName] = []
## Seconds, for how long ago the highlight was moved; tests replace it.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0

var _asked: StringName = &""
var _weight: int = -1
var _hushed: bool = false
var _steered_s: float = -INF
var _run_menu_open: bool = false
var _lobby: LobbyScreen = null
var _aboard: int = -1
var _summary: SummaryScreen = null
# When the card of the summary on the screen was first in sight, the prizes still to be heard, and when the next is.
# Prizes that came out and are still to be heard, how many came out, and how many of the small ones were heard.
var _prizes: Array[StringName] = []
var _prizes_seen: int = 0
var _next_prize_s: float = -INF
var _rung: int = 0
var _level_told: bool = false


func _init() -> void:
	name = "MenuSounds"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	if tuning == null:
		tuning = MenuSoundTuning.standard()
	get_tree().node_added.connect(_on_added)
	var out: Node = _out()
	if out.has_signal(&"sfx_played"):
		out.connect(&"sfx_played", _on_played)
	_hook_all(get_parent() if get_parent() != null else self)


func _process(_delta: float) -> void:
	step()


## One frame: what was asked for since the last is heard, if anything.
func step() -> void:
	_step_lobby()
	_step_summary()
	if _weight >= 0 and not _hushed and not _asked.is_empty():
		_play(_asked)
	_asked = &""
	_weight = -1
	_hushed = false


## The shell: a run starts for this peer.
func trip_begins() -> void:
	_play(tuning.begin_id)


# --- what the player does -------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_steered_s = clock.call()
		return
	if event.is_echo() or not event.is_pressed():
		return
	for action: StringName in [&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev"]:
		if event.is_action_pressed(action, true):
			_steered_s = clock.call()
			return
	# Back, with a menu on the screen: in play nothing has the focus.
	if event.is_action_pressed(&"ui_cancel") and get_viewport().gui_get_focus_owner() != null:
		_ask(tuning.back_id, Weight.BACK)


func _hook_all(node: Node) -> void:
	_on_added(node)
	for child: Node in node.get_children(true):
		_hook_all(child)


func _on_added(node: Node) -> void:
	if node is BaseButton:
		_hook_button(node as BaseButton)
	elif node is Slider:
		_hook(node, &"value_changed", _on_slid.bind(node))
	elif node is HudHoldPanel:
		_hook(node, &"opened", _on_window)
		# The dominoes lock's dials tick for themselves (HandSounds).
		if not node is DominoDialPanel:
			_hook(node, &"moved", _on_window_moved)
		_hook(node, &"chosen", _on_window_chosen)
		_hook(node, &"dismissed", _on_back)
	elif node is MapPage:
		_ask(tuning.map_open_id, Weight.PAPER)
		_hook(node, &"tree_exiting", _on_map_folded)
	elif node is LibretaPage:
		_ask(tuning.page_id, Weight.PAPER)
	elif node is PauseMenu:
		_run_menu_open = false
		_hook(node, &"visibility_changed", _on_run_menu.bind(node))
	elif node is LobbyScreen:
		_lobby = node as LobbyScreen
		_aboard = -1
	elif node is SummaryScreen:
		_summary = node as SummaryScreen
		_prizes.clear()
		_prizes_seen = 0
		_rung = 0
		_next_prize_s = -INF
		_level_told = false


func _hook_button(button: BaseButton) -> void:
	var own: Variant = tuning.by_name.get(button.name)
	if own != null:
		_hook(button, &"pressed", _on_named.bind(own as StringName))
	elif button is OptionButton:
		_hook(button, &"pressed", _on_pressed)
		_hook(button, &"item_selected", _on_picked)
	elif button.toggle_mode:
		_hook(button, &"toggled", _on_toggled.bind(button))
	else:
		_hook(button, &"pressed", _on_pressed)
	_hook(button, &"focus_entered", _on_highlight.bind(button))
	_hook(button, &"mouse_entered", _on_highlight.bind(button))


func _hook(node: Node, signal_name: StringName, heard: Callable) -> void:
	if not node.is_connected(signal_name, heard):
		node.connect(signal_name, heard)


func _on_highlight(button: BaseButton) -> void:
	if not button.disabled and float(clock.call()) - _steered_s <= tuning.move_within_s:
		_ask(tuning.move_id, Weight.MOVE)


func _on_pressed() -> void:
	_ask(tuning.press_id, Weight.PRESS)


func _on_picked(_index: int) -> void:
	_ask(tuning.toggle_id, Weight.PRESS)


# A switch also turns when a screen fills it in: only one the player can be on is heard.
func _on_toggled(_on: bool, button: BaseButton) -> void:
	if button.has_focus() or button.is_hovered():
		_ask(tuning.toggle_id, Weight.PRESS)


func _on_slid(_value: float, slider: Slider) -> void:
	if slider.has_focus():
		_ask(tuning.slide_id, Weight.PRESS)


# A named button: its own sound, or none (what it opens is heard).
func _on_named(id: StringName) -> void:
	_ask(id, Weight.BACK if id == tuning.back_id else Weight.PRESS)


func _on_back() -> void:
	_ask(tuning.back_id, Weight.BACK)


func _on_window() -> void:
	_ask(tuning.choice_id, Weight.WINDOW)


func _on_window_moved() -> void:
	_ask(tuning.move_id, Weight.MOVE)


func _on_window_chosen() -> void:
	_ask(tuning.press_id, Weight.PRESS)


func _on_map_folded() -> void:
	_ask(tuning.map_close_id, Weight.PAPER)


# The run menu opens on a key and shuts on one: neither presses a button.
func _on_run_menu(menu: PauseMenu) -> void:
	if menu.visible == _run_menu_open:
		return
	_run_menu_open = menu.visible
	if menu.visible:
		_ask(tuning.press_id, Weight.PRESS)
	else:
		_ask(tuning.back_id, Weight.BACK)


# --- the lobby ------------------------------------------------------------------------------------

func _step_lobby() -> void:
	if not is_instance_valid(_lobby) or not _lobby.is_node_ready() or _lobby.is_queued_for_deletion():
		return
	var now: int = _lobby.rows().size()
	if now == _aboard:
		return
	# The first count is who was there already.
	if _aboard > 0:
		_play(tuning.seat_in_id if now > _aboard else tuning.seat_out_id)
	_aboard = now


# --- the summary ----------------------------------------------------------------------------------

# Each thing the run won as its row comes out (an ending's scene goes first), and a higher level after them.
func _step_summary() -> void:
	if not is_instance_valid(_summary) or _summary.is_queued_for_deletion() or _summary.summary == null:
		return
	var won: Array[RunPrize] = _summary.summary.prizes
	while _prizes_seen < mini(_summary.prizes_shown(), won.size()):
		_prizes.append(tuning.sound_of(won[_prizes_seen]))
		_prizes_seen += 1
	var now: float = clock.call()
	if now < _next_prize_s:
		return
	if not _prizes.is_empty():
		var id: StringName = _prizes.pop_front()
		# Each a little higher than the last; the big one as it is.
		_play(id, 1.0 + tuning.prize_step * _rung if id == tuning.prize_id else 1.0)
		_rung += 1 if id == tuning.prize_id else 0
		_next_prize_s = now + (tuning.level_after_s if _prizes_seen == won.size() and _prizes.is_empty() else tuning.prize_gap_s)
	elif not _level_told and _prizes_seen == won.size() and _summary.panel.is_visible_in_tree():
		_level_told = true
		if _summary.summary.experiencia_after > maxi(_summary.summary.experiencia_before, 0):
			_play(tuning.prize_big_id)


# --- out ------------------------------------------------------------------------------------------

func _ask(id: StringName, weight: int) -> void:
	if weight > _weight:
		_asked = id
		_weight = weight


func _on_played(id: StringName) -> void:
	if tuning.spoken_for.has(id):
		_hushed = true


func _play(id: StringName, pitch: float = 1.0) -> void:
	if id.is_empty():
		return
	played.append(id)
	_out().call(&"play_ui", id, pitch)


func _out() -> Node:
	return audio if audio != null else AudioManager
