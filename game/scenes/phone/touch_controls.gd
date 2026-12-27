class_name TouchControls
extends Control
## con-los-dedos: the stick and the buttons on a phone's glass. They are the gamepad's own inputs, sent as
## a gamepad would send them, so a run hears nothing new: the stick walks (pushed past its ring it runs),
## the hand is A, the bag is X and so on. What is on the glass follows what the player is doing
## (`Mode`): the whole set while walking, only up, down, choose and back in a window of the run, only
## back in a menu, where the finger presses the menu itself. PhoneFrame brings the fingers.
##
## Sizes are PhoneFit's units; the drawing is at the screen's own pixels.

enum Mode {
	## A menu, the pause or the end of a run: its own buttons take the finger.
	MENU,
	## Walking, swimming, at sea.
	PLAY,
	## A list or a talk is open over the run.
	WINDOW,
}

const ICON_PX: float = 16.0
## The stick: its ring, how far a finger may stray before it means a direction, and how far out it runs.
const STICK_RADIUS: float = 34.0
const STICK_DEAD: float = 7.0
const RUN_AT: float = 46.0
## el-dedo-apunta: how far out the thumb looks at the farthest spot a friend can be helped at.
const AIM_AT: float = 92.0
## And how much of the stick that is. el-amigo-camina: seven and a half of their nine tiles, since the host measures from
## where the friend has walked to by the time it hears the ask, and this phone draws them where they were.
const AIM_MOST: float = 0.87
## A thumb this near the glass's edge is as far as it goes.
const THUMB_EDGE: float = 6.0
const KNOB_RADIUS: float = 15.0
const BACK_RADIUS: float = 20.0
## The finger may start the stick anywhere this far into the picture and below this share of the height.
const STICK_REACH: float = 148.0
const STICK_TOP: float = 0.36
## A finger that lands this far off a button still means it.
const SLACK: float = 8.0
## la-jaba-en-la-mano: free between the bag's row and what stands at its ends.
const BAG_GAP: float = 4.0
## The buttons that a player on their feet never has on the glass.
const NOT_IN_PLAY: Array[StringName] = [&"back", &"up", &"down", &"left", &"right"]
## la-zurda: with no bars these stay at the right: on the other side they would stand on the player's numbers,
## and over there the stick begins under them (`_is_sticks`).
const NEVER_TURNED_ON_PICTURE: Array[StringName] = [&"menu", &"map", &"rest", &"chat"]
## How far a finger slides from the chat button to pick a phrase.
const WHEEL_REACH: float = 34.0
const DISC: Color = Color(HudStyle.OUTLINE, 0.55)
const DISC_DOWN: Color = Color(HudStyle.OUTLINE, 0.85)
const RIM: Color = Color(HudStyle.CREAM, 0.45)
const DIM: float = 0.45
const RIM_WIDTH: float = 1.5
## The game looks at its buttons once a frame: a tap shorter than this many frames still counts.
const MIN_FRAMES: int = 3
## a-su-paso: and it sees a button up only a whole frame after it came up, which on a slow phone is longer than
## a quick finger takes to press again: that press waits its turn.
const UP_FRAMES: int = 2

## con-el-telefono-callao: the room of the window of written sounds, the gap round it, and the row of the bag's
## weight, at its right end.
const WRITTEN_WIDE: float = 132.0
const WRITTEN_TALL: float = 40.0
const WRITTEN_GAP: float = 3.0
const WEIGHT_TALL: float = 16.0
const STICK_X: JoyAxis = JOY_AXIS_LEFT_X
const STICK_Y: JoyAxis = JOY_AXIS_LEFT_Y
const RUN_BUTTON: JoyButton = JOY_BUTTON_LEFT_SHOULDER

## The buttons' pictures side by side, in TouchNames.PICTURES' order.
@export var icons: Texture2D

## Set by PhoneFrame.
var fit: PhoneFit = PhoneFit.new(PhoneFit.BASE)
var shell: GameShell = null
## The bag on the glass, whose row a tap picks from before the stick has it; PhoneFrame sets it.
var bag: TouchBag = null
var mode: Mode = Mode.MENU
## la-zurda: the stick under the right thumb and the buttons under the left one.
var left_handed: bool = false
var buttons: Array[TouchButton] = []
## Every event sent, for whoever wants to hear them; PhoneFrame hands them to the engine.
var send: Callable = func(event: InputEvent) -> void: Input.parse_input_event(event)

var _by_id: Dictionary[StringName, TouchButton] = {}
var _stick_finger: int = -1
var _stick_at: Vector2 = Vector2.ZERO
# What the glass had on it when the written sounds were placed.
var _laid: Array = []
var _stick_to: Vector2 = Vector2.ZERO
var _running: bool = false
# The stick as last sent, so a still thumb sends nothing.
var _sent: Vector2 = Vector2.ZERO
# The finger holding the prompt itself, which is the hand's.
var _prompt_finger: int = -1
var _wheel_from: Vector2 = Vector2.ZERO
# The player is out of the run and watches a teammate.
var _watching: bool = false
# el-dedo-apunta: the stick looks for a spot by the friend who is watched, and walks nobody, not even a crab.
var _pointing: bool = false
# telefono-humilde: what is on the glass now, as it was drawn last.
var _drawn: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	for made: TouchButton in [
		TouchButton.of_button(&"hand", JOY_BUTTON_A),
		TouchButton.of_button(&"use", JOY_BUTTON_X),
		TouchButton.of_trigger(&"attack", JOY_AXIS_TRIGGER_RIGHT),
		TouchButton.of_trigger(&"crouch", JOY_AXIS_TRIGGER_LEFT),
		TouchButton.of_button(&"give", JOY_BUTTON_Y),
		TouchButton.of_button(&"map", JOY_BUTTON_BACK),
		TouchButton.of_button(&"rest", JOY_BUTTON_RIGHT_STICK),
		TouchButton.of_button(&"card", JOY_BUTTON_LEFT_STICK),
		TouchButton.of_button(&"chat", JOY_BUTTON_RIGHT_SHOULDER),
		TouchButton.of_button(&"menu", JOY_BUTTON_START),
		TouchButton.of_button(&"back", JOY_BUTTON_B),
		TouchButton.of_button(&"up", JOY_BUTTON_DPAD_UP),
		TouchButton.of_button(&"down", JOY_BUTTON_DPAD_DOWN),
		TouchButton.of_button(&"left", JOY_BUTTON_DPAD_LEFT),
		TouchButton.of_button(&"right", JOY_BUTTON_DPAD_RIGHT),
	]:
		buttons.append(made)
		_by_id[made.id] = made
	lay_out(fit)


func button(id: StringName) -> TouchButton:
	return _by_id.get(id, null)


## Puts everything in its place for the screen `to` measures.
func lay_out(to: PhoneFit) -> void:
	fit = to
	if _by_id.is_empty():
		return
	var r: float = fit.right()
	var l: float = fit.left()
	var b: float = fit.bottom()
	_put(&"hand", Vector2(r - 27.0, b - 34.0), 27.0)
	_put(&"attack", Vector2(r - 22.0, b - 88.0), 22.0)
	_put(&"give", Vector2(r - 18.0, b - 134.0), 17.0)
	_put(&"card", Vector2(r - 18.0, b - 174.0), 17.0)
	_put_back()
	if fit.has_bars():
		_put(&"use", Vector2(r - 78.0, b - 24.0), 20.0)
		_put(&"crouch", Vector2(r - 68.0, b - 74.0), 19.0)
		_put(&"up", Vector2(l + 30.0, b - 92.0), 22.0)
		_put(&"down", Vector2(l + 30.0, b - 34.0), 22.0)
		_put(&"menu", Vector2(l + 17.0, 26.0), 17.0)
		_put(&"map", Vector2(l + 17.0, 66.0), 17.0)
		_put(&"rest", Vector2(l + 17.0, 106.0), 17.0)
		_put(&"chat", Vector2(r - 18.0, 26.0), 17.0)
	else:
		# With no bars they stand over the picture: clear of the bag's row at its foot, of a window's rows at
		# its left, and along the right edge, under the windows of the top band and three friends' in large
		# letters (que-se-vea-de-lejos).
		var top: float = fit.over_picture()
		_put(&"use", Vector2(r - 70.0, b - 57.0), 20.0)
		_put(&"crouch", Vector2(r - 66.0, b - 100.0), 19.0)
		_put(&"up", Vector2(r - 20.0, b - 130.0), 20.0)
		_put(&"down", Vector2(r - 20.0, b - 86.0), 20.0)
		_put(&"menu", Vector2(r - 16.0, top + 115.0), 16.0)
		_put(&"map", Vector2(r - 16.0, top + 147.0), 16.0)
		_put(&"rest", Vector2(r - 54.0, top + 115.0), 16.0)
		_put(&"chat", Vector2(r - 54.0, top + 147.0), 16.0)
	_put_sideways()
	queue_redraw()


## la-zurda: whether `id` is on the other side of the glass now. With no bars a window's rows are at the left
## of the picture, so its buttons stay at the right.
func is_turned(id: StringName) -> bool:
	return left_handed and (fit.has_bars() or (mode != Mode.WINDOW and id not in NEVER_TURNED_ON_PICTURE))


# Every place is written as the right hand has it.
func _put(id: StringName, at: Vector2, radius: float) -> void:
	_by_id[id].center = Vector2(_across(at.x), at.y) if is_turned(id) else at
	_by_id[id].radius = radius


# The same place seen from the other side of what the camera hole leaves.
func _across(x: float) -> float:
	return fit.left() + fit.right() - x


# Turned with the rest, left would be at the right of right.
func _put_pair(left: float, right: float, y: float, radius: float) -> void:
	var turned: bool = is_turned(&"left")
	_put(&"left", Vector2(right if turned else left, y), radius)
	_put(&"right", Vector2(left if turned else right, y), radius)


# Back is beside the hand while a window is open, and in the bar, off the picture, in a menu: smaller where
# the camera hole leaves little of the bar.
func _put_back() -> void:
	if not fit.has_bars():
		_put(&"back", _back_on_picture(), BACK_RADIUS)
		return
	if mode != Mode.MENU:
		_put(&"back", Vector2(fit.right() - 78.0, fit.bottom() - 24.0), 20.0)
		return
	var free: float = fit.bar() - fit.left() if left_handed else fit.right() - fit.bar() - PhoneFit.BASE.x
	var radius: float = minf(20.0, free / 2.0)
	_put(&"back", Vector2(fit.right() - clampf(free - radius, radius, 27.0), fit.bottom() - 24.0), radius)


# Where back goes with no bars.
func _back_on_picture() -> Vector2:
	return Vector2(fit.right() - 70.0, fit.bottom() - 57.0)


# How far to the right a recipe's note may go: up to back, where it stands over the picture as high as the note.
func _note_end() -> float:
	var farthest: float = RecipeNote.VIEW_WIDTH_PX - RecipeNote.EDGE_PX
	var top_left: Vector2 = fit.to_picture((_back_on_picture() - Vector2(BACK_RADIUS, BACK_RADIUS)) * fit.scale)
	if fit.has_bars() or top_left.y >= CraftList.window().end.y:
		return farthest
	return minf(farthest, floorf(top_left.x - WRITTEN_GAP))


# Left and right: beside up and down for the night sky, and either side of the name while watching a teammate.
func _put_sideways() -> void:
	var b: float = fit.bottom()
	if _watching:
		_put_pair(fit.bar() + 176.0, fit.bar() + 464.0, b - 22.0, 20.0)
	elif fit.has_bars():
		_put_pair(fit.left() + 80.0, fit.left() + 130.0, b - 34.0, 22.0)
	else:
		_put_pair(fit.left() + 18.0, fit.left() + 56.0, b - 34.0, 18.0)


## la-jaba-en-la-mano: from where to where, in the picture, the bag's row has the glass to itself: between
## the stick at rest and the first button of the right thumb that reaches down to it.
func bag_room(row_top: float) -> Vector2:
	var free: Rect2 = _free_of(Rect2(0.0, row_top, PhoneFit.BASE.x, PhoneFit.BASE.y - row_top), BAG_GAP)
	return Vector2(free.position.x, free.end.x)


## Where the arrows at the picture's edge go (SiteArrow.frame), so that none is under a button or a thumb.
func arrow_frame() -> Rect2:
	return _free_of(SiteArrow.FRAME, 0.0)


# `band` of the picture without its ends that the stick at rest and the buttons of play cover, `gap` clear of
# them. Whatever is in the picture's right half is at its right end.
func _free_of(band: Rect2, gap: float) -> Rect2:
	var from: float = band.position.x
	var to: float = band.end.x
	for disc: Rect2 in _discs_of_play():
		var at := Rect2(fit.to_picture(disc.position * fit.scale), disc.size)
		if at.end.y <= band.position.y or at.position.y >= band.end.y:
			continue
		if at.get_center().x < PhoneFit.BASE.x / 2.0:
			from = maxf(from, ceilf(at.end.x + gap))
		else:
			to = minf(to, floorf(at.position.x - gap))
	return Rect2(from, band.position.y, to - from, band.size.y)


# The stick at rest and the buttons of play, as they are in play though a window has them aside now.
func _discs_of_play() -> Array[Rect2]:
	var discs: Array[Rect2] = [Rect2(stick_rest(), Vector2.ZERO).grow(STICK_RADIUS)]
	var aside: bool = left_handed and not fit.has_bars() and mode == Mode.WINDOW
	for made: TouchButton in buttons:
		if made.id not in NOT_IN_PLAY:
			var back: bool = aside and made.id not in NEVER_TURNED_ON_PICTURE
			discs.append(Rect2(Vector2(_across(made.center.x), made.center.y) if back else made.center, Vector2.ZERO).grow(made.radius))
	return discs


## Where the stick rests while no thumb is on it.
func stick_rest() -> Vector2:
	var at := Vector2(fit.left() + STICK_RADIUS + 4.0, fit.bottom() - STICK_RADIUS - 14.0)
	return Vector2(_across(at.x), at.y) if left_handed else at


## con-el-telefono-callao: what is heard is written at the edge of the picture on the stick's side, over the bag's
## row and over whatever of the glass stands there; under a window of the run while one is open. `there` is false
## with a gamepad in hand.
func place_written(there: bool) -> void:
	var under: bool = there and mode == Mode.WINDOW
	WrittenSounds.at_right = there and left_handed and not under
	WrittenSounds.corner = WrittenSounds.CORNER
	WrittenSounds.room_px = WrittenSounds.ROOM_PX
	RecipeNote.right_px = _note_end() if there else RecipeNote.VIEW_WIDTH_PX - RecipeNote.EDGE_PX
	if under:
		_write_under_windows()
	if not there or under:
		return
	var edge: float = PhoneFit.BASE.x - WrittenSounds.CORNER.x if left_handed else WrittenSounds.CORNER.x
	var column := Rect2(minf(edge, PhoneFit.BASE.x - WRITTEN_WIDE), 0.0, WRITTEN_WIDE, 0.0)
	var foot: float = TouchBag.TOP_PX - WRITTEN_GAP - (WEIGHT_TALL if left_handed else 0.0)
	var discs: Array[Rect2] = _discs_of_play()
	for made: TouchButton in buttons:
		if made.shown and made.id in NOT_IN_PLAY:
			discs.append(Rect2(made.center, Vector2.ZERO).grow(made.radius))
	discs.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.end.y > b.end.y)
	for disc: Rect2 in discs:
		var at := Rect2(fit.to_picture(disc.position * fit.scale), disc.size).grow(WRITTEN_GAP)
		if at.intersects(Rect2(column.position.x, foot - WRITTEN_TALL, column.size.x, WRITTEN_TALL)):
			foot = at.position.y
	WrittenSounds.corner = Vector2(edge, floorf(foot))


# The run's windows are at the left of the picture for both hands, and drawn over the words: these go between the
# window and the bag, with the rows that fit there, beside whatever button reaches into it.
func _write_under_windows() -> void:
	var from: float = maxf(HudHoldPanel.tallest().end.y, CraftList.window().end.y)
	var strip := Rect2(WrittenSounds.CORNER.x, from, WRITTEN_WIDE, TouchBag.TOP_PX - from)
	for made: TouchButton in buttons:
		var disc: Rect2 = Rect2(made.center, Vector2.ZERO).grow(made.radius)
		var at := Rect2(fit.to_picture(disc.position * fit.scale), disc.size).grow(WRITTEN_GAP)
		if made.shown and at.get_center().x < PhoneFit.BASE.x / 2.0 and at.end.y > strip.position.y:
			strip.position.x = maxf(strip.position.x, ceilf(at.end.x))
	WrittenSounds.corner = Vector2(strip.position.x, TouchBag.TOP_PX)
	WrittenSounds.room_px = strip.size.y - WrittenSounds.EDGES_PX


func _process(_delta: float) -> void:
	_be_seen()
	set_mode(_mode_now())
	_read_use()
	self_modulate.a = _seen()
	var now: Array = _to_draw()
	if now != _drawn:
		_drawn = now
		queue_redraw()


# What a finger was too quick for goes out once the game has had the frames to see what came before.
func _be_seen() -> void:
	for made: TouchButton in buttons:
		if made.waiting and Engine.get_process_frames() - made.up_since >= UP_FRAMES:
			_push(made)
		if made.leaving and not made.waiting and Engine.get_process_frames() - made.since >= MIN_FRAMES:
			_let_go(made)


# de-una-pantalla-a-otra: the buttons come up with the run's first picture, not over the dark before it. They take
# fingers all the while.
func _seen() -> float:
	if not is_instance_valid(shell) or shell.fade == null or not shell.fade.opening:
		return 1.0
	return 0.0 if shell.fade.is_dark() else 1.0 - roundf(shell.fade.alpha * ScreenFade.SHADE_STEPS) / ScreenFade.SHADE_STEPS


# What the player is doing, read from the shell and its HUD.
func _mode_now() -> Mode:
	if not is_instance_valid(shell) or shell.flow != GameShell.Flow.RUN or not is_instance_valid(shell.hud):
		return Mode.MENU
	if not shell.hud.input_open():
		return Mode.MENU
	var player := body()
	# At rock, paper, scissors the hand is held too, and no window is open: its three keys are these buttons.
	var held: bool = player != null and player.hud_holds_interact and not shell.hud.strip.hands_taken
	return Mode.WINDOW if shell.hud.list_open or held else Mode.PLAY


## This phone's own player, or null outside a run.
func body() -> PlayerBody:
	return shell.hud.strip.body if is_instance_valid(shell) and is_instance_valid(shell.hud) and is_instance_valid(shell.hud.strip.body) else null


## Shows what `to` needs and lets go of what is no longer on the glass.
func set_mode(to: Mode) -> void:
	if mode != to:
		mode = to
		if left_handed and not fit.has_bars():
			lay_out(fit)
		_put_back()
	var party: bool = is_instance_valid(shell) and is_instance_valid(shell.hud) and shell.hud.wheel != null
	# la-otra-mitad: a window over the title is a way in, and has the title to go back to.
	var over_the_title: bool = is_instance_valid(shell) and shell.screen is TitleScreen and (shell.screen as TitleScreen).is_covered()
	var away: bool = is_instance_valid(shell) and (shell.flow != GameShell.Flow.TITLE or over_the_title) and not _ending_shown()
	var watching: bool = mode == Mode.PLAY and is_instance_valid(shell) and is_instance_valid(shell.hud) and shell.hud.spectate.active()
	if watching != _watching:
		_watching = watching
		_put_sideways()
	_pointing = watching and not is_instance_valid(shell.hud.spectate.crab)
	var sky: bool = mode == Mode.WINDOW and _open_list() is SkyPanel
	var rows: bool = mode == Mode.WINDOW and (not is_instance_valid(shell) or _open_list() != null)
	for made: TouchButton in buttons:
		match made.id:
			&"back":
				# Every menu has its own way out; with no bars this one would stand on it.
				made.shown = mode == Mode.WINDOW or (mode == Mode.MENU and away and fit.has_bars())
			&"up", &"down":
				# A paper and a talk have no rows to go along.
				made.shown = rows
			&"left", &"right":
				made.shown = sky or (watching and _somebody_else())
			&"hand":
				made.shown = mode != Mode.MENU
			&"attack":
				made.shown = mode == Mode.PLAY and (not watching or _makes_a_crab())
			&"rest":
				made.shown = mode == Mode.PLAY and (not watching or _goes_on())
			&"crouch", &"card":
				made.shown = mode == Mode.PLAY and not watching
			&"chat":
				made.shown = mode == Mode.PLAY and party
			_:
				made.shown = mode == Mode.PLAY
		if not made.shown and made.down and not made.leaving:
			_let_go(made)
	var laid: Array = [mode, watching, sky, rows]
	if laid != _laid:
		_laid = laid
		place_written(not TouchNames.away)
	_steer()


# Whether the arrows either side of the watched friend's name have anybody to go to (de-a-dos).
func _somebody_else() -> bool:
	return shell.hud.spectate.has_choice() and not is_instance_valid(shell.hud.spectate.crab)


# de-cangrejo: whoever watches as an ánima turns into a crab with the attack button, and back with it.
func _makes_a_crab() -> bool:
	var anima: AnimaControl = _anima()
	return anima != null and anima.offers_crab()


# seguir-sin: whoever waits on the next shore for a friend who is away asks to go on with the button for resting.
func _goes_on() -> bool:
	var anima: AnimaControl = _anima()
	return anima != null and anima.offers_go_on()


# The hands of a dead player in a party, or null alone.
func _anima() -> AnimaControl:
	return shell.hud.get_node_or_null(NodePath(AnimaControl.NODE_NAME)) as AnimaControl


# The pages of an ending turn with a tap, and one read before is left with the phone's own back.
func _ending_shown() -> bool:
	var summary := shell.screen as SummaryScreen
	return summary != null and summary.ending != null


# The window with rows that is open, or null: up and down go along them, and in a sky (SkyPanel) left and right too.
func _open_list() -> Control:
	for child: Node in shell.hud.get_children() if is_instance_valid(shell) and is_instance_valid(shell.hud) else []:
		if (child is HudHoldPanel and (child as HudHoldPanel).is_open()) or (child is CraftList and (child as CraftList).is_open()):
			return child as Control
	return null


# The hand and the bag are bright when they would do something; a dead player's three hands always, since only the
# host knows whether there is anything to warn of or to nudge.
func _read_use() -> void:
	var player := body()
	_by_id[&"crouch"].lit = player != null and player.player_input.keeps_crouch()
	# a-quien-le-toca: at rock, paper, scissors these three are the hands.
	var hands: bool = mode == Mode.PLAY and shell.hud.strip.hands_taken
	for id: StringName in [&"hand", &"use", &"give"]:
		_by_id[id].lit = hands
	if mode != Mode.PLAY:
		_by_id[&"hand"].useful = true
		return
	var anima: AnimaControl = _anima()
	if anima != null and anima.active():
		for id: StringName in [&"hand", &"use", &"give"]:
			_by_id[id].useful = true
		return
	var hud: RunHud = shell.hud
	_by_id[&"hand"].useful = is_instance_valid(hud.prompt.target) or (hud.scene_panel != null and hud.scene_panel.visible) or UsePlan.may_let_go(player, hud.session)
	var carries: bool = false
	if player != null and hud.strip.selected < player.inventory.slots.size():
		carries = not player.inventory.slots[hud.strip.selected].is_empty()
	for id: StringName in [&"use", &"give", &"card"]:
		_by_id[id].useful = carries
	# With an empty hand it dares whoever stands beside the player, or takes their dare.
	_by_id[&"give"].useful = carries or (hud.strip.give_receiver() != null and not hud.strip.at_sea())


# --- fingers ----------------------------------------------------------------------------------------

## A finger lands at `at` (units). False when nothing here takes it: it is the picture's.
func press(finger: int, at: Vector2) -> bool:
	var hit := _under(at)
	if hit != null:
		if hit.leaving:
			_let_go(hit)
		hit.finger = finger
		_push(hit)
		if hit.id == &"chat":
			_wheel_from = at
		return true
	if mode == Mode.PLAY and _on_prompt(at):
		_prompt_finger = finger
		if _by_id[&"hand"].leaving:
			_let_go(_by_id[&"hand"])
		_push(_by_id[&"hand"])
		return true
	if mode == Mode.PLAY and _stick_finger < 0 and _is_sticks(at):
		_stick_finger = finger
		_stick_at = Vector2(clampf(at.x, fit.left() + STICK_RADIUS, fit.right() - STICK_RADIUS), minf(at.y, fit.bottom() - STICK_RADIUS))
		_stick_to = at
		_steer()
		return true
	return false


## en-la-mano: a finger lands while the player sleeps. True when it opens the menu or the map, which are read lying
## down too. Any other is "get up" and presses nothing, but a thumb that landed on the stick is on it, and walks as
## soon as it pushes.
func press_asleep(finger: int, at: Vector2) -> bool:
	var under := _under(at)
	var opens: bool = under != null and under.id in [&"menu", &"map"]
	if opens or (under == null and _is_sticks(at)):
		press(finger, at)
	return opens


## The finger moved. True while it is one of these controls'.
func drag(finger: int, at: Vector2) -> bool:
	if finger == _stick_finger:
		_stick_to = at
		_steer()
		return true
	if finger == _prompt_finger:
		return true
	for made: TouchButton in buttons:
		if made.finger == finger:
			if made.id == &"chat":
				_aim_wheel((at - _wheel_from) / WHEEL_REACH)
			return true
	return false


func release(finger: int) -> bool:
	if finger == _stick_finger:
		_drop_stick()
		return true
	if finger == _prompt_finger:
		_prompt_finger = -1
		_let_go_soon(_by_id[&"hand"])
		return true
	for made: TouchButton in buttons:
		if made.finger == finger:
			made.finger = -1
			_let_go_soon(made)
			return true
	return false


## The app is being left, or the glass is gone: nothing stays pressed.
func let_all_go() -> void:
	_prompt_finger = -1
	_drop_stick()
	for made: TouchButton in buttons:
		if made.down:
			_let_go(made)


## One whole press of `id`, for the phone's own back gesture.
func tap(id: StringName) -> void:
	if not _by_id[id].down:
		_push(_by_id[id])
	_let_go_soon(_by_id[id])


func _under(at: Vector2) -> TouchButton:
	var nearest: TouchButton = null
	var least: float = SLACK
	for made: TouchButton in buttons:
		if made.shown and made.finger < 0 and made.distance(at) <= least:
			nearest = made
			least = made.distance(at)
	# Beside a button and on a slot, the slot has it.
	return null if least > 0.0 and _on_bag(at) else nearest


func _on_bag(at: Vector2) -> bool:
	return bag != null and bag.takes(fit.to_picture(at * fit.scale))


func _is_sticks(at: Vector2) -> bool:
	# The first slots may be within its reach, and a tap there picks one; and the capture's card, which a tap turns.
	if _on_bag(at) or _on_scene_card(at):
		return false
	var in_picture: float = at.x - fit.bar()
	var top: float = fit.size().y * STICK_TOP
	if left_handed:
		in_picture = PhoneFit.BASE.x - in_picture
		if not fit.has_bars():
			# que-se-vea-de-lejos: under the map's button and the chat's, which stand at that side.
			top = maxf(top, _by_id[&"map"].center.y + _by_id[&"map"].radius + SLACK)
	return in_picture <= STICK_REACH and at.y >= top


func _on_scene_card(at: Vector2) -> bool:
	var card: ScenePanel = shell.hud.scene_panel if is_instance_valid(shell) and is_instance_valid(shell.hud) else null
	return card != null and card.is_visible_in_tree() and card.card_rect().has_point(fit.to_picture(at * fit.scale))


# The prompt over a thing is a button too: the finger on it does what it says.
func _on_prompt(at: Vector2) -> bool:
	var panel: PanelContainer = shell.hud.prompt.panel if is_instance_valid(shell) and is_instance_valid(shell.hud) else null
	if panel == null or not panel.is_visible_in_tree() or (_by_id[&"hand"].down and not _by_id[&"hand"].leaving):
		return false
	return panel.get_global_rect().grow(SLACK).has_point(fit.to_picture(at * fit.scale))


func _push(made: TouchButton) -> void:
	made.down = true
	made.since = Engine.get_process_frames()
	made.waiting = made.since - made.up_since < UP_FRAMES
	if made.waiting:
		return
	if made.id == &"back":
		# A gamepad's B is also its crouch: here it only ever closes, the map and the libreta too.
		PlayerInput.take(made.event(true))
	send.call(made.event(true))


# The finger is off it: it goes up now, or once the game has had the frames to see it down.
func _let_go_soon(made: TouchButton) -> void:
	if not made.waiting and Engine.get_process_frames() - made.since >= MIN_FRAMES:
		_let_go(made)
	else:
		made.leaving = true


func _let_go(made: TouchButton) -> void:
	made.down = false
	made.leaving = false
	made.finger = -1
	if made.waiting:
		# The game never saw it down.
		made.waiting = false
		return
	made.up_since = Engine.get_process_frames()
	send.call(made.event(false))
	# After the wheel saw where the finger left it.
	if made.id == &"chat":
		_aim_wheel.call_deferred(Vector2.ZERO)


# The stick as the thumb has it now. Under a window or a menu it moves nobody, and a thumb still on it when
# that closes walks on.
func _steer() -> void:
	var pull: Vector2 = _stick_to - _stick_at if _stick_finger >= 0 and mode == Mode.PLAY else Vector2.ZERO
	var far: float = pull.length()
	var way: Vector2 = pull / far if far >= STICK_DEAD else Vector2.ZERO
	if _pointing:
		_set_stick(way * _lean(far, way))
		_set_running(false)
		return
	_set_stick(way)
	_set_running(far >= STICK_DEAD and far >= run_at(way))


# How far a thumb `far` from the middle, going `way`, leans the stick: from the friend's own feet, where the game
# begins to read a stick, to nearly all of it.
func _lean(far: float, way: Vector2) -> float:
	if way == Vector2.ZERO:
		return 0.0
	return clampf(remap(far, STICK_DEAD, reach_of(way, AIM_AT), InputMap.action_get_deadzone(&"move_left"), AIM_MOST), 0.0, AIM_MOST)


## How far from the stick's middle the thumb runs, going `way`: past the ring, or nearer where the glass
## ends before that.
func run_at(way: Vector2) -> float:
	return reach_of(way, RUN_AT)


## `wanted` from the stick's middle, going `way`, or as far as the glass lets a thumb go.
func reach_of(way: Vector2, wanted: float) -> float:
	var room: float = INF
	if way.x < 0.0:
		room = _stick_at.x / -way.x
	elif way.x > 0.0:
		room = (fit.size().x - _stick_at.x) / way.x
	if way.y > 0.0:
		room = minf(room, (fit.size().y - _stick_at.y) / way.y)
	return minf(wanted, room - THUMB_EDGE)


func _drop_stick() -> void:
	_stick_finger = -1
	_steer()


func _set_stick(to: Vector2) -> void:
	if to.is_equal_approx(_sent):
		return
	_sent = to
	for part: Array in [[STICK_X, to.x], [STICK_Y, to.y]]:
		send.call(_axis(part[0], part[1]))


func _set_running(on: bool) -> void:
	if on == _running:
		return
	_running = on
	var press_run := InputEventJoypadButton.new()
	press_run.device = TouchNames.DEVICE
	press_run.button_index = RUN_BUTTON
	press_run.pressed = on
	send.call(press_run)


func _aim_wheel(way: Vector2) -> void:
	var to: Vector2 = way.limit_length(1.0)
	send.call(_axis(JOY_AXIS_RIGHT_X, to.x))
	send.call(_axis(JOY_AXIS_RIGHT_Y, to.y))


static func _axis(which: JoyAxis, value: float) -> InputEventJoypadMotion:
	var moved := InputEventJoypadMotion.new()
	moved.device = TouchNames.DEVICE
	moved.axis = which
	moved.axis_value = value
	return moved


# --- drawing ----------------------------------------------------------------------------------------

# telefono-humilde: all that _draw reads and that changes with no `lay_out`. The rings are smooth, which makes them
# the dearest thing of a picture to draw again.
func _to_draw() -> Array:
	var now: Array = [mode, _stick_finger >= 0, _stick_at, _stick_to, _running, left_handed]
	for made: TouchButton in buttons:
		now.append(made.center if made.shown else Vector2.INF)
		now.append(made.down or made.lit)
		now.append(made.useful)
	return now


func _draw() -> void:
	if icons == null:
		return
	var px: float = fit.scale
	if mode == Mode.PLAY:
		_draw_stick(px)
	for index: int in buttons.size():
		var made: TouchButton = buttons[index]
		if made.shown:
			_draw_button(made, px)


func _draw_stick(px: float) -> void:
	var held: bool = _stick_finger >= 0
	var at: Vector2 = _stick_at if held else stick_rest()
	var fade: float = 1.0 if held else DIM
	draw_circle(at * px, STICK_RADIUS * px, Color(DISC, DISC.a * fade), true, -1.0, true)
	draw_circle(at * px, STICK_RADIUS * px, Color(HudStyle.SUN, 0.9) if _running else Color(RIM, RIM.a * fade), false, RIM_WIDTH * px, true)
	var knob: Vector2 = at + ((_stick_to - _stick_at).limit_length(STICK_RADIUS) if held else Vector2.ZERO)
	draw_circle(knob * px, KNOB_RADIUS * px, Color(HudStyle.CREAM, 0.75 * fade), true, -1.0, true)


func _draw_button(made: TouchButton, px: float) -> void:
	var bright: bool = made.down or made.lit
	paint(self, icons, made.id, made.center * px, made.radius * px, RIM_WIDTH * px, bright, 1.0 if made.useful or bright else DIM)


## The button `id` on `canvas`, in its own pixels: `bright` as under a finger, dim as `fade` says.
static func paint(canvas: CanvasItem, pictures: Texture2D, id: StringName, center: Vector2, radius: float, rim: float, bright: bool, fade: float) -> void:
	canvas.draw_circle(center, radius, DISC_DOWN if bright else Color(DISC, DISC.a * fade), true, -1.0, true)
	canvas.draw_circle(center, radius, HudStyle.SUN if bright else Color(RIM, RIM.a * fade), false, rim, true)
	# Whole pixels for each of the picture's, so it stays sharp at any size of button.
	var dot: float = maxf(1.0, roundf(radius / 13.0))
	var side: float = dot * ICON_PX
	var from: Vector2 = (center - Vector2(side, side) / 2.0).round()
	var cell := Rect2(TouchNames.PICTURES.find(id) * ICON_PX, 0.0, ICON_PX, ICON_PX)
	canvas.draw_texture_rect_region(pictures, Rect2(from, Vector2(side, side)), cell, HudStyle.SUN if bright else Color(1.0, 1.0, 1.0, fade))
