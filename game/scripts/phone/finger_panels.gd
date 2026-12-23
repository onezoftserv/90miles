class_name FingerPanels
extends RefCounted
## toca-la-fila: a finger in the windows of a run, which a computer works with the arrows and one key. A tap
## lights the choice under it, and a tap on the lit one does it, as the hand's button does: a finger is wider
## than a row, and what a row does can seldom be undone. A talk's card goes on, a note closes, a domino's half
## turns, a star is pointed at, and the crafting list is pulled up and down.
##
## Everything here is in the picture's pixels. PhoneFrame brings the fingers; nothing here runs on a computer.

## As tall as a choice gets, with its words, and as a window gets to make room for them.
const CHOICE_PX: float = 28.0
const WINDOW_PX: float = 228.0
## A window that has just opened under a finger that was tapping something else takes no tap for this long.
const JUST_OPENED_MS: int = 400
## A finger that moves this far is pulling the list, or has thought better of it.
const PULL_PX: float = 8.0
## A star may be this far from the fingertip.
const STAR_PX: float = 40.0

# The window under the finger, or null, and the choice the finger does when it lifts, or -1.
var _on: Control = null
var _about_to: int = -1
var _from: Vector2 = Vector2.ZERO
# How many rows the list has been pulled since the finger landed.
var _pulled: int = 0
# When each window was first seen open.
var _seen: Dictionary[int, int] = {}


## How much a choice grows, of `choices` in a window `tall` pixels high without it.
static func spare_px(choices: int, tall: float) -> float:
	if choices <= 0:
		return 0.0
	return clampf(floorf((WINDOW_PX - tall) / choices), 0.0, CHOICE_PX - Letra.list_row_px())


## Once a frame: which windows are open, and since when.
func watch(hud: RunHud) -> void:
	var open: Array[Control] = _open_ones(hud)
	for id: int in _seen.keys():
		if not open.any(func(window: Control) -> bool: return window.get_instance_id() == id):
			_seen.erase(id)
	for window: Control in open:
		if not _seen.has(window.get_instance_id()):
			_seen[window.get_instance_id()] = Time.get_ticks_msec()


## A finger lands at `at`. True when a window takes it.
func press(hud: RunHud, at: Vector2) -> bool:
	_on = null
	_about_to = -1
	_from = at
	_pulled = 0
	for window: Control in _open_ones(hud):
		if _rect(window).has_point(at):
			_on = window
	if _on == null:
		return false
	if Time.get_ticks_msec() - int(_seen.get(_on.get_instance_id(), Time.get_ticks_msec())) < JUST_OPENED_MS:
		return true
	var choice: int = _under(at)
	if choice >= 0 and _is_lit(choice):
		_about_to = choice
	elif choice >= 0:
		_light(choice)
	return true


## The finger that landed on a window moved to `at`.
func drag(at: Vector2) -> void:
	if not is_instance_valid(_on) or at.distance_to(_from) < PULL_PX:
		return
	_about_to = -1
	var list := _on as CraftList
	if list == null:
		return
	var rows: int = roundi((_from.y - at.y) / CraftList.names_row_px())
	if rows != _pulled:
		list.scroll(rows - _pulled)
		_pulled = rows


func release() -> void:
	var window: Control = _on
	var choice: int = _about_to
	cancel()
	if choice >= 0 and is_instance_valid(window) and window.is_visible_in_tree():
		_do(window, choice)


## The phone took the finger away: it chose nothing.
func cancel() -> void:
	_on = null
	_about_to = -1


# --- each window ------------------------------------------------------------------------------------

# In drawing order, the last one on top.
static func _open_ones(hud: RunHud) -> Array[Control]:
	var found: Array[Control] = []
	if not is_instance_valid(hud) or not hud.input_open():
		return found
	for child: Node in hud.get_children():
		if (child is HudHoldPanel or child is NpcTalkPanel or child is SignNote or child is CraftList or child is ScenePanel) and (child as Control).is_visible_in_tree():
			found.append(child as Control)
	return found


static func _rect(window: Control) -> Rect2:
	if window is CraftList:
		return CraftList.window()
	if window is SignNote:
		return (window as SignNote).card_rect()
	if window is ScenePanel:
		return (window as ScenePanel).card_rect()
	if window is NpcTalkPanel:
		return (window as NpcTalkPanel).panel_rect()
	return (window as HudHoldPanel).panel_rect()


# The choice at `at`, the nearest one when there are several, or -1. A card that only goes on has one, 0.
func _under(at: Vector2) -> int:
	if _on is NpcTalkPanel or _on is SignNote or _on is ScenePanel:
		return 0
	if _on is CraftList:
		return (_on as CraftList).row_at(at)
	if _on is SkyPanel:
		return _star_at(_on as SkyPanel, at)
	if _on is DominoDialPanel:
		return (_on as DominoDialPanel).dial_at(at)
	if _on is CajonPanel and (_on as CajonPanel).slot_at(at) >= 0:
		return 1 + (_on as CajonPanel).slot_at(at)
	var panel := _on as HudHoldPanel
	for index: int in panel.choice_count():
		var rect: Rect2 = panel.choice_rect(index)
		if at.y >= rect.position.y and at.y < rect.end.y:
			return index
	return -1


static func _star_at(panel: SkyPanel, at: Vector2) -> int:
	var nearest: int = -1
	var least: float = STAR_PX
	for index: int in panel.sky.stars.size():
		var star: PolarisSky.Star = panel.sky.stars[index]
		var off: float = (panel.view.position + panel.sky.place(star, panel.turn)).distance_to(at)
		if panel.sky.visible(star, panel.turn) and off < least:
			nearest = index
			least = off
	return nearest


func _is_lit(choice: int) -> bool:
	if _on is SkyPanel:
		return (_on as SkyPanel).highlighted == (_on as SkyPanel).sky.stars[choice].id
	if _on is DominoDialPanel:
		return (_on as DominoDialPanel).selected == choice
	if _on is HudHoldPanel or _on is CraftList:
		return int(_on.get(&"highlighted")) == choice
	return true


func _light(choice: int) -> void:
	if _on is CraftList:
		(_on as CraftList).highlight(choice)
		return
	AudioManager.play_sfx(&"ui_tick")
	if _on is SkyPanel:
		(_on as SkyPanel).highlighted = (_on as SkyPanel).sky.stars[choice].id
	elif _on is DominoDialPanel:
		(_on as DominoDialPanel).selected = choice
	else:
		_on.set(&"highlighted", choice)


func _do(window: Control, choice: int) -> void:
	if window is NpcTalkPanel:
		(window as NpcTalkPanel).press()
	elif window is SignNote:
		(window as SignNote).close()
	elif window is ScenePanel:
		if (window as ScenePanel).can_skip():
			(window as ScenePanel).scene.skip()
	elif window is DominoDialPanel:
		# Over the middle of the half it goes up, and under it down, as its arrows say.
		(window as DominoDialPanel).turn(1 if _from.y < (window as DominoDialPanel).dial_rect(choice).get_center().y else -1)
	elif window is CraftList:
		(window as CraftList).choose(choice)
	else:
		# The one that was lit as the finger landed. a-la-pelota: heard as the key's is.
		if not window is SkyPanel:
			window.set(&"highlighted", choice)
		(window as HudHoldPanel).choose_lit()
