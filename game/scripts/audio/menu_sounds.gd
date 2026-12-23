class_name MenuSounds
extends Node
## los-avisos: one under the game's shell, for as long as the game runs. It hears what the player does in every
## menu without any screen knowing: it hooks the buttons, sliders, windows and papers as they come into the tree
## (SceneTree.node_added), so a new screen has its sounds the day it is made.
## - Of what happens in a frame only one thing is heard, the one that says most: the paper unfolding and not the
##   button that asked for it, nothing when the screen plays a sound of its own.
## - It plays on voices the solo pause does not freeze (AudioManager.play_ui).
## - los-menus-contestan: what no button says, a screen does (`say`): refused, nobody answers, kept. A line of the
##   landing card, the storyteller's card and a note put down are heard as they are seen.
## It reads the interface and changes nothing.

## How much each kind of sound says, the least first.
enum Weight {
	MOVE,
	PRESS,
	TURN,
	WINDOW,
	BACK,
	PAPER,
	SAID,
}

const WAYS: Array[StringName] = [&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev"]

# The one that listens, for the screens that have something to say.
static var _listening: MenuSounds = null

var tuning: MenuSoundTuning = null
## Where the sounds go: the AudioManager service unless a test hands it its own.
var audio: Node = null
## Sounds played, in order (tests read them).
var played: Array[StringName] = []
## Seconds, for how long ago the highlight was moved; tests replace it.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0
## The look the player of this machine wears in the run, whose instrument they talk with.
var own_look: Callable = func() -> int: return 0

var _asked: StringName = &""
var _asked_pitch: float = 1.0
var _weight: int = -1
var _hushed: bool = false
var _steered_s: float = -INF
var _moved_s: float = -INF
# A direction was pressed with something lit to move from: the stick that walks the player is no such thing.
var _in_menu: bool = false
var _run_menu_open: bool = false
var _lobby: LobbyScreen = null
var _aboard: int = -1
# How everybody aboard was last seen dressed, and by seat when a new look not yet told was put on.
var _looks: PackedStringArray = []
var _changed_s: Dictionary[int, float] = {}
# The landing card on the screen, and how many of its lines were heard.
var _ending: LibretaEnding = null
var _lines: int = 0
var _in_scene: bool = false
# The storyteller's card that waits its turn, since when, and when something that has a name was last heard.
var _card: NoteLabel = null
var _card_s: float = 0.0
var _named_s: float = -INF
# The loops that are up.
var _loops: Dictionary[StringName, bool] = {}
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


func _enter_tree() -> void:
	_listening = self


func _exit_tree() -> void:
	if _listening == self:
		_listening = null


## A screen: what happened on it that no button of its own says. In its frame it is heard instead of the press.
static func say(what: MenuSoundTuning.Said) -> void:
	if is_instance_valid(_listening) and _listening.tuning != null:
		_listening._ask(_listening.tuning.said_id(what), Weight.SAID)


func _ready() -> void:
	if tuning == null:
		tuning = MenuSoundTuning.standard()
	get_tree().node_added.connect(_on_added)
	var out: Node = _out()
	if out.has_signal(&"sfx_played"):
		out.connect(&"sfx_played", _on_played)
	if out.has_signal(&"loop_level_set"):
		out.connect(&"loop_level_set", _on_loop)
	_hook_all(get_parent() if get_parent() != null else self)


func _process(_delta: float) -> void:
	step()


## One frame: what was asked for since the last is heard, if anything.
func step() -> void:
	_step_lobby()
	_step_ending()
	_step_card()
	_step_summary()
	if _weight >= 0 and not _hushed and not _asked.is_empty():
		_play(_asked, _asked_pitch)
	_asked = &""
	_weight = -1
	_hushed = false


## The shell: a run starts for this peer.
func trip_begins() -> void:
	# The last run's loops went with it, and nobody said so.
	_loops.clear()
	_play(tuning.begin_id)


# --- what the player does -------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_steered_s = clock.call()
		return
	if event.is_echo() or not event.is_pressed():
		return
	for action: StringName in WAYS:
		if event.is_action_pressed(action, true):
			# With nothing lit it is the player who walks.
			_in_menu = get_viewport().gui_get_focus_owner() != null
			if _in_menu:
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
	elif node is SignNote:
		_hook(node, &"opened", _on_note_opened)
		_hook(node, &"closed", _on_note_shut)
	elif node is NoteLabel:
		_hook(node, &"shown", _on_card.bind(node).unbind(1))
	elif node is LibretaEnding:
		_ending = node as LibretaEnding
		_lines = 0
		_in_scene = false
	elif node is CraftList:
		_hook(node, &"opened", _on_window)
		_hook(node, &"closed", _on_back)
		_hook(node, &"craft_sent", _on_craft_sent.unbind(2))
	elif node is LineEdit:
		_hook(node, &"text_submitted", _on_pressed.unbind(1))
		_hook(node, &"focus_entered", _on_highlight.bind(node))
	elif node is PopupMenu:
		_hook(node, &"id_focused", _on_list_moved.unbind(1))
	elif node is PadKeyboard:
		_hook(node, &"typed", _on_pressed)
	elif node is PintaScreen:
		_hook(node, &"changed", _on_look_turned.unbind(1))
	elif node is SoundScreen:
		_hook(node, &"stepped", _on_volume)
	elif node is PauseMenu:
		_run_menu_open = false
		_hook(node, &"visibility_changed", _on_run_menu.bind(node))
	elif node is LobbyScreen:
		_lobby = node as LobbyScreen
		_aboard = -1
		_changed_s.clear()
	elif node is SummaryScreen:
		_summary = node as SummaryScreen
		_prizes.clear()
		_prizes_seen = 0
		_rung = 0
		_next_prize_s = -INF
		_level_told = false


func _hook_button(button: BaseButton) -> void:
	# The same name may be another button on another screen: "Screen/Name" goes first.
	var screen: String = String(button.owner.name) if button.owner != null else ""
	var own: Variant = tuning.by_name.get(StringName("%s/%s" % [screen, button.name]), tuning.by_name.get(button.name))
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


func _on_highlight(at: Control) -> void:
	if at is BaseButton and (at as BaseButton).disabled:
		return
	var now: float = clock.call()
	if now - _steered_s > tuning.move_within_s:
		# A direction held down walks on by itself (a key's repeats, PadKeyboard's walk).
		if not _in_menu or not _held_down() or now - _moved_s < tuning.move_gap_s:
			return
	_moved_s = now
	_ask(tuning.move_id, Weight.MOVE)


# The lit row of a list that drops down, which a held key runs through.
func _on_list_moved() -> void:
	if float(clock.call()) - _moved_s >= tuning.move_gap_s:
		_moved_s = clock.call()
		_ask(tuning.move_id, Weight.MOVE)


static func _held_down() -> bool:
	return WAYS.any(func(action: StringName) -> bool: return Input.is_action_pressed(action, true))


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


# A look steps with left and right too, which press nothing.
func _on_look_turned() -> void:
	_ask(tuning.toggle_id, Weight.TURN)


# The volume is heard by what it turns, where the click is not that.
func _on_volume(part: StringName) -> void:
	if tuning.only_waiting.has(part) and not get_tree().paused:
		return
	var voice := HablaVoice.of_player(own_look.call(), Habla.woman) if part == tuning.voices_part else HablaVoice.new(tuning.samples.get(part, &""))
	if not voice.id.is_empty():
		_ask(voice.id, Weight.SAID, voice.pitch)


# The list shuts in the same frame, and that it was sent is the news.
func _on_craft_sent() -> void:
	_ask(tuning.press_id, Weight.SAID)


func _on_back() -> void:
	_ask(tuning.back_id, Weight.BACK)


func _on_window() -> void:
	_ask(tuning.choice_id, Weight.WINDOW)


func _on_window_moved() -> void:
	_ask(tuning.move_id, Weight.MOVE)


func _on_window_chosen() -> void:
	_ask(tuning.press_id, Weight.PRESS)


func _on_note_opened() -> void:
	_ask(tuning.page_id, Weight.PAPER)


# A paper of several pages shuts and opens again at each: the page is what is heard.
func _on_note_shut() -> void:
	_ask(tuning.note_shut_id, Weight.BACK)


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
		_step_looks()
		return
	# The first count is who was there already; a guest is the one who has just sat down, unless the host's call to
	# another trip brought everybody.
	if _aboard > 0:
		_play(tuning.seat_in_id if now > _aboard else tuning.seat_out_id)
	elif now > 0 and not _lobby.is_host and not _lobby.rematch:
		_play(tuning.seat_in_id)
	_aboard = now
	_looks = _lobby.crew.shown()
	_changed_s.clear()


# A friend goes through the clothes: one syllable once they settle, and not one a shirt. The own ones are heard in
# their own window.
func _step_looks() -> void:
	var now: PackedStringArray = _lobby.crew.shown()
	for seat: int in mini(now.size(), _looks.size()):
		if now[seat] != _looks[seat] and seat != _lobby.own_seat():
			_changed_s[seat] = clock.call()
	_looks = now
	for seat: int in _changed_s.keys():
		if float(clock.call()) - _changed_s[seat] >= tuning.look_after_s:
			_changed_s.erase(seat)
			var slot := int(_looks[seat].get_slice("|", 0))
			var voice := HablaVoice.of_player(slot, Pinta.is_woman(_looks[seat].get_slice("|", 1), slot))
			_play(voice.id, voice.pitch)


# --- papers that are read -------------------------------------------------------------------------

# The landing card: its first line has the landing's tune on it.
func _step_ending() -> void:
	if not is_instance_valid(_ending) or _ending.is_queued_for_deletion() or not _ending.is_node_ready():
		return
	var written: int = _ending.shown_count()
	var scene: bool = _ending.in_scene()
	if _in_scene and not scene:
		_ask(tuning.page_id, Weight.PAPER)
	elif written > _lines and _lines > 0:
		_ask(tuning.line_id, Weight.PAPER)
	_lines = written
	_in_scene = scene


func _on_card(card: NoteLabel) -> void:
	_card = card
	_card_s = clock.call()


# Much of what it tells is heard by itself (a box, a radio, a motor): then it says nothing. Under a sign that is being
# read it waits, as its words do.
func _step_card() -> void:
	if _card == null:
		return
	var now: float = clock.call()
	if not is_instance_valid(_card) or not _card.visible or _named_s >= _card_s - tuning.card_news_s:
		_card = null
	elif _card.is_covered():
		_card_s = now
	elif now - _card_s >= tuning.card_wait_s:
		_card = null
		_ask(tuning.card_id, Weight.PAPER)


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

func _ask(id: StringName, weight: int, pitch: float = 1.0) -> void:
	if weight > _weight:
		_asked = id
		_asked_pitch = pitch
		_weight = weight


func _on_played(id: StringName) -> void:
	if tuning.spoken_for.has(id):
		_hushed = true
	if tuning.card_spoken_for.has(id) or _has_name(id):
		_named_s = clock.call()


# A radio or a motor that starts is news as it comes up, and not while it goes on.
func _on_loop(id: StringName, level: float) -> void:
	if level < WrittenSounds.LOOP_HEARD:
		_loops.erase(id)
	elif not _loops.has(id):
		_loops[id] = true
		if _has_name(id):
			_named_s = clock.call()


# Whether the bank writes it down for whoever does not hear: that is news, and not a step or a wave.
func _has_name(id: StringName) -> bool:
	var bank := _out().get(&"bank") as SoundBank
	var sound: SoundData = bank.entry(id) if bank != null else null
	return sound != null and not sound.caption_es.is_empty()


func _play(id: StringName, pitch: float = 1.0) -> void:
	if id.is_empty():
		return
	played.append(id)
	_out().call(&"play_ui", id, pitch)


func _out() -> Node:
	return audio if audio != null else AudioManager
