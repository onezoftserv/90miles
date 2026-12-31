class_name PhoneFrame
extends Node
## con-los-dedos: the game on a phone. The game itself (GameShell) is the one a computer runs, drawn in a
## view of exactly 640×360 in the middle of the glass; this is what stands round it: the scale that fits,
## the touch buttons over it and in the bars at its sides, each finger's way to the right place, and
## the phone's own habits (the back gesture, leaving the app). On a phone PhoneDoor brings the program here once
## the game is ready (project.godot, run/main_scene.mobile): on a computer none of this is loaded.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const EVEN_DOTS: Shader = preload("res://scenes/phone/even_dots.gdshader")
## A phone that falls behind makes at most this many steps of the world a picture: a slow moment, and not
## pictures longer and longer (the engine's own 8).
const MAX_STEPS: int = 4
## The same while a night runs fast: nobody steers then, and more of them make it shorter.
const FAST_STEPS: int = 8
## A tap this far from a menu's button (in the picture's pixels) still presses it.
const TAP_REACH: float = 14.0
## Clear of the keyboard that covers the lower half, this many of the picture's pixels under the field.
const KEYBOARD_GAP: float = 12.0
## A build made to be tried on a phone (the "phone_trial" feature of its export) says how fast it goes.
const TRIAL_FEATURE: String = "phone_trial"
const READOUT_S: float = 0.5
## The readout is at the right (at the left for a left hand), over the bar between its buttons, or over the menu's button with no bars;
## its numbers take this much. In the picture's pixels.
const READOUT_BAR_Y: float = 52.0
const READOUT_Y: float = 12.0
const READOUT_NUMBERS: Vector2 = Vector2(80.0, 48.0)
const MEASURE_LETTERS: float = 16.0
const MEASURE_GROUND: Color = Color("14203a")
## Such a build also writes a line in the phone's log this often, and whenever the screen changes.
const LOG_S: float = 2.0
## How often the phone is asked where its camera hole is: turned round, the other bar has it.
const SAFE_S: float = 0.5
## How often a phone that hosts is asked where it can be found: its owner may be sharing its Wi-Fi right now.
const NET_S: float = 2.0

## Where the settings live; tests point it elsewhere.
@export var settings_path: String = GameSettings.DEFAULT_PATH
## When the title was first seen whole, in milliseconds since the program began; 0 before that.
static var opened_ms: int = 0

var shell: GameShell = null
## What of the screen the camera hole and the round corners leave, in its pixels; tests answer it.
var safe_area: Callable = func() -> Rect2: return Rect2(DisplayServer.get_display_safe_area()) if OS.has_feature("mobile") else Rect2()
var fit: PhoneFit = PhoneFit.new(PhoneFit.BASE)
var call: PhoneCall = PhoneCall.new()
## en-la-mano: its own words where the game's name keys or a computer.
var words: PhoneWords = PhoneWords.new()
## un-momentico: what it adds to the line that covers the picture while a run loads.
var wait: PhoneWait = PhoneWait.new()
## la-pantalla-en-negro: the picture back when the phone lost it.
var surface: PhoneSurface = PhoneSurface.new()
## el-borde-es-tuyo: whose the screen's edges are.
var edges: PhoneEdges = PhoneEdges.new()
## que-duerma-la-pantalla: when the phone may put its screen out.
var nap: PhoneNap = PhoneNap.new()
## con-el-telefono-callao: whether the phone can be heard.
var quiet: PhoneQuiet = PhoneQuiet.new()
## a-su-paso: how many pictures a second it is asked for. Its screen may offer 120: the game moves at 60.
var pace: PhonePace = PhonePace.new()
## telefono-humilde: what is looked at in every other picture when there are 30.
var thrift: PhoneThrift = PhoneThrift.new()
## In a copy made to be tried: the measure that runs, or null.
var measure: PhoneMeasure = null
# What it found, over everything until a finger comes.
var _found: Label = null
# The fingers on the glass, and whether any hand has done anything since the last picture.
var _down: Dictionary[int, bool] = {}
var _stirred: bool = false
## con-mando-y-teclas: the finger that only brought the buttons back, or -1.
var _showed_by: int = -1
## toca-la-fila: a finger in the windows of a run.
var panels: FingerPanels = FingerPanels.new()
# The finger in one of them, or -1.
var _panel_finger: int = -1
# The finger that is the picture's, as a mouse would be, or -1.
var _picture_finger: int = -1
# The button or field that finger landed on, or null.
var _pressed: Control = null
# Where that finger is, in the picture's pixels.
var _finger_at: Vector2 = Vector2.ZERO
# The lists that still move after a finger let them go, and those that wait for the finger to be lifted.
var _gliding: Array[ScrollContainer] = []
var _held_lists: Array[ScrollContainer] = []
var _keyboard_px: int = 0
var _safe: Rect2 = Rect2()
var _safe_s: float = 0.0
var _net_s: float = 0.0
var _net_said: String = ""
var _readout_s: float = 0.0
var _log_s: float = 0.0
var _logged: String = ""
# Only in a build made to be tried.
var _speed: PhoneSpeed = null
# What the rest of the program was set to before this frame stood in it.
var _before: Dictionary[StringName, Variant] = {}
var _dots: ShaderMaterial = ShaderMaterial.new()

@onready var picture: SubViewportContainer = $Picture
@onready var view: SubViewport = $Picture/View
@onready var controls: TouchControls = $Glass/TouchControls
@onready var bag: TouchBag = $Glass/TouchBag
@onready var readout: Label = $Glass/Readout


func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dots.shader = EVEN_DOTS
	TouchNames.on = true
	if PhoneMeasure.asked:
		PhoneMeasure.asked = false
		PhoneMeasure.write_settings()
		settings_path = PhoneMeasure.PATH
		measure = PhoneMeasure.new(self)
	InputLabels.forget()
	_teach_symbols()
	words.speak()
	_first_choices()
	if OS.has_feature(TRIAL_FEATURE):
		say_speed()
	_before = {
		&"trail": RunTrail.enabled,
		&"mouse": Input.emulate_mouse_from_touch, &"fps": Engine.max_fps, &"steps": Engine.max_physics_steps_per_frame, &"ticks": Engine.physics_ticks_per_second,
		&"back": get_tree().quit_on_go_back,
		&"scale": get_window().content_scale_mode, &"root": (multiplayer as SceneMultiplayer).root_path,
	}
	Input.emulate_mouse_from_touch = false
	Engine.max_fps = pace.limit()
	Engine.max_physics_steps_per_frame = MAX_STEPS
	get_tree().quit_on_go_back = false
	# The glass is drawn at the screen's own pixels; only the game's view is 640×360.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	# A run's messages name nodes by their path from here, as a computer's do from its root.
	(multiplayer as SceneMultiplayer).root_path = view.get_path()
	# un-fallo-en-el-telefono: the trail looks for the game at the program's root, and on a phone that is this frame.
	if get_tree().current_scene == self:
		RunTrail.enabled = true
		open_softly()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.framed = true
	# As under a computer's root: a pause stops the run, and only this frame goes on.
	shell.process_mode = Node.PROCESS_MODE_PAUSABLE
	shell.settings_path = settings_path
	view.gui_focus_changed.connect(_on_focus)
	view.add_child(shell)
	wait.follow(shell)
	if _speed != null:
		var before: String = FaultReport.log_before()
		print("PHONE LAST %s" % ("none" if before.is_empty() else "crashed" if FaultReport.crashed(before) else "closed"))
	controls.shell = shell
	controls.bag = bag
	bag.shell = shell
	get_window().size_changed.connect(_lay_out)
	# Before anything of the game hears the event, so what it names is already the right button.
	get_window().window_input.connect(_watch_hands)
	Input.joy_connection_changed.connect(_on_pad_connected)
	_lay_out()
	if measure != null:
		add_child(measure)


# What a phone's player would choose in "Comodidad", on the first launch: words big enough to read in
# the hand, and work that needs one press instead of a thumb held on the glass.
func _first_choices() -> void:
	if FileAccess.file_exists(settings_path):
		return
	var settings := GameSettings.load_from(settings_path)
	settings.text_size = Letra.Size.LARGE
	settings.one_press = true
	settings.save()


## sin-un-salto: the title comes up out of the ground that the phone has shown since the tap on the icon.
func open_softly() -> PhoneOpening:
	var opening := PhoneOpening.new(view)
	opening.cleared.connect(func() -> void:
		if opened_ms == 0:
			opened_ms = Time.get_ticks_msec()
		if OS.has_feature(TRIAL_FEATURE):
			print("PHONE OPENS after %d ms" % Time.get_ticks_msec()))
	add_child(opening)
	return opening


## Shows how fast it goes and what went wrong, as a copy made to be tried does.
func say_speed() -> void:
	_speed = PhoneSpeed.new()
	OS.add_logger(_speed)
	readout.visible = true
	wait.reports = true


## Where the readout's numbers are, in the screen's pixels.
func readout_numbers() -> Rect2:
	var top: float = READOUT_BAR_Y if fit.has_bars() else READOUT_Y
	var from: float = fit.left() if controls.left_handed and fit.has_bars() else fit.right() - READOUT_NUMBERS.x
	return Rect2(Vector2(from, top) * fit.scale, READOUT_NUMBERS * fit.scale)


# Every window the game opens passes here before it is shown.
func _on_node(node: Node) -> void:
	var list := node as ScrollContainer
	if list != null:
		# FingerMenus may move one, and it passes again.
		if list.scroll_started.is_connected(_glides):
			return
		list.scroll_deadzone = FingerMenus.DEADZONE
		list.scroll_started.connect(_glides.bind(list, true))
		list.scroll_ended.connect(_glides.bind(list, false))
		list.tree_exiting.connect(_glides.bind(list, false))
	elif node is GlassPicture:
		(node as GlassPicture).glass = controls
	elif FingerMenus.knows(node):
		node.ready.connect(FingerMenus.lay_out.bind(node), CONNECT_ONE_SHOT)
	elif PhoneThrift.knows(node):
		if node.is_node_ready():
			thrift.take(node)
		else:
			node.ready.connect(thrift.take.bind(node), CONNECT_ONE_SHOT)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_on_node)
	get_window().window_input.disconnect(_watch_hands)
	Input.joy_connection_changed.disconnect(_on_pad_connected)
	TouchNames.on = false
	TouchNames.away = false
	RunTrail.enabled = _before[&"trail"]
	words.forget()
	InputLabels.forget()
	Input.emulate_mouse_from_touch = _before[&"mouse"]
	Engine.max_fps = _before[&"fps"]
	Engine.max_physics_steps_per_frame = _before[&"steps"]
	Engine.physics_ticks_per_second = _before[&"ticks"]
	if _speed != null:
		OS.remove_logger(_speed)
	get_tree().quit_on_go_back = _before[&"back"]
	get_window().content_scale_mode = _before[&"scale"]
	(multiplayer as SceneMultiplayer).root_path = _before[&"root"]
	# Last: the window laid the glass out once more as it got its scale back.
	SiteArrow.frame = SiteArrow.FRAME
	controls.place_written(false)
	WrittenSounds.unasked = false


# The prompts' letters for the buttons, after every other letter of the game's two fonts.
func _teach_symbols() -> void:
	for pair: Array in [[HudStyle.FONT, TouchNames.SYMBOLS_PATH], [Letra.MENU_FONT.base_font, TouchNames.LARGE_SYMBOLS_PATH]]:
		var font := pair[0] as Font
		var symbols := load(pair[1]) as Font
		if not font.fallbacks.has(symbols):
			var known: Array[Font] = font.fallbacks.duplicate()
			known.append(symbols)
			font.fallbacks = known


func _lay_out() -> void:
	_safe = safe_area.call()
	fit = PhoneFit.new(Vector2(get_window().size), _safe)
	controls.left_handed = shell.settings.left_handed
	picture.scale = Vector2(fit.scale, fit.scale)
	# llena-la-pantalla: between two whole numbers nearest makes one column wider than the next.
	var whole: bool = fit.is_whole()
	picture.material = null if whole else _dots
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if whole else CanvasItem.TEXTURE_FILTER_LINEAR
	_dots.set_shader_parameter(&"zoom", fit.scale)
	readout.scale = Vector2.ONE * floorf(fit.scale)
	readout.position = Vector2(readout_numbers().end.x - readout.size.x * readout.scale.x, readout_numbers().position.y)
	controls.lay_out(fit)
	bag.lay_out(fit, controls.bag_room(TouchBag.TOP_PX))
	if _speed != null:
		print("PHONE NUMBERS %s" % Vector2i(readout_numbers().get_center()))
	SiteArrow.frame = SiteArrow.FRAME if TouchNames.away else controls.arrow_frame()
	controls.place_written(not TouchNames.away)
	_place_picture()


# In the middle, or higher while the phone's keyboard is up and would cover what is being written.
func _place_picture() -> void:
	var at: Vector2 = fit.picture().position
	var field := view.gui_get_focus_owner() as LineEdit
	if _keyboard_px > 0 and field != null:
		var under: float = at.y + (field.get_global_rect().end.y + KEYBOARD_GAP) * fit.scale
		at.y -= maxf(0.0, under - (fit.screen.y - _keyboard_px))
	picture.position = at.floor()


## Whether somebody is walking the island or the sea: no menu, no window and no load over it.
func is_played() -> bool:
	return controls.mode == TouchControls.Mode.PLAY and not shell.load_wait.is_up()


func _keep_pace(delta: float) -> void:
	pace.saves = shell.settings.saves_battery
	pace.pass_time(delta, _stirred or not _down.is_empty() or Input.is_anything_pressed())
	_stirred = false
	pace.drawn(Time.get_ticks_usec(), is_played())
	thrift.picture(delta, pace.limit() == PhonePace.EVEN)
	# While everybody sleeps the night runs fast, in as many steps as it needs (RestKeeper).
	var fast: bool = Engine.time_scale > 1.0
	Engine.max_physics_steps_per_frame = FAST_STEPS if fast else MAX_STEPS
	if not fast:
		Engine.physics_ticks_per_second = pace.limit()
	if Engine.max_fps == pace.limit():
		return
	Engine.max_fps = pace.limit()
	if _speed != null:
		print("PHONE PACE %d" % Engine.max_fps)


func _process(delta: float) -> void:
	_keep_pace(delta)
	edges.keep(fit, TouchNames.glass() and is_played())
	nap.pass_time(delta, controls.mode == TouchControls.Mode.PLAY or NetManager.is_online() or shell.is_joining())
	if quiet.pass_time(delta) and _speed != null:
		print("PHONE SOUND %d" % quiet.heard)
	WrittenSounds.unasked = quiet.writes(shell.settings)
	if shell.settings.left_handed != controls.left_handed:
		_lay_out()
	if _speed != null:
		_say_speed(delta)
	panels.watch(_hud())
	_safe_s += delta
	if _safe_s >= SAFE_S:
		_safe_s = 0.0
		if safe_area.call() != _safe:
			_lay_out()
	_net_s += delta
	if _net_s >= NET_S:
		_net_s = 0.0
		_watch_network()
	var tall: int = DisplayServer.virtual_keyboard_get_height() if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0
	if tall != _keyboard_px:
		_keyboard_px = tall
		_place_picture()


# hospeda-el-telefono: the lobby says the address the phone has now, not the one it had when it opened.
func _watch_network() -> void:
	var join := shell.screen as JoinScreen
	if join != null and join.knock_screen != null:
		join.knock_screen.look_again()
	var info: NetHostInfo = NetManager.host_info()
	if info == null or info.port <= 0:
		return
	if _speed != null:
		_log_network()
	var now: PackedStringArray = NetPeers.own_addresses()
	if now == info.addresses:
		return
	var lobby := shell.screen as LobbyScreen
	# A window over the lobby keeps its focus, and what is being written in it: later, then.
	if lobby != null and (lobby.invite_screen != null or lobby.pinta_screen != null or lobby.oficio_screen != null or lobby.clave_screen != null or lobby.confirm != null):
		return
	info.addresses = now
	if lobby != null:
		lobby.set_addresses(now, info.port)


# The frame starts again, in the measure's own profile or back in the player's.
func _begin_measure(on: bool) -> void:
	PhoneMeasure.asked = on
	if not on:
		PhoneMeasure.forget_files()
	get_tree().reload_current_scene.call_deferred()


## What the measure found, until a finger comes.
func show_measure(text: String) -> void:
	var page := Label.new()
	page.text = text
	page.label_settings = null
	page.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_theme_font_size_override(&"font_size", roundi(MEASURE_LETTERS * floorf(fit.scale)))
	var ground := StyleBoxFlat.new()
	ground.bg_color = MEASURE_GROUND
	page.add_theme_stylebox_override(&"normal", ground)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.offset_left = fit.left() * fit.scale + 20.0
	page.offset_right = -page.offset_left - READOUT_NUMBERS.x * fit.scale
	readout.get_parent().add_child(page)
	_found = page


func _log_network() -> void:
	var said := PackedStringArray()
	for adapter: Dictionary in NetPeers.adapters():
		for address: String in adapter["addresses"]:
			if not address.contains(":"):
				said.append("%s %s" % [adapter["name"], address])
	if " · ".join(said) != _net_said:
		_net_said = " · ".join(said)
		print("PHONE NET %s" % _net_said)


func _say_speed(delta: float) -> void:
	_speed.frame(Time.get_ticks_usec(), Engine.get_physics_frames())
	_readout_s -= delta
	if _readout_s > 0.0:
		return
	_readout_s = READOUT_S
	readout.text = ("%s\n%s" % [_speed.text().replace(" · ", "\n").replace("fps", "fps/%d" % Engine.max_fps), _speed.trouble()]).strip_edges()
	_log(READOUT_S)


func _log(passed: float) -> void:
	_log_s -= passed
	var now: String = "%s %s" % [GameShell.Flow.keys()[shell.flow], TouchControls.Mode.keys()[controls.mode]]
	if now != _logged or _log_s <= 0.0:
		_logged = now
		_log_s = LOG_S
		var player := controls.body()
		var at: int = roundi(player.global_position.x) if player != null else 0
		print("PHONE %s · %s @ %d · %s · %s" % [now, shell.settings.player_name, at, _speed.text(), str(fit.screen)])


# A window that opens gives its text field the focus; the phone's keyboard waits until the field is tapped.
func _on_focus(control: Control) -> void:
	var field := control as LineEdit
	if field != null:
		field.virtual_keyboard_enabled = false


func _write_in(at: Vector2) -> void:
	var field := view.gui_get_focus_owner() as LineEdit
	if field == null or not field.get_global_rect().has_point(at):
		return
	field.unedit()
	field.virtual_keyboard_enabled = true
	field.edit()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			go_back()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			surface.left()
			if is_node_ready():
				_down.clear()
				_showed_by = -1
				controls.let_all_go()
				bag.let_go()
				if _map() != null:
					_map().let_go()
				_lift_picture_finger()
				_lift_panel_finger()
				keep_run()
				if what == NOTIFICATION_APPLICATION_PAUSED:
					call.leave(shell)
		# The one that comes even when nothing is drawn: RESUMED waits for a picture.
		NOTIFICATION_APPLICATION_FOCUS_IN:
			surface.came_back()
			nap.touched()
		NOTIFICATION_APPLICATION_RESUMED:
			if is_node_ready():
				call.come_back(shell)


## The phone's back: out of a window or a menu, and from play to the pause menu.
func go_back() -> void:
	if shell.load_wait.is_up():
		return
	controls.tap(&"menu" if controls.mode == TouchControls.Mode.PLAY else &"back")


## The phone may end the game without a word once it is out of sight: the run is written before.
func keep_run() -> void:
	if not is_instance_valid(shell) or not is_instance_valid(shell.session):
		return
	var keeper := RunSaveKeeper.of(shell.session)
	if keeper != null:
		# Alone, nobody else is playing it: it can be gone on with at once.
		keeper.save(shell.session.peer_ids().size() > 1)


# --- fingers ----------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	var moved := event as InputEventScreenDrag
	if touch != null:
		if touch.canceled:
			# The phone took the finger away (a gesture of its own, a call): it chose nothing.
			if controls.release(touch.index) or bag.release(touch.index) or (_map() != null and _map().release(touch.index, true)):
				pass
			elif touch.index == _picture_finger:
				_lift_picture_finger()
			elif touch.index == _panel_finger:
				_lift_panel_finger()
		elif touch.pressed:
			_land(touch.index, touch.position)
		else:
			_lift(touch.index, touch.position)
		if not touch.pressed and touch.index == _showed_by:
			_showed_by = -1
	elif moved != null:
		if controls.drag(moved.index, fit.to_units(moved.position)) or bag.drag(moved.index, _on_picture(moved.position)):
			pass
		elif _map() != null and _map().drag(moved.index, _on_picture(moved.position)):
			pass
		elif moved.index == _picture_finger:
			_point(_on_picture(moved.position), true)
		elif moved.index == _panel_finger:
			panels.drag(_on_picture(moved.position))
	else:
		return
	get_viewport().set_input_as_handled()


# con-mando-y-teclas: whether the player plays on the glass or with something in their hands.
func _watch_hands(event: InputEvent) -> void:
	var pushed := event as InputEventJoypadMotion
	# A stick at rest drifts: nobody is there.
	if pushed == null or absf(pushed.axis_value) >= InputLabels.PUSHED:
		nap.touched()
		_stirred = true
	var touch := event as InputEventScreenTouch
	if touch != null and touch.pressed:
		_down[touch.index] = true
	elif touch != null:
		_down.erase(touch.index)
	if touch != null and touch.pressed and TouchNames.away:
		put_glass(true)
		# The finger that brings the buttons back must not press one unseen.
		_showed_by = touch.index
	elif not TouchNames.away and PhoneHands.picks_up(event, view.gui_get_focus_owner() is LineEdit):
		put_glass(false)
		_name_buttons(InputLabels.device_after(event, InputLabels.current))


## The buttons on the glass, there or put away. Nothing of theirs stays pressed.
func put_glass(there: bool) -> void:
	controls.let_all_go()
	bag.let_go()
	_lift_picture_finger()
	_lift_panel_finger()
	TouchNames.away = not there
	words.in_fingers(there)
	controls.visible = there
	SiteArrow.frame = controls.arrow_frame() if there else SiteArrow.FRAME
	controls.place_written(there)
	if there:
		_name_buttons(InputLabels.Device.GAMEPAD)


func _name_buttons(device: InputLabels.Device) -> void:
	InputLabels.current = device
	if _hud() != null:
		_hud().set_device(device)
		# The glass and a gamepad are one device to it, and their buttons have other names.
		_hud().strip.refresh()


# A gamepad that is gone, or has no battery left, leaves nobody without buttons.
func _on_pad_connected(_device: int, connected: bool) -> void:
	if not connected and TouchNames.away and InputLabels.current == InputLabels.Device.GAMEPAD:
		put_glass(true)


func _land(finger: int, at: Vector2) -> void:
	if finger == _showed_by and controls.mode == TouchControls.Mode.PLAY:
		return
	if shell.load_wait.is_up():
		return
	if is_instance_valid(_found):
		_found.queue_free()
		# What it covered is not what this finger meant.
		if not readout_numbers().has_point(at):
			return
	if _asleep():
		if not controls.press_asleep(finger, fit.to_units(at)):
			_keeper().ask_wake()
		return
	if finger != _showed_by and controls.press(finger, fit.to_units(at)):
		return
	if not _list_open() and bag.press(finger, _on_picture(at)):
		return
	if _map() != null and _map().press(finger, _on_picture(at)):
		return
	if _picture_finger >= 0:
		return
	if _speed != null and readout_numbers().has_point(at):
		if shell.screen is TitleScreen:
			_begin_measure(measure == null)
			return
		# Whoever tries it can choose with their own eyes.
		pace.by_hand = PhonePace.EVEN if Engine.max_fps == PhonePace.FULL else PhonePace.FULL
		return
	if _close_list(_on_picture(at)):
		return
	if _panel_finger < 0 and panels.press(_hud(), _on_picture(at)):
		_panel_finger = finger
		return
	_picture_finger = finger
	var gliding: Array[ScrollContainer] = _gliding.duplicate()
	_hold_lists()
	var on: Vector2 = _aimed(_on_picture(at))
	_point(on, false)
	_finger_at = _on_picture(at)
	_pressed = _under()
	_let_through(_pressed)
	_click(on, true)
	# A finger on a list that still glides stops it, and chooses nothing.
	if _pressed != null and gliding.any(func(list: ScrollContainer) -> bool: return list.is_ancestor_of(_pressed)):
		_pressed.notification(Control.NOTIFICATION_SCROLL_BEGIN)


# en-la-mano: a tap anywhere gets a player who sleeps or sits up, as any key does.
func _asleep() -> bool:
	return controls.mode == TouchControls.Mode.PLAY and _keeper() != null and _keeper().local_state() != RestKeeper.State.AWAKE


func _keeper() -> RestKeeper:
	return shell.session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper if is_instance_valid(shell.session) else null


# The chart that is open, or null.
func _map() -> FingerMap:
	return get_tree().get_first_node_in_group(FingerMap.GROUP) as FingerMap


# The run's HUD, or null outside one.
func _hud() -> RunHud:
	return shell.hud if is_instance_valid(shell.hud) else null


func _lift_panel_finger() -> void:
	_panel_finger = -1
	panels.cancel()


func _lift(finger: int, at: Vector2) -> void:
	if finger == _panel_finger:
		_panel_finger = -1
		panels.release()
		return
	if controls.release(finger) or bag.release(finger) or (_map() != null and _map().release(finger)) or finger != _picture_finger:
		return
	var on: Vector2 = _on_picture(at)
	# A fingertip rolls as it lifts: near what it pressed, it lifts from there.
	if is_instance_valid(_pressed) and _pressed.is_visible_in_tree() and not _list_open() and _off(_pressed, on) < TAP_REACH:
		on = _inside(_pressed, on)
	_point(on, true, _on_picture(at))
	_click(on, false)
	_picture_finger = -1
	_pressed = null
	_free_lists()
	_write_in(on)


func _lift_picture_finger() -> void:
	if _picture_finger >= 0:
		_picture_finger = -1
		_pressed = null
		# Off the button first: let go over it, it would be pressed.
		_point(Vector2(-1.0, -1.0), true, _finger_at)
		_click(Vector2(-1.0, -1.0), false)
		_free_lists()


func _glides(list: ScrollContainer, on: bool) -> void:
	_gliding.erase(list)
	if on:
		_gliding.append(list)


# A list brings what has the focus into sight, for a gamepad. Under a finger, which gives the focus to what it
# lands on, the list stays where it is.
func _hold_lists() -> void:
	_held_lists.clear()
	for node: Node in view.find_children("*", "ScrollContainer", true, false):
		var list := node as ScrollContainer
		if list.follow_focus:
			list.follow_focus = false
			_held_lists.append(list)


func _free_lists() -> void:
	for list: Variant in _held_lists:
		if is_instance_valid(list):
			(list as ScrollContainer).follow_focus = true
	_held_lists.clear()


func _on_picture(at: Vector2) -> Vector2:
	return (at - picture.position) / fit.scale


# The lists a picker opens stand over everything else.
func _lists() -> Array[Window]:
	return view.get_embedded_subwindows().filter(func(window: Window) -> bool: return window.visible and window is Popup)


func _list_open() -> bool:
	return not _lists().is_empty()


# A finger beside an open list closes it and does nothing more, as a click does on a computer; Godot does
# not close one that is open inside a view.
func _close_list(at: Vector2) -> bool:
	var open: Array[Window] = _lists()
	if open.is_empty() or open.any(func(list: Window) -> bool: return Rect2(list.position, list.size).has_point(at)):
		return false
	for list: Window in open:
		list.hide()
	return true


## Where a tap at `at` goes: there, or on the nearest button or text field within a finger's width that
## nothing covers. On a button that cannot be pressed now it does nothing, as a click. The cells of a volume take
## the finger that is on them, whatever stands beside.
func _aimed(at: Vector2) -> Vector2:
	if _list_open():
		return at
	_point(at, false)
	if view.gui_get_hovered_control() is LevelBar:
		return at
	var near: Array[Control] = _tappable().filter(func(control: Control) -> bool: return _off(control, at) < TAP_REACH)
	near.sort_custom(func(a: Control, b: Control) -> bool: return _off(a, at) < _off(b, at))
	for control: Control in near:
		if _off(control, at) > 0.0 and not _takes_taps(control):
			continue
		var on: Vector2 = _inside(control, at)
		_point(on, false)
		if _under() == control:
			return on
	return at


static func _off(control: Control, at: Vector2) -> float:
	var rect: Rect2 = control.get_global_rect()
	return at.distance_to(at.clamp(rect.position, rect.end - Vector2.ONE))


static func _inside(control: Control, at: Vector2) -> Vector2:
	var rect: Rect2 = control.get_global_rect()
	return at if rect.has_point(at) else at.clamp(rect.position + Vector2.ONE, rect.end - Vector2(2.0, 2.0))


static func _takes_taps(control: Control) -> bool:
	return not (control as BaseButton).disabled if control is BaseButton else (control as LineEdit).editable


# The button or field that is on top where the pointer is, or null.
func _under() -> Control:
	var under: Node = view.gui_get_hovered_control()
	while under != null and under != view:
		if under is BaseButton or under is LineEdit:
			return under as Control
		under = under.get_parent()
	return null


# A list is dragged by its buttons too: what lands on one goes on to the box that scrolls. Godot lets go
# of the button once the finger has moved enough to scroll.
func _let_through(control: Control) -> void:
	if control == null:
		return
	var above: Node = control.get_parent()
	while above != null and above != view:
		if above is ScrollContainer:
			control.mouse_filter = Control.MOUSE_FILTER_PASS
			return
		above = above.get_parent()


# The buttons and the text fields on screen, also those that a window covers.
func _tappable() -> Array[Control]:
	var found: Array[Control] = []
	for node: Node in view.find_children("*", "Control", true, false):
		if (node is BaseButton or node is LineEdit) and (node as Control).is_visible_in_tree():
			found.append(node as Control)
	return found


# The pointer goes to `at`, which is not always where the `finger` is: a tap beside a button is on it.
func _point(at: Vector2, held: bool, finger: Vector2 = at) -> void:
	var event := InputEventMouseMotion.new()
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	# A list scrolls by how far the finger went.
	event.relative = (finger - _finger_at) * fit.scale if held else Vector2.ZERO
	event.screen_relative = event.relative
	_finger_at = finger
	_send_pointer(event, at)


func _click(at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.pressed = pressed
	_send_pointer(event, at)


# Through the window, as a mouse's events come: a view in a container learns only from there which control
# the pointer is over, and a button that was never under the pointer does not press.
func _send_pointer(event: InputEventMouse, at: Vector2) -> void:
	event.device = InputEvent.DEVICE_ID_EMULATION
	event.position = picture.position + at * fit.scale
	event.global_position = event.position
	get_window().push_input(event, true)
