class_name ThumbBot
extends PadBot
## a-dedo-limpio: the gamepad's bot with nothing but two thumbs. The game stands in the phone's frame
## (PhoneFrame) and every decision is a finger that lands on the glass, slides and lifts, where a thumb
## would put it: the stick at its rest, the button if it is shown, the row, the slot or the menu's button
## where it is drawn. Nothing is asked of the game by a call. `problems` also holds each time the glass had
## no button for what the game offered. With `out` set it keeps a picture of the screen now and then.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
## The left thumb, the right one, and the finger that picks.
const STICK_FINGER: int = 0
const BUTTON_FINGER: int = 1
const PICK_FINGER: int = 2
## A walking thumb goes this share of the way to where it would run.
const WALK_SHARE: float = 0.7
const PAST_RUN: float = 5.0
## One press in this many goes on the prompt itself and not on the hand's button.
const PROMPT_EVERY: int = 3
const TALK_SPEED: float = 3.0
const NAMES: Dictionary[int, StringName] = {
	JOY_BUTTON_A: &"hand", JOY_BUTTON_X: &"use", JOY_BUTTON_Y: &"give", JOY_BUTTON_BACK: &"map",
	JOY_BUTTON_RIGHT_STICK: &"rest", JOY_BUTTON_LEFT_STICK: &"card", JOY_BUTTON_RIGHT_SHOULDER: &"chat",
	JOY_BUTTON_START: &"menu", JOY_BUTTON_B: &"back", JOY_BUTTON_DPAD_UP: &"up", JOY_BUTTON_DPAD_DOWN: &"down",
	JOY_BUTTON_DPAD_LEFT: &"left", JOY_BUTTON_DPAD_RIGHT: &"right",
}

## The phone's screen, in its pixels, and what the camera hole leaves of it (none: all of it).
var screen: Vector2i = Vector2i(2400, 1080)
var safe_area: Rect2 = Rect2()
## The first window's own button changes the game to English.
var english: bool = false
## A folder for the pictures, or "" for none; one every `shot_every_s` of the game, and one of each window.
var out: String = ""
var shot_every_s: float = 45.0
var frame: PhoneFrame = null

var _stick_down: bool = false
var _hands: int = 0
var _shots: int = 0
var _next_shot_s: float = 0.0
# The buttons already told as missing, by name and what was open.
var _missing: Dictionary[String, bool] = {}


func _open_game() -> void:
	_host.get_window().size = screen
	# A list asks whether there is a glass before it lets a finger pull it.
	Input.emulate_touch_from_mouse = true
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = _settings_path
	frame.safe_area = func() -> Rect2: return safe_area
	_host.add_child(frame)
	# Its pace is the run's, `speed` times as fast.
	frame.pace.by_hand = roundi(FRAMES_PER_S * speed)
	Engine.max_physics_steps_per_frame = 8
	shell = frame.shell
	shell.seed_source = func() -> int: return run_seed
	shell.clock = func() -> float: return game_s


func _close_game() -> void:
	if is_instance_valid(shell):
		shell.back_to_title()
	frame.queue_free()
	Input.emulate_touch_from_mouse = false
	shell = null
	await _frames(4)


func _focused() -> Control:
	return frame.view.gui_get_focus_owner()


# --- fingers ----------------------------------------------------------------------------------------

func _touch(finger: int, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = down
	Input.parse_input_event(event)


func _slide(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at
	Input.parse_input_event(event)


# A point of the picture, on the glass.
func _on_glass(at: Vector2) -> Vector2:
	return frame.picture.position + at * frame.fit.scale


func _tap_at(at: Vector2, finger: int = PICK_FINGER) -> void:
	_touch(finger, at, true)
	await _press_time()
	_touch(finger, at, false)
	await _press_time()


# --- the glass in place of a pad --------------------------------------------------------------------

func _glass(button: JoyButton) -> TouchButton:
	return frame.controls.button(NAMES.get(button, &""))


func _tap(button: JoyButton) -> void:
	var made: TouchButton = _glass(button)
	if made == null:
		_problem("nothing on the glass is button %d" % button)
		return
	if button == JOY_BUTTON_A and _prompt_shown():
		_hands += 1
		if _hands % PROMPT_EVERY == 0:
			presses["prompt"] = presses.get("prompt", 0) + 1
			await _tap_at(_on_glass(shell.hud.prompt.panel.get_global_rect().get_center()), BUTTON_FINGER)
			return
	await _tap_made(made)


func _tap_made(made: TouchButton) -> void:
	if not made.shown:
		var key: String = "%s in %s" % [made.id, TouchControls.Mode.keys()[frame.controls.mode]]
		if not _missing.has(key):
			_missing[key] = true
			_problem("the glass shows no %s" % key)
			await _shot("no_%s" % made.id)
		await _press_time()
		return
	presses[String(made.id)] = presses.get(String(made.id), 0) + 1
	await _tap_at(made.center * frame.fit.scale, BUTTON_FINGER)


func _pull(axis: JoyAxis) -> void:
	await _tap_made(frame.controls.button(&"crouch" if axis == JOY_AXIS_TRIGGER_LEFT else &"attack"))


func _prompt_shown() -> bool:
	return is_instance_valid(shell) and is_instance_valid(shell.hud) and frame.controls.mode == TouchControls.Mode.PLAY and shell.hud.prompt.panel.is_visible_in_tree()


# The thumb on the stick, `out_px` from where it landed (the glass's units).
func _thumb(way: Vector2, far: float) -> void:
	var rest: Vector2 = frame.controls.stick_rest() * frame.fit.scale
	if not _stick_down:
		if way == Vector2.ZERO or frame.controls.mode != TouchControls.Mode.PLAY:
			return
		_stick_down = true
		_touch(STICK_FINGER, rest, true)
	_slide(STICK_FINGER, rest + way * far * frame.fit.scale)


func _stick(direction: Vector2) -> void:
	if direction == Vector2.ZERO and _stick_down:
		_stick_down = false
		_touch(STICK_FINGER, frame.controls.stick_rest() * frame.fit.scale, false)
	elif direction != Vector2.ZERO:
		var way: Vector2 = direction.normalized()
		_thumb(way, _walk_px(way))


# The stick knows no half way: how far it is pushed only says whether it runs.
func _walk_px(way: Vector2) -> float:
	return maxf(TouchControls.STICK_DEAD + 2.0, _runs_from(way) * WALK_SHARE)


func _hands_say(body: PlayerBody) -> String:
	return "%s, %s, thumb %s on finger %d, bag %s" % [super(body), TouchControls.Mode.keys()[frame.controls.mode], _stick_down, frame.controls._stick_finger, frame.bag.strip() != null]


func _runs_from(way: Vector2) -> float:
	var rest: Vector2 = frame.controls.stick_rest()
	var room: float = INF
	if way.x < 0.0:
		room = rest.x / -way.x
	if way.y > 0.0:
		room = minf(room, (frame.fit.size().y - rest.y) / way.y)
	return minf(TouchControls.RUN_AT, room - TouchControls.THUMB_EDGE)


func _lean(want: MoveIntent, was: MoveIntent) -> void:
	if want.direction == Vector2.ZERO:
		_thumb(Vector2.ZERO, 0.0)
	else:
		var way: Vector2 = want.direction.normalized()
		_thumb(way, _runs_from(way) + PAST_RUN if want.run and not want.crouch else _walk_px(way))
	if want.crouch != was.crouch and _pace_s > 0.3:
		_pace_s = 0.0
		await _pull(JOY_AXIS_TRIGGER_LEFT)


# A step shorter than the time it has is a short push, for a thumb. It is given at a player's own pace: at
# `speed` a drawn frame holds several steps, and the push would always be too long.
func _play(agent: Agent, want: MoveIntent, was: MoveIntent, seconds: float) -> void:
	var short: bool = want.direction != Vector2.ZERO and want.direction.length() < 1.0
	if short and speed > 1.0:
		_go_at(1.0)
	await super(agent, want, was, seconds)
	if short and speed > 1.0:
		_go_at(speed)


func _pass(want: MoveIntent, until_s: float, seconds: float) -> void:
	var stop_s: float = until_s - seconds * (1.0 - minf(want.direction.length(), 1.0))
	var stopped: bool = want.direction == Vector2.ZERO
	# On a phone at 30 a push shorter than a step of the world would never be walked.
	var step_then: int = Engine.get_physics_frames()
	while game_s < until_s - 0.001 and not _over:
		if not stopped and game_s >= stop_s - 0.001 and Engine.get_physics_frames() > step_then + 1:
			stopped = true
			_thumb(Vector2.ZERO, 0.0)
		await _frames(1)
	if not out.is_empty() and game_s >= _next_shot_s:
		_next_shot_s = game_s + shot_every_s
		await _shot("%s_%04.0f" % ["sea" if not shell.crossings.is_empty() else "land", game_s])


# --- menus ------------------------------------------------------------------------------------------

func _find(fits: Callable) -> Control:
	for node: Node in frame.view.find_children("*", "Control", true, false):
		var control := node as Control
		if (control is BaseButton or control is LineEdit) and control.is_visible_in_tree() and fits.call(control):
			return control
	return null


# Brings what a list hides into sight with a finger, and taps it.
func _tap_control(control: Control) -> bool:
	for i: int in 12:
		var seen: Rect2 = FingerChecks.seen(control)
		if seen.size.y >= minf(control.size.y, 16.0) and seen.size.x > 4.0:
			await _tap_at(_on_glass(seen.get_center()))
			await _frames(10)
			return true
		var list: ScrollContainer = _list_of(control)
		if list == null:
			break
		var box: Rect2 = list.get_global_rect()
		var up: float = signf(control.get_global_rect().get_center().y - box.get_center().y)
		await _drag(box.get_center() + Vector2(0.0, up * box.size.y * 0.35), box.get_center() - Vector2(0.0, up * box.size.y * 0.35))
	_problem("no finger reaches %s" % _text_of(control))
	return false


func _list_of(control: Control) -> ScrollContainer:
	var above: Node = control.get_parent()
	while above != null and not above is ScrollContainer:
		above = above.get_parent()
	return above as ScrollContainer


func _drag(from: Vector2, to: Vector2) -> void:
	_touch(PICK_FINGER, _on_glass(from), true)
	await _press_time()
	for step: int in 8:
		_slide(PICK_FINGER, _on_glass(from.lerp(to, (step + 1) / 8.0)))
		await _frames(2)
	await _press_time()
	_touch(PICK_FINGER, _on_glass(to), false)
	await _frames(20)


func _press_text(text: String) -> bool:
	var control: Control = _find(func(on: Control) -> bool: return on is BaseButton and (_text_of(on).contains(text) or _text_of(on).contains(TranslationServer.translate(text))))
	if control == null:
		_problem("no button says %s" % text)
		await _shot("no_%s" % text)
		return false
	return await _tap_control(control)


func _go_to(_what: String, fits: Callable) -> bool:
	return _find(fits) != null


func _first_launch() -> void:
	var title := shell.screen as TitleScreen
	await _shot("name")
	_expect(title.name_prompt != null, "name asked", "the first launch asks no name")
	if title.name_prompt != null:
		if english:
			await _tap_control(title.name_prompt.language_button)
			_expect(Habla.locale == "en", "English by a tap", "the game speaks %s" % Habla.locale)
		await _tap_control(title.name_prompt.field)
		# What the phone's own keyboard sends.
		for letter: String in NAME.split(""):
			var key := InputEventKey.new()
			key.unicode = letter.unicode_at(0)
			key.pressed = true
			Input.parse_input_event(key)
			await _frames(2)
		await _press_text("Listo")
	_expect(shell.settings.player_name == NAME, "name written", "it is %s" % shell.settings.player_name)
	await _press_text("Ajustes")
	await _press_text("Comodidad")
	await _shot("comodidad")
	await _press_text("Gastar menos")
	_expect(shell.settings.saves_battery, "battery box", "a tap does not turn it on")
	await _press_text("Gastar menos")
	for i: int in 4:
		if shell.screen is TitleScreen:
			break
		await _go_back()
	_expect(shell.screen is TitleScreen, "back at the title", "it is %s" % shell.screen)
	await _press_text("Jugar a solas")
	title = shell.screen as TitleScreen
	await _shot("oficio")
	_expect(title.oficio_screen != null, "an oficio asked", "no window")
	if title.oficio_screen == null:
		return
	var first: Button = title.oficio_screen.buttons()[0]
	await _tap_control(first)
	_expect(shell.flow == GameShell.Flow.TITLE, "the first tap only shows", "it began")
	await _tap_control(first)
	await FingerChecks.loaded(frame)
	await _frames(30)


# Out of a window or a menu: the glass's button where there is one, and the phone's own gesture elsewhere.
func _go_back() -> void:
	if frame.controls.button(&"back").shown:
		await _tap(JOY_BUTTON_B)
	else:
		presses["gesture"] = presses.get("gesture", 0) + 1
		frame.go_back()
		await _press_time()
	await _frames(10)


# --- what RunBot asks for by a call ------------------------------------------------------------------

func _slot_at(slot: int) -> Vector2:
	return _on_glass(frame.bag.slot_rect(slot, shell.hud.strip.slot_count()).get_center())


func _pad_use(agent: Agent, slot: int, use_index: int) -> void:
	if shell.hud.strip.selected != slot and frame.bag.strip() != null:
		await _tap_at(_slot_at(slot))
		if shell.hud.strip.selected != slot:
			_problem("a tap on slot %d left it on %d" % [slot, shell.hud.strip.selected])
			return
	await super(agent, slot, use_index)


func _pad_craft(agent: Agent, raft: Raft, recipe: StringName) -> void:
	if not is_instance_valid(raft):
		return
	var list: CraftList = shell.hud.craft_list
	if not await _stand_at(agent, raft.work_point):
		return
	await _tap(JOY_BUTTON_A)
	await _wait_ms(FingerPanels.JUST_OPENED_MS + 50)
	if not list.is_open():
		_problem("the hand at the raft's work point opened no list")
		return
	await _shot("raft_list")
	var row: int = -1
	for i: int in list.recipe_count():
		if list._recipes[i].id == recipe:
			row = i
	for i: int in 2:
		if list.is_open() and row >= 0 and (i == 0 or list.highlighted == row):
			await _tap_at(_on_glass(_row_center(list, row)))
	await _frames(6)
	if list.is_open():
		_problem("the raft's list kept open: %s, on %d and not %d" % [list.row_texts(), list.highlighted, row])
		await _tap(JOY_BUTTON_B)
	else:
		_said("raft list: %s" % recipe)


# Where the list draws `row`: where a finger is told that it is on it.
func _row_center(list: CraftList, row: int) -> Vector2:
	var rect: Rect2 = CraftList.window()
	for y: int in range(int(rect.position.y), int(rect.end.y)):
		var at := Vector2(rect.position.x + 30.0, y)
		if list.row_at(at) == row:
			return at + Vector2(0.0, CraftList.names_row_px() * 0.5)
	return rect.get_center()


func _card_says() -> String:
	var strip: InventoryStrip = shell.hud.strip
	return "slot %d, card %s, on glass %s, latch %s, input %s, %s, %d fps" % [strip.selected, strip.card_shown(), strip.card_on_glass, strip._card_press.on, strip.accepts_input(), _hands_say(strip.body), Engine.get_frames_per_second()]


# Up to a second for `there`: a busy computer draws late.
func _until(there: Callable) -> void:
	for i: int in int(FRAMES_PER_S):
		if there.call():
			return
		await _frames(1)


# A window that has just opened takes no tap for a moment of real time.
func _wait_ms(ms: int) -> void:
	var until: int = Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < until:
		await _frames(1)


# --- the windows ------------------------------------------------------------------------------------

# At a player's own pace: what a finger does to a list or a card is timed by the picture.
func _tour(agent: Agent) -> void:
	_go_at(1.0)
	await _tour_windows(agent)
	_go_at(speed)


func _go_at(times: float) -> void:
	Engine.time_scale = times
	Engine.physics_ticks_per_second = roundi(FRAMES_PER_S * times)
	frame.pace.by_hand = roundi(FRAMES_PER_S * times)


func _tour_windows(agent: Agent) -> void:
	_stick(Vector2.ZERO)
	if agent.body.player_input.keeps_press():
		await _tap(JOY_BUTTON_A)
	var tree: SceneTree = _host.get_tree()
	var menu: PauseMenu = shell.hud.pause_menu
	await _tap(JOY_BUTTON_BACK)
	await _frames(6)
	await _shot("map")
	_expect(menu.view is MapPage, "map", "its button shows %s" % menu.view)
	await _go_back()
	_expect(not menu.visible and not tree.paused, "map closed", "back left %s" % menu.view)
	await _tap(JOY_BUTTON_START)
	await _frames(6)
	await _shot("pause")
	_expect(menu.visible and tree.paused, "pause", "the menu's button did not pause")
	for page: Button in [menu.libreta_button, menu.map_button, menu.settings_button, menu.controls_button]:
		if not page.is_visible_in_tree():
			continue
		var called: String = page.text
		await _tap_control(page)
		_expect(menu.view != null, "%s by a tap" % called, "nothing opened")
		await _shot("view_%s" % called)
		if menu.view != null:
			await _pull_lists(menu.view)
		await _go_back()
		_expect(menu.view == null and menu.visible, "%s closed" % called, "view %s" % menu.view)
	await _tap_control(menu.resume_button)
	_expect(not menu.visible and not tree.paused, "pause closed", "Seguir did not go on")
	await _tour_card()
	_expect(not agent.body.intent.crouch, "standing after back", "the player ducked")
	for node: Node in tree.get_nodes_in_group(NpcBody.GROUP) + tree.get_nodes_in_group(CompanionState.GROUP):
		if not _still_plays(agent) or not is_instance_valid(node):
			break
		await _talk(agent, node as Node2D)
	if is_instance_valid(agent.body):
		_clear(agent)
	_wanted = false


# Every list of a page is pulled to its end and back.
func _pull_lists(view: Control) -> void:
	for node: Node in view.find_children("*", "ScrollContainer", true, false):
		var list := node as ScrollContainer
		var bar: VScrollBar = list.get_v_scroll_bar()
		if not list.is_visible_in_tree() or bar.max_value - bar.page < 8.0:
			continue
		var box: Rect2 = list.get_global_rect()
		await _drag(box.get_center() + Vector2(0.0, box.size.y * 0.35), box.get_center() - Vector2(0.0, box.size.y * 0.35))
		_expect(list.scroll_vertical > 0, "a list pulled", "%s stays still in %s" % [list.name, view.name])
		await _drag(box.get_center() - Vector2(0.0, box.size.y * 0.35), box.get_center() + Vector2(0.0, box.size.y * 0.35))


# A finger held still on a slot reads its card, and so does the card's own button.
func _tour_card() -> void:
	var strip: InventoryStrip = shell.hud.strip
	if frame.bag.strip() == null:
		_problem("no bag on the glass")
		return
	var slot: int = -1
	for i: int in strip.slot_count():
		if slot < 0 and ItemUser.item_at(strip.body, i) != null:
			slot = i
	if slot < 0:
		return
	_touch(PICK_FINGER, _slot_at(slot), true)
	await _until(strip.card_shown)
	_expect(strip.selected == slot and strip.card_shown(), "card under a finger", _card_says())
	await _shot("card")
	_touch(PICK_FINGER, _slot_at(slot), false)
	await _press_time()
	_expect(not strip.card_shown(), "card gone with the finger", _card_says())
	await _tap(JOY_BUTTON_LEFT_STICK)
	await _until(strip.card_shown)
	_expect(strip.card_shown(), "card", _card_says())
	await _tap(JOY_BUTTON_LEFT_STICK)
	await _until(func() -> bool: return not strip.card_shown())
	_expect(not strip.card_shown(), "card closed", _card_says())


# The walk to whoever it is at `speed`, and what they say at a player's own pace.
func _talk(agent: Agent, to: Node2D) -> void:
	_go_at(minf(speed, TALK_SPEED))
	await super(agent, to)
	_go_at(1.0)


func _try_window(window: Control) -> void:
	_go_at(1.0)
	await _wait_ms(FingerPanels.JUST_OPENED_MS + 50)
	if window is NpcTalkPanel:
		await _shot("talk")
		await _tap_at(_on_glass((window as NpcTalkPanel).panel_rect().get_center()))
		await _frames(30)
		return
	var panel := window as HudHoldPanel
	await _shot(String(panel.get_script().get_global_name()).to_snake_case())
	_said("%s: %s" % [panel.get_script().get_global_name(), " / ".join(panel.row_texts())])
	if panel.choice_count() > 1 and not panel is SkyPanel and not panel is DominoDialPanel:
		var second: Rect2 = panel.choice_rect(1)
		await _tap_at(_on_glass(second.get_center()))
		_expect(panel.is_open() and int(panel.get(&"highlighted")) == 1, "a choice lit", "%s has %s" % [panel.get_script().get_global_name(), panel.get(&"highlighted")])
	await _tap(JOY_BUTTON_B)
	await _frames(30)


func _read_the_end(summary: SummaryScreen) -> void:
	var pages: int = 0
	await _shot("ending")
	while is_instance_valid(summary) and summary.ending != null and pages < 120:
		pages += 1
		await _tap_at(_on_glass(PhoneFit.BASE * Vector2(0.5, 0.4)))
		await _frames(20)
	_expect(summary.ending == null, "ending", "still on a page after %d taps" % pages)
	_go_at(1.0)
	await _frames(150)
	# While the prizes still come out one by one, a touch only shows them all.
	var tries: int = 0
	while tries < 1200 and not (summary.accepts_presses() and summary._prizes_shown >= summary._prizes.size()):
		tries += 1
		await _frames(1)
	await _shot("summary")
	_said("summary after %d taps: %s" % [pages, summary.rows()])
	if summary.recuerdos_button.is_visible_in_tree():
		await _tap_control(summary.recuerdos_button)
		await _shot("recuerdos")
		_expect(not summary.home_button.is_visible_in_tree() or summary.find_children("*", "RecuerdosScreen", true, false).size() > 0, "Recuerdos", "no window")
		await _go_back()
	await _tap_control(summary.home_button)
	await _frames(30)
	await _shot("title_again")
	_expect(shell.flow == GameShell.Flow.TITLE, "title again", "flow %d" % shell.flow)


# --- pictures ---------------------------------------------------------------------------------------

func _shot(called: String) -> void:
	if out.is_empty():
		return
	await RenderingServer.frame_post_draw
	_shots += 1
	var picture: Image = _host.get_window().get_texture().get_image()
	picture.save_jpg(out.path_join("%03d_%s.jpg" % [_shots, called.validate_filename().replace(" ", "_")]), 0.9)
