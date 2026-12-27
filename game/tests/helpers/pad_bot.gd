class_name PadBot
extends RunBot
## The run bot with a gamepad in its hands: it decides as RunBot does (tests/helpers/run_bot.gd), but the
## game runs on its own frames and every decision becomes the events a pad sends, never an intent, a request
## or a window's method: the stick, A with "Un toque en vez de mantener la tecla", the triggers with
## "Agacharse y correr con un toque", the D-pad and X for what is in the bags, the lists by their rows. It
## starts from a first launch with no settings, turns the comfort options on in their own window, gives a
## name with the letters and picks a background, all with the pad. One player, offline. `problems` holds each
## time a button did not do what the prompt or the window promised.

const FRAMES_PER_S: float = 60.0
const PRESS_FRAMES: int = 3
## A hold the bot still wants and the pad no longer has is asked for again after this long.
const AGAIN_S: float = 0.7
## A repair works on by itself, so its press comes again only if it seems to have stopped.
const MEND_AGAIN_S: float = 8.0
## Where it is, this often.
const SAID_EVERY_S: float = 60.0
## A window nobody asked for is read this long.
const READS_S: float = 3.0
const DIRECT_LIMIT_S: float = 5.0
const WAY_PX: float = 5.0
const END_PX: float = 2.5
## Tasks RunBot ends by calling the thing itself; here a press at it does.
const DIRECT: Array[StringName] = [&"well", &"well_fix", &"heading", &"still_take", &"bed"]
const NAME: String = "YUNI"

var speed: float = 4.0
var problems: PackedStringArray = []
var presses: Dictionary[String, int] = {}
## Windows opened and closed with the pad, by name.
var windows: Dictionary[String, int] = {}
## Refills a meter about to end the run, so one run sees every part of the game.
var safe: bool = false
var saved: int = 0
## The windows as soon as it is ashore, and not while the raft waits for the night.
var tours_first: bool = false

var _queue: Array[Dictionary] = []
var _wanted: bool = false
var _since_tap_s: float = 0.0
var _before: float = 0.0
var _pace_s: float = 0.0
var _next_said_s: float = SAID_EVERY_S
var _toured: Dictionary[int, bool] = {}
var _window_s: float = 0.0


# --- the pad --------------------------------------------------------------------------------------

func _button(button: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = down
	event.pressure = 1.0 if down else 0.0
	Input.parse_input_event(event)


func _axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


# The stick so that the game reads `direction` whole, past the action's dead zone.
func _stick(direction: Vector2) -> void:
	var length: float = minf(direction.length(), 1.0)
	var dead: float = InputMap.action_get_deadzone(&"move_left")
	var out: Vector2 = Vector2.ZERO if length < 0.01 else direction.normalized() * (dead + (1.0 - dead) * length)
	_axis(JOY_AXIS_LEFT_X, out.x)
	_axis(JOY_AXIS_LEFT_Y, out.y)


func _frames(count: int) -> void:
	for i: int in count:
		await _host.get_tree().physics_frame


# A press as long as a thumb's: the game reads its buttons once a drawn frame, and at `speed` one of those
# holds several steps, so both kinds of frame pass.
func _press_time() -> void:
	await _frames(PRESS_FRAMES)
	await _host.get_tree().process_frame
	await _host.get_tree().process_frame
	await _frames(1)


func _tap(button: JoyButton) -> void:
	presses[JOY_NAMES.get(button, str(button))] = presses.get(JOY_NAMES.get(button, str(button)), 0) + 1
	_button(button, true)
	await _press_time()
	_button(button, false)
	await _press_time()


func _pull(axis: JoyAxis) -> void:
	presses["LT"] = presses.get("LT", 0) + 1
	_axis(axis, 1.0)
	await _press_time()
	_axis(axis, 0.0)
	await _press_time()


const JOY_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_START: "Start", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_DPAD_UP: "up",
	JOY_BUTTON_DPAD_DOWN: "down", JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right",
}


func _problem(text: String) -> void:
	problems.append("%6.0f island %d %s: %s" % [game_s, int(_stop.get("index", 0)), agents[0].task if not agents.is_empty() else &"menu", text])
	print("PADRUN problem ", problems[problems.size() - 1])


func _said(text: String) -> void:
	print("PADRUN %6.0f %s" % [game_s, text])


# --- menus ------------------------------------------------------------------------------------------

func _focused() -> Control:
	return _host.get_viewport().gui_get_focus_owner()


func _text_of(control: Control) -> String:
	if control is Button:
		return (control as Button).text
	if control is LineEdit:
		return "(field) " + (control as LineEdit).text
	return String(control.name) if control != null else "nothing"


# Moves the focus with the D-pad to the one control that `fits`, the way a hand does: toward where it is on
# the screen, and the other way when that leads nowhere or back to where it has been.
func _go_to(what: String, fits: Callable) -> bool:
	var goal: Control = null
	for node: Node in _host.get_tree().root.find_children("*", "Control", true, false):
		var control := node as Control
		if control.is_visible_in_tree() and control.focus_mode == Control.FOCUS_ALL and fits.call(control):
			goal = control
			break
	if goal == null:
		_problem("nothing on the screen is %s, focus on %s" % [what, _text_of(_focused())])
		return false
	var other_way: bool = false
	var been: Dictionary[Control, bool] = {}
	for i: int in 40:
		var on: Control = _focused()
		if on == goal:
			return true
		if on == null:
			await _tap(JOY_BUTTON_DPAD_DOWN)
			continue
		var to: Vector2 = goal.get_global_rect().get_center() - on.get_global_rect().get_center()
		var sideways: bool = (absf(to.x) > absf(to.y)) != other_way
		await _tap((JOY_BUTTON_DPAD_RIGHT if to.x > 0.0 else JOY_BUTTON_DPAD_LEFT) if sideways else (JOY_BUTTON_DPAD_DOWN if to.y > 0.0 else JOY_BUTTON_DPAD_UP))
		been[on] = true
		other_way = been.has(_focused())
	_problem("no way to %s with the D-pad, stopped on %s" % [what, _text_of(_focused())])
	return false


func _press_text(text: String) -> bool:
	var fits := func(on: Control) -> bool:
		return _text_of(on).to_upper() == text if text.length() == 1 else _text_of(on).contains(text)
	if not await _go_to(text, fits):
		return false
	await _tap(JOY_BUTTON_A)
	await _frames(10)
	return true


# --- the run ----------------------------------------------------------------------------------------

func _count_time() -> void:
	if not _host.get_tree().paused:
		game_s += 1.0 / FRAMES_PER_S


func _start() -> void:
	Engine.time_scale = speed
	Engine.physics_ticks_per_second = roundi(FRAMES_PER_S * speed)
	Engine.max_fps = roundi(FRAMES_PER_S * speed)
	Engine.max_physics_steps_per_frame = 8
	seed(run_seed)
	_dice.seed = hash([run_seed, "run-bot", int(policy), players])
	_settings_path = UserTmp.path("pad_run_%d.cfg" % run_seed)
	for path: String in [_settings_path, Perfil.path_beside(_settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_host.get_tree().physics_frame.connect(_count_time)
	_open_game()
	await _frames(20)
	await _first_launch()
	if shell.flow != GameShell.Flow.RUN:
		_problem("no run: flow %d, focus on %s" % [shell.flow, _text_of(_focused())])
		_over = true
		_stalled = "no run"
		return
	sky = WeatherManager.sky
	sky.weather.set(&"_rng", _seeded("weather"))
	session = shell.session
	session.clock = func() -> float: return game_s
	var agent := Agent.new()
	agent.peer = 1
	agent.body = session.body(1)
	agents.append(agent)
	await _pump(2)
	_enter_island()


func _open_game() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = _settings_path
	shell.seed_source = func() -> int: return run_seed
	shell.clock = func() -> float: return game_s
	_host.add_child(shell)


# The first launch: a name by the letters, the comfort options in their window, then "Jugar a solas" and a
# background.
func _first_launch() -> void:
	var title := shell.screen as TitleScreen
	_said("title: name window %s, focus on %s" % [title.name_prompt != null, _text_of(_focused())])
	if title.name_prompt != null:
		await _tap(JOY_BUTTON_A)
		await _frames(10)
		for letter: String in NAME.split(""):
			if not await _press_text(letter):
				break
		_said("name written: %s" % _text_of(_focused()))
		await _tap(JOY_BUTTON_START)
		await _frames(10)
		if title.name_prompt != null:
			_said("after Start the focus is on %s" % _text_of(_focused()))
			await _press_text("Listo")
	_said("named %s, focus on %s" % [shell.settings.player_name, _text_of(_focused())])
	await _press_text("Ajustes")
	await _press_text("Comodidad")
	await _press_text("Un toque")
	await _press_text("Agacharse")
	_said("one press %s, pace %s, focus on %s" % [shell.settings.one_press, shell.settings.toggles_pace, _text_of(_focused())])
	for i: int in 4:
		if shell.screen is TitleScreen and _text_of(_focused()).contains("Ajustes"):
			break
		await _tap(JOY_BUTTON_B)
		await _frames(10)
		_said("B: %s, focus on %s" % [shell.screen, _text_of(_focused())])
	_said("back at the title: %s, focus on %s" % [shell.screen, _text_of(_focused())])
	await _press_text("Jugar a solas")
	_said("a background to pick: focus on %s" % _text_of(_focused()))
	await _tap(JOY_BUTTON_A)
	await _frames(30)


func _apply_policy() -> void:
	super()
	# At sea it plays with its own hands, whatever the errands ashore are like.
	skill = 1.0


func _pump(count: int) -> void:
	for i: int in count:
		await _host.get_tree().process_frame
	if is_instance_valid(shell):
		session = shell.session
	_over = _over or not is_instance_valid(shell) or shell.flow != GameShell.Flow.RUN or session == null


func _enter_island() -> void:
	super()
	for agent: Agent in agents:
		agent.body = session.body(agent.peer)
		agent.body.player_input.enabled = true
	_wanted = false
	_said("island %d %s" % [int(_stop["index"]), _stop["id"]])


# The game steps itself; what RunBot counts by the step is counted by the decision.
func _step() -> void:
	_steps += 1
	if game_s >= _next_said_s:
		_next_said_s = game_s + SAID_EVERY_S
		var one: Agent = agents[0]
		_said("at %s, %s%s, energy %.0f" % [_text_time(), one.task, "" if one.arrived else " on the way", one.body.meters.energy if is_instance_valid(one.body) else 0.0])
	_measure(game_s - _before)
	_before = game_s
	if game_s >= DEADLINE_S and _stalled.is_empty():
		_stalled = "deadline on island %d (%s)" % [int(_stop.get("index", 0)), _describe()]
		_over = true
	if not is_instance_valid(shell) or shell.flow != GameShell.Flow.RUN:
		_over = true


func _text_time() -> String:
	return "%.0f s of day %d" % [WeatherManager.sky.clock.time_of_day_s, WeatherManager.sky.clock.day] if WeatherManager.sky != null else "no sky"


func _ashore() -> void:
	while not _over:
		if _everyone_left():
			_stick(Vector2.ZERO)
			return
		var agent: Agent = agents[0]
		if not is_instance_valid(agent.body):
			return
		var has_raft: bool = _raft() != null
		if has_raft and not _had_raft:
			_stop["built"] += 1
			_said("raft built")
		_had_raft = has_raft
		var raid: bool = _raid_on()
		_raid_was = raid
		_look()
		_watch_dogs()
		_watch_bulls()
		_watch_set_pieces()
		if session.capture != null and session.capture.playing and game_s - _skipped_at_s >= 2.0:
			_skipped_at_s = game_s
			await _tap(JOY_BUTTON_A)
		_keep_alive(agent.body)
		_window_s = _window_s + dt if agent.body.hud_holds_interact else 0.0
		if _window_s > READS_S:
			await _shut_window()
		var was: MoveIntent = agent.body.intent
		var task: StringName = agent.task
		agent.body.intent = MoveIntent.new()
		_drive(agent, raid)
		var want: MoveIntent = agent.body.intent
		agent.body.intent = was
		if agent.task != task and not agent.task.is_empty():
			_said("task %s%s" % [agent.task, ", raft %.0f, thirst %.0f, missing %s" % [_raft().integrity, agent.body.meters.thirst, _site().stage_missing_items() if _site() != null else {}] if agent.task == &"launch" and _raft() != null else ""])
		if agent.task_s > 25.0 and fmod(agent.task_s, 10.0) < dt and not (agent.arrived and agent.task in [&"work", &"launch", &"wait"]):
			_said("%s for %.0f s: arrived %s, at %s, goal %s, next %s, want %s %s, held %s, keeps %s, energy %.0f, prompt %s, %s" % [agent.task, agent.task_s, agent.arrived, agent.body.global_position, agent.goal, agent.path.slice(0, 2), want.direction, want.interact_held, was.interact_held, agent.body.player_input.keeps_press(), agent.body.meters.energy, " / ".join(shell.hud.prompt.lines()), _hands_say(agent.body)])
		await _play(agent, want, was, dt)
		if (tours_first or (agent.task == &"launch" and agent.arrived)) and not _toured.has(int(_stop["index"])) and not raid:
			_toured[int(_stop["index"])] = true
			_said("every window")
			await _tour(agent)
		while not _queue.is_empty() and not _over:
			var act: Dictionary = _queue.pop_front()
			await _do(agent, act)
		_step()


# What the game hears of the hands, for the line above.
func _hands_say(body: PlayerBody) -> String:
	return "stick %s, %s%s%s%s%s" % [Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down"), MovementStep.Move.keys()[body.movement_state], " menu" if body.menu_holds_input else "", " window" if body.hud_holds_interact else "", " gripped" if body.gripped else "", " captive" if body.captive else ""]


func _keep_alive(body: PlayerBody) -> void:
	if not safe or body.meters.dead:
		return
	for meter: DataEnums.Meter in [DataEnums.Meter.HEALTH, DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER]:
		if body.meters.value(meter) < 15.0:
			body.meters.add(meter, 50.0)
			saved += 1
			_said("kept alive: %s, %s" % [DataEnums.Meter.keys()[meter], _where(body)])


# Where the body is at sea, for the line above.
func _where(body: PlayerBody) -> String:
	for crossing: Crossing in shell.crossings:
		if is_instance_valid(crossing):
			return "%s, raft %.0f%s, energy %.0f, prompt %s" % [Crossing.Rider.keys()[crossing.rider_state(1)], crossing.integrity.value, " broken" if crossing.integrity.broken else "", body.meters.energy, " / ".join(shell.hud.prompt.lines())]
	return "ashore"


# `want` for `seconds`, by the pad: the stick leans, the triggers and A are pressed only where what the
# player does now (`was`) is not what is wanted.
func _play(agent: Agent, want: MoveIntent, was: MoveIntent, seconds: float) -> void:
	var body: PlayerBody = agent.body
	var until_s: float = game_s + seconds
	_since_tap_s += seconds
	_pace_s += seconds
	await _lean(want, was)
	var holds: bool = body.player_input.keeps_press()
	# A repair goes on by itself after its press, as for any player.
	var again: bool = not holds and _since_tap_s > (MEND_AGAIN_S if agent.task == &"mend" else AGAIN_S)
	if want.interact_held and (not _wanted or again):
		if holds:
			await _tap(JOY_BUTTON_A)
		_check_prompt(agent)
		_since_tap_s = 0.0
		await _tap(JOY_BUTTON_A)
	elif not want.interact_held and holds:
		await _tap(JOY_BUTTON_A)
	_wanted = want.interact_held
	await _frames(1)
	await _pass(want, until_s, seconds)


# The stick, and the pace it is walked at.
func _lean(want: MoveIntent, was: MoveIntent) -> void:
	_stick(want.direction)
	if want.crouch != was.crouch and _pace_s > 0.3:
		_pace_s = 0.0
		await _pull(JOY_AXIS_TRIGGER_LEFT)
	elif want.run != was.run and not want.crouch and want.direction != Vector2.ZERO and _pace_s > 0.3:
		_pace_s = 0.0
		await _tap(JOY_BUTTON_LEFT_SHOULDER)


# What is left of the `seconds` that `want` is for.
func _pass(_want: MoveIntent, until_s: float, _seconds: float) -> void:
	while game_s < until_s - 0.001 and not _over:
		await _frames(1)


# A thumb is not a ruler: a corner of the way counts as reached from a few pixels off.
func _walk(agent: Agent) -> bool:
	while not agent.path.is_empty() and agent.body.global_position.distance_to(agent.path[0]) <= (WAY_PX if agent.path.size() > 1 else END_PX):
		agent.path.pop_front()
	return super(agent)


# The thing the bot came for is what the prompt offers.
func _check_prompt(agent: Agent) -> void:
	if not is_instance_valid(agent.target) or not is_instance_valid(shell.hud):
		return
	var on: Interactable = shell.hud.prompt.target
	# A gull on the food is shooed off first, by the same button: as the prompt says.
	if on != null and on.get_parent() is Creature:
		return
	if on == null or not (on == agent.target or agent.target.is_ancestor_of(on)):
		_problem("came for %s and the prompt says %s" % [agent.target.name, " / ".join(shell.hud.prompt.lines())])


# --- what RunBot asks for by a call ------------------------------------------------------------------

func _use(agent: Agent, slot: int, use_index: int, target_peer: int) -> bool:
	if target_peer != 0:
		return super(agent, slot, use_index, target_peer)
	_queue.append({"act": &"use", "slot": slot, "use": use_index})
	return true


func _craft(_agent: Agent, raft: Raft) -> bool:
	_queue.append({"act": &"craft", "raft": raft, "recipe": MEND})
	return true


func _do(agent: Agent, act: Dictionary) -> void:
	_stick(Vector2.ZERO)
	if agent.body.player_input.keeps_press():
		await _tap(JOY_BUTTON_A)
	await _frames(4)
	match act["act"]:
		&"use":
			await _pad_use(agent, act["slot"], act["use"])
		&"craft":
			await _pad_craft(agent, act["raft"], act["recipe"])
	_since_tap_s = 0.0
	_wanted = false


# The D-pad to the item, then one press of X; the ring fills by itself.
func _pad_use(agent: Agent, slot: int, use_index: int) -> void:
	var strip: InventoryStrip = shell.hud.strip
	var item: StringName = agent.body.inventory.slots[slot].item_id
	if item.is_empty():
		return
	for i: int in strip.slot_count():
		if strip.selected == slot:
			break
		await _tap(JOY_BUTTON_DPAD_RIGHT)
	if strip.selected != slot:
		_problem("the D-pad never came to slot %d (%s), it is on %d" % [slot, item, strip.selected])
		return
	var sent: Array[int] = []
	var on_sent := func(_slot: int, index: int, _peer: int) -> void: sent.append(index)
	strip.use_sent.connect(on_sent)
	await _tap(JOY_BUTTON_X)
	for i: int in roundi(6.0 * FRAMES_PER_S):
		if not sent.is_empty() or not is_instance_valid(strip):
			break
		await _frames(1)
	if not is_instance_valid(strip):
		return
	strip.use_sent.disconnect(on_sent)
	if sent.is_empty():
		_problem("X did not use %s: %s" % [item, shell.hud.notice.text if shell.hud.notice != null else ""])
	elif sent[0] != use_index:
		_problem("X used %s another way: %d, not %d" % [item, sent[0], use_index])
	else:
		_said("used %s" % item)


# The raft's list opens with A at its work point; its rows by the D-pad, and A again.
func _pad_craft(agent: Agent, raft: Raft, recipe: StringName) -> void:
	if not is_instance_valid(raft):
		return
	var list: CraftList = shell.hud.craft_list
	if not await _stand_at(agent, raft.work_point):
		return
	await _tap(JOY_BUTTON_A)
	await _frames(4)
	if not list.is_open():
		_problem("A at the raft's work point opened no list")
		return
	var rows: int = list.recipe_count()
	for i: int in rows:
		if String(list._recipes[list.highlighted].id) == String(recipe):
			break
		await _tap(JOY_BUTTON_DPAD_DOWN)
	await _tap(JOY_BUTTON_A)
	await _frames(6)
	if list.is_open():
		_problem("the raft's list kept open: %s" % [list.row_texts()])
		await _tap(JOY_BUTTON_B)
	else:
		_said("raft list: %s" % recipe)


# Walks by the stick until the prompt offers `point`.
func _stand_at(agent: Agent, point: Interactable, limit_s: float = 4.0) -> bool:
	var frames: int = roundi(limit_s * FRAMES_PER_S)
	while frames > 0 and is_instance_valid(point) and _still_plays(agent):
		if shell.hud.prompt.target == point:
			_stick(Vector2.ZERO)
			await _frames(2)
			return true
		var to: Vector2 = point.global_position - agent.body.global_position
		_stick(to / 8.0 if to.length() < 8.0 else to.normalized())
		await _frames(2)
		frames -= 2
	_stick(Vector2.ZERO)
	if _still_plays(agent):
		_problem("no prompt for %s where it is: %s" % [point.name if is_instance_valid(point) else &"?", " / ".join(shell.hud.prompt.lines())])
	return false


# The run can end while the bot walks to somebody: then there is no HUD, and nobody to talk to.
func _still_plays(agent: Agent) -> bool:
	return not _over and is_instance_valid(shell) and shell.hud != null and is_instance_valid(agent.body) and not agent.body.meters.dead


func _run_task(agent: Agent) -> void:
	if not agent.arrived or not DIRECT.has(agent.task) or not is_instance_valid(agent.target):
		super(agent)
		return
	var on := agent.target as Interactable
	if on == null and agent.target is SolarStill:
		on = (agent.target as SolarStill).interactable
	agent.hold_s += dt
	var over: bool = on == null or not on.enabled or not on.usable_by(agent.body)
	match agent.task:
		&"well":
			over = over or not (agent.target as Well).bucket_up
		&"well_fix":
			over = over or not (agent.target as Well).broken
		&"heading":
			over = over or agent.hold_s > on.hold_time_s + 0.6
	if over or agent.hold_s > DIRECT_LIMIT_S:
		if not over:
			_problem("%s took no press" % agent.task)
			_bad[agent.target.get_instance_id()] = true
		_clear(agent)
		return
	agent.body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)


# --- the windows ------------------------------------------------------------------------------------

func _expect(right: bool, what: String, otherwise: String) -> void:
	if right:
		windows[what] = windows.get(what, 0) + 1
	else:
		_problem("%s: %s" % [what, otherwise])


# While the raft waits for the night: every window of a run opened, walked and closed, and a word with
# whoever is on the island.
func _tour(agent: Agent) -> void:
	_stick(Vector2.ZERO)
	if agent.body.player_input.keeps_press():
		await _tap(JOY_BUTTON_A)
	var menu: PauseMenu = shell.hud.pause_menu
	await _tap(JOY_BUTTON_BACK)
	await _frames(6)
	_expect(menu.view is MapPage, "map", "Back shows %s" % menu.view)
	await _tap(JOY_BUTTON_B)
	await _frames(6)
	_expect(not menu.visible and not _host.get_tree().paused, "map closed", "B left %s" % menu.view)
	await _tap(JOY_BUTTON_START)
	await _frames(6)
	_expect(menu.visible and _host.get_tree().paused, "pause", "Start did not pause")
	for page: Button in [menu.libreta_button, menu.map_button, menu.settings_button, menu.controls_button]:
		if not page.is_visible_in_tree():
			continue
		if not await _go_to(page.text, func(on: Control) -> bool: return on == page):
			continue
		await _tap(JOY_BUTTON_A)
		await _frames(6)
		_expect(menu.view != null, "%s by A" % page.text, "nothing opened")
		var inside: Control = _focused()
		for way: JoyButton in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT]:
			await _tap(way)
		_expect(inside == null or (_focused() != null and menu.view != null and menu.view.is_ancestor_of(_focused())), "%s by the D-pad" % page.text, "the focus went to %s" % _text_of(_focused()))
		await _tap(JOY_BUTTON_B)
		await _frames(6)
		_expect(menu.view == null and menu.visible and _focused() == page, "%s closed" % page.text, "view %s, focus on %s" % [menu.view, _text_of(_focused())])
	await _tap(JOY_BUTTON_B)
	await _frames(6)
	_expect(not menu.visible and not _host.get_tree().paused, "pause closed", "B did not go on")
	await _tour_card()
	_expect(not agent.body.intent.crouch, "standing after B", "the player ducked")
	for node: Node in _host.get_tree().get_nodes_in_group(NpcBody.GROUP) + _host.get_tree().get_nodes_in_group(CompanionState.GROUP):
		if not _still_plays(agent) or not is_instance_valid(node):
			break
		await _talk(agent, node as Node2D)
	if is_instance_valid(agent.body):
		_clear(agent)
	_wanted = false


func _tour_card() -> void:
	var strip: InventoryStrip = shell.hud.strip
	for i: int in strip.slot_count():
		if ItemUser.item_at(strip.body, strip.selected) != null:
			break
		await _tap(JOY_BUTTON_DPAD_RIGHT)
	if ItemUser.item_at(strip.body, strip.selected) == null:
		return
	await _tap(JOY_BUTTON_LEFT_STICK)
	await _frames(6)
	_expect(strip.card_shown(), "card", "one press of L3 shows none")
	await _tap(JOY_BUTTON_LEFT_STICK)
	await _frames(6)
	_expect(not strip.card_shown(), "card closed", "the next press leaves it")


# The window that holds the player now: a talk, a choice, a trade.
func _open_window() -> Control:
	for node: Node in shell.hud.find_children("*", "Control", true, false):
		if (node is NpcTalkPanel or node is HudHoldPanel) and node.call(&"is_open"):
			return node as Control
	return null


# A window that some press opened on the way and the run did not ask for: read, and shut as a player would.
func _shut_window() -> void:
	var open: PackedStringArray = []
	for node: Node in shell.hud.find_children("*", "Control", true, false):
		if node.has_method(&"is_open") and node.call(&"is_open"):
			open.append(String(node.get_script().get_global_name()))
	_said("shuts %s" % ", ".join(open))
	_window_s = 0.0
	await _tap(JOY_BUTTON_B)
	await _frames(12)


func _talk(agent: Agent, to: Node2D) -> void:
	var on := to.get(&"interactable") as Interactable
	if on == null or not on.enabled or not on.usable_by(agent.body):
		return
	var body: PlayerBody = agent.body
	_said("to talk to %s, %.0f tiles away" % [to.name, body.global_position.distance_to(on.global_position) / TILE])
	if body.global_position.distance_to(on.global_position) > PlayerBody.HOLD_REACH_PX:
		agent.path = _path(body.global_position, on.global_position)
		if agent.path.is_empty():
			return
		agent.running = false
		var until_s: float = game_s + 60.0
		while not agent.path.is_empty() and game_s < until_s and _still_plays(agent) and body.global_position.distance_to(on.global_position) > InteractionPicker.REACH_PX * 0.5:
			_keep_alive(body)
			_walk(agent)
			_stick(body.intent.direction)
			await _frames(4)
	if not await _stand_at(agent, on):
		return
	var said: String = " / ".join(shell.hud.prompt.lines())
	await _tap(JOY_BUTTON_A)
	# A talk may be a hold; one press fills it.
	for i: int in 180:
		if _open_window() != null:
			break
		await _frames(1)
	var window: Control = _open_window()
	if window == null:
		_said("no window after '%s'" % said)
		return
	var seen: PackedStringArray = []
	for i: int in 30:
		window = _open_window()
		if window == null:
			break
		if seen.is_empty() or seen[seen.size() - 1] != window.get_class() + String(window.name):
			seen.append(window.get_class() + String(window.name))
		await _try_window(window)
	_expect(_open_window() == null, "talk", "'%s' never closes" % said)
	_expect(not body.intent.crouch, "standing after a talk", "the player ducked")
	_said("talked: %s" % said)


# One turn of a window that holds the player: the card read on, or the rows walked and left alone.
func _try_window(window: Control) -> void:
	if window is NpcTalkPanel:
		await _tap(JOY_BUTTON_A)
		await _frames(30)
		return
	await _tap(JOY_BUTTON_DPAD_DOWN)
	await _tap(JOY_BUTTON_DPAD_UP)
	_said("%s: %s" % [window.get_script().get_global_name(), " / ".join((window as HudHoldPanel).row_texts())])
	await _tap(JOY_BUTTON_B)
	await _frames(30)


# --- at sea -----------------------------------------------------------------------------------------

func _at_sea() -> void:
	for i: int in 600:
		if _over or not shell.crossings.is_empty():
			break
		await _pump(1)
	if _over or shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	var agent: Agent = agents[0]
	_leak_seen.clear()
	_rolled.clear()
	agent.tied_for = -1.0
	_wanted = false
	_said("crossing %.0f s, %d beats, raft %.0f" % [crossing.plan.length_s, crossing.plan.events.size(), crossing.integrity.value])
	dt = SEA_STEP_S
	while not _over and is_instance_valid(crossing) and not crossing.finished:
		if not is_instance_valid(agent.body) or not crossing.peers().has(1):
			await _pump(1)
			continue
		_keep_alive(agent.body)
		var was: MoveIntent = agent.body.intent
		var want: MoveIntent = _ride_want(crossing, agent)
		await _play(agent, want, was, dt)
		_step()
	dt = LAND_STEP_S
	_stick(Vector2.ZERO)
	if is_instance_valid(crossing):
		_said("crossing over: raft %.0f%s" % [crossing.integrity.value, " broken" if crossing.integrity.broken else ""])


# One job at a time, by where a player stands and presses: back aboard, the lashings, the swell, a leak, a
# fin, what floats by, the paddles.
func _ride_want(crossing: Crossing, agent: Agent) -> MoveIntent:
	var body := agent.body
	var now: float = crossing.elapsed_s
	var state: Crossing.Rider = crossing.rider_state(1)
	agent.target = null
	if state == Crossing.Rider.IN_WATER:
		return _to_point(crossing, agent, _point(crossing, body, [RescuePoint.Kind.CLIMB, RescuePoint.Kind.REFLOAT]))
	var hit: float = crossing.plan.squall_hit_s()
	var cutter: CrossingBeat = CutterPass.beat_of(crossing.plan)
	var tie: bool = hit >= 0.0 and now >= hit - 2.5 and now < hit + UNTIE_AFTER_S
	if cutter != null:
		tie = tie or (now >= cutter.time_s - 2.5 and now < cutter.time_s + crossing.cutter.tuning.sweep_s and crossing.cutter.phase(crossing) != CrossingCutter.Phase.CHASE)
	if tie != (state == Crossing.Rider.TIED) and crossing.integrity.intact():
		return _to_point(crossing, agent, _point(crossing, body, [RescuePoint.Kind.LASH]))
	if state == Crossing.Rider.TIED:
		return MoveIntent.new()
	if crossing.swell.coming(crossing) != null:
		for node: Node in crossing.find_children("*", "", true, false):
			var brace := node as BracePoint
			if brace != null and brace.enabled and brace.usable_by(body):
				return _to_point(crossing, agent, brace)
	for kind: RescuePoint.Kind in [RescuePoint.Kind.PLUG, RescuePoint.Kind.SHOO, RescuePoint.Kind.GRAB]:
		var job := _point(crossing, body, [kind])
		if job != null and job.global_position.distance_to(_on_deck(crossing, job.global_position)) < InteractionPicker.REACH_PX - 1.0:
			return _to_point(crossing, agent, job)
	var target: float = _clear_position(crossing, now)
	if absf(target - crossing.steer.position) < 0.3:
		return MoveIntent.new()
	for point: RescuePoint in _points(crossing, body, [RescuePoint.Kind.PADDLE]):
		if (point.side == CrossingSteer.EAST) == (target > crossing.steer.position):
			return _to_point(crossing, agent, point)
	return MoveIntent.new()


func _points(crossing: Crossing, body: PlayerBody, kinds: Array) -> Array[RescuePoint]:
	var found: Array[RescuePoint] = []
	for node: Node in _host.get_tree().get_nodes_in_group(Interactable.GROUP):
		var point := node as RescuePoint
		if point != null and point.crossing == crossing and point.enabled and kinds.has(point.kind) and point.usable_by(body):
			found.append(point)
	return found


func _point(crossing: Crossing, body: PlayerBody, kinds: Array) -> RescuePoint:
	var best: RescuePoint = null
	for point: RescuePoint in _points(crossing, body, kinds):
		if best == null or point.global_position.distance_to(body.global_position) < best.global_position.distance_to(body.global_position):
			best = point
	return best


# Up to the edge of the deck, not over it.
func _on_deck(crossing: Crossing, at: Vector2) -> Vector2:
	var deck: Rect2 = crossing.deck_rect().grow(-4.0)
	return at.clamp(deck.position, deck.end)


# A press once the prompt offers `point`, the way there until then.
func _to_point(crossing: Crossing, agent: Agent, point: Interactable) -> MoveIntent:
	if point == null:
		return MoveIntent.new()
	agent.target = point
	if shell.hud.prompt.target == point:
		return MoveIntent.create(Vector2.ZERO, false, false, true)
	var at: Vector2 = point.global_position
	if crossing.rider_state(1) != Crossing.Rider.IN_WATER:
		at = _on_deck(crossing, at)
	var to: Vector2 = at - agent.body.global_position
	if to.length() < 3.0:
		# A job that goes before this one from here (a remora beside the paddle) is done first, as anyone would.
		var first: Interactable = shell.hud.prompt.target
		if is_instance_valid(first) and first is RescuePoint and first.priority > point.priority:
			return MoveIntent.create(Vector2.ZERO, false, false, true)
		# The prompt keeps its thing for a moment under whoever walks (InteractPrompt.STEADY_S): it is asked standing still.
		# What floats by may go out of reach just then.
		if agent.body.intent.direction == Vector2.ZERO and point.reaches(agent.body.global_position, InteractionPicker.REACH_PX) and not _rolled.has("offer%d" % point.get_instance_id()):
			_rolled["offer%d" % point.get_instance_id()] = true
			_problem("standing on %s the prompt says %s" % [RescuePoint.Kind.keys()[(point as RescuePoint).kind] if point is RescuePoint else String(point.name), " / ".join(shell.hud.prompt.lines())])
		return MoveIntent.new()
	return MoveIntent.create(to / 16.0 if to.length() < 16.0 else to.normalized(), false, false, false)


func _settle() -> void:
	var before: int = shell.travel.history.current_index() if is_instance_valid(shell) and shell.travel != null else 0
	_stick(Vector2.ZERO)
	for i: int in 3600:
		await _pump(1)
		if _over:
			return
		if session.capture != null and session.capture.playing and game_s - _skipped_at_s >= 2.0:
			_skipped_at_s = game_s
			await _tap(JOY_BUTTON_A)
		if shell.crossings.is_empty() and is_instance_valid(shell.island) and shell.island.get_instance_id() != _entered_id and not session.has_left(1):
			break
	if shell.travel.history.current_index() == before and shell.island.get_instance_id() == _entered_id:
		_problem("no new island after the crossing")
		_over = true
		_stalled = "no new island"
		return
	await _frames(30)
	_enter_island()


# The ending's pages and the summary, by the pad: back to the title.
func _end() -> void:
	_stick(Vector2.ZERO)
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = roundi(FRAMES_PER_S)
	await _frames(60)
	# The shell's clock is the bot's: it runs on, for the moment the summary takes no presses.
	if is_instance_valid(shell) and shell.screen is SummaryScreen:
		await _read_the_end(shell.screen as SummaryScreen)
	_host.get_tree().physics_frame.disconnect(_count_time)
	await _close_game()
	await super()


# What has to go before the shell does.
func _close_game() -> void:
	pass


func _read_the_end(summary: SummaryScreen) -> void:
	var pages: int = 0
	while is_instance_valid(summary) and summary.ending != null and pages < 120:
		pages += 1
		await _tap(JOY_BUTTON_A)
		await _frames(20)
	_expect(summary.ending == null, "ending", "still on a page after %d presses" % pages)
	await _frames(120)
	_said("summary after %d presses: focus on %s, rows %s" % [pages, _text_of(_focused()), summary.rows()])
	_expect(_focused() == summary.restart_button or _focused() == summary.home_button, "summary", "focus on %s" % _text_of(_focused()))
	if summary.recuerdos_button.is_visible_in_tree() and await _go_to("Recuerdos", func(on: Control) -> bool: return on == summary.recuerdos_button):
		await _tap(JOY_BUTTON_A)
		await _frames(20)
		await _tap(JOY_BUTTON_B)
		await _frames(20)
		_expect(_focused() == summary.recuerdos_button, "Recuerdos closed", "focus on %s" % _text_of(_focused()))
	await _go_to("home", func(on: Control) -> bool: return on == summary.home_button)
	await _tap(JOY_BUTTON_A)
	await _frames(30)
	_expect(shell.flow == GameShell.Flow.TITLE and _focused() != null, "title again", "flow %d, focus on %s" % [shell.flow, _text_of(_focused())])
