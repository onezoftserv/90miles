class_name PlayerInput
extends Node
## Turns the named input actions into a MoveIntent for the local player and hands it to the
## parent PlayerBody. The body itself never reads Input (player-movement spec, intents).

## Off for remote players: their intents arrive from the network instead.
var enabled: bool = true
## la-pelea: the attack button's press is a request to the host, not part of the intent.
const ATTACK_ACTION: StringName = &"attack"
## comodidad "Zafarse manteniendo": while something holds this player, a held interact is sent as a
## steady tapping, HOLD_TAP_TICKS down and as many up, so the host rolls the same escape as for a player
## who taps. The shell writes it from the settings; it only shapes this peer's own intents.
static var hold_to_break_free: bool = false
const HOLD_TAP_TICKS: int = 8
## sin-apretar, both written by the shell from the settings like the one above, and shaping only this
## peer's own intents. "Un toque en vez de mantener": a press of interact stays down for as long as the
## work it began goes on (PlayerBody.hud_keeps_press), and gets loose of a grip by itself.
static var one_press: bool = false
## suelta-al-caer: how long after the work one press was holding ended by itself (the fish is in, the
## teammate is up) the next press begins nothing: a hand on its way to let go is that late.
const END_REST_TICKS: int = 18
## "Agacharse y correr con un toque": a press ducks or runs until the next one.
static var toggles_pace: bool = false
## A run by one press outlasts a stop this short: changing direction is no stop.
const RUN_REST_S: float = 0.5
## The buttons of the intent, which a window may take a press of.
const INTENT_ACTIONS: Array[StringName] = [&"run", &"crouch", &"interact"]
## primero-lo-que-pasa: these and the rest of what one press begins with the hands or the voice, which the press that
## gets a sleeper up takes with it.
const WAKING_ACTIONS: Array[StringName] = [&"run", &"crouch", &"interact", &"attack", &"use_item", &"give_item", &"item_card", &"quick_chat"]
# el-mando-a-la-mano: the buttons whose press a window took: they do nothing until let go.
static var _taken: Array[StringName] = []
# primero-lo-que-pasa: the last event that got this peer's player up, by its instance id.
static var _woke: int = 0
var _interact: PressLatch = PressLatch.new()
var _crouch: PressLatch = PressLatch.new()
var _run: PressLatch = PressLatch.new()
var _stood_s: float = 0.0
var _was_gripped: bool = false
# What the press was on, as the HUD last said: work that lasts, not a hold that fills.
var _lasted: bool = false
# hasta-aqui: how long interact has been held on the ground to end the wait; -1 until it comes up.
var _let_go_s: float = -1.0


## telefono-humilde: these counts are of a world that steps 60 times a second; a phone's may step 30, and what
## lasts so many steps there lasts half as many here.
static func steps_of(count: int) -> int:
	return maxi(roundi(count * Engine.physics_ticks_per_second / 60.0), 1)


func _init() -> void:
	# Run before the body so its intent is current in the same physics frame.
	process_physics_priority = -10


## A window used `event` (a gamepad's B closed it, and B is also crouch): the actions it pressed do
## nothing in the player's intent until they are let go.
static func take(event: InputEvent) -> void:
	for action: StringName in INTENT_ACTIONS:
		if event.is_action_pressed(action) and not _taken.has(action):
			_taken.append(action)


## primero-lo-que-pasa: `event` gets this peer's player up, and that is all it does: what its button would begin waits
## until it is let go and pressed again, in the intent (so a guest's host never hears of it) and in the HUD.
static func take_waking(event: InputEvent) -> void:
	_woke = event.get_instance_id()
	for action: StringName in WAKING_ACTIONS:
		if InputMap.has_action(action) and event.is_action_pressed(action) and not _taken.has(action):
			_taken.append(action)


## primero-lo-que-pasa: whether `event` presses one of WAKING_ACTIONS.
static func is_for_the_hands(event: InputEvent) -> bool:
	return WAKING_ACTIONS.any(func(action: StringName) -> bool: return InputMap.has_action(action) and event.is_action_pressed(action))


## primero-lo-que-pasa: whether `event` is the press that got this peer's player up, for what a key does at once.
static func woke_by(event: InputEvent) -> bool:
	return event.get_instance_id() == _woke


## primero-lo-que-pasa: whether `event` comes to get `body`, this peer's player, up: they still rest, or it has just done
## it (the island may hear it before or after the window that asks). A window that is open takes no such press.
static func is_to_get_up(event: InputEvent, body: PlayerBody) -> bool:
	return woke_by(event) or (is_instance_valid(body) and body.rest_state != 0)


## la-b-no-agacha: the same for whatever was pressed this very frame, for a window that closes without the
## press in its hands (a page of the menu says "back", not which button said it). What was already down
## stays the player's: a crouch held since before the menu goes on after it.
static func take_new() -> void:
	for action: StringName in INTENT_ACTIONS:
		if Input.is_action_just_pressed(action) and not _taken.has(action):
			_taken.append(action)


## Whether `action` is held for the player: down, and not a press that some window or a waking took.
static func held(action: StringName) -> bool:
	var down: bool = Input.is_action_pressed(action)
	if not _taken.has(action):
		return down
	if not down:
		_taken.erase(action)
	return false


func build_intent() -> MoveIntent:
	var intent := MoveIntent.new()
	var holder := get_parent() as PlayerBody
	if holder != null and holder.menu_holds_input:
		# Standing still with the menu open; still sent, so the host sees a player, not a stall.
		intent.crouch = holder.intent.crouch
		return intent
	intent.direction = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	intent.run = _run_wanted(intent.direction)
	intent.crouch = _crouch_wanted(holder)
	intent.interact_held = _interact_wanted(holder)
	if (hold_to_break_free or one_press) and intent.interact_held and holder != null and holder.gripped:
		intent.interact_held = (Engine.get_physics_frames() / steps_of(HOLD_TAP_TICKS)) % 2 == 0
	return intent


## sin-apretar: the interact button is up and one press of it still holds.
func keeps_press() -> bool:
	return _interact.holds()


## con-los-dedos: the crouch goes on with its button up.
func keeps_crouch() -> bool:
	return _crouch.holds()


func _interact_wanted(body: PlayerBody) -> bool:
	var down: bool = held(&"interact")
	var held_by_hud: bool = body != null and body.hud_holds_interact
	var gripped: bool = body != null and body.gripped
	if held_by_hud or (_was_gripped and not gripped):
		# The press went to a window, or got the player loose: it holds nothing after that.
		_interact.let_go()
	_was_gripped = gripped
	var was_holding: bool = _interact.holds() and _lasted
	var wanted: bool = _interact.read(one_press, down, gripped or (body != null and body.hud_keeps_press))
	_lasted = body != null and body.hud_press_lasts
	if was_holding and not down and not _interact.on and body.intent.direction == Vector2.ZERO:
		_interact.rest(steps_of(END_REST_TICKS))
	return wanted and not held_by_hud


func _crouch_wanted(body: PlayerBody) -> bool:
	var down: bool = held(&"crouch")
	# con-los-dedos: on a phone a tap crouches whatever is chosen, and it is the stick that says run.
	return _crouch.read(toggles_pace or TouchNames.glass(), down, _stays_low(body))


# Whether one press of crouch still holds: on land until the water, in the water for as long as the dive
# lasts (the next dive takes a press of its own), and never for a player who is down or taken.
static func _stays_low(body: PlayerBody) -> bool:
	if body == null:
		return true
	if body.downed or body.captive:
		return false
	match body.movement_state:
		MovementStep.Move.DIVE:
			return true
		MovementStep.Move.SWIM, MovementStep.Move.FLOAT:
			return false
	return body.terrain == null or not TerrainQuery.is_water(body.terrain.terrain_at(body.cell()))


func _run_wanted(direction: Vector2) -> bool:
	var down: bool = held(&"run")
	_stood_s = 0.0 if down or direction != Vector2.ZERO else _stood_s + get_physics_process_delta_time()
	return _run.read(toggles_pace and not TouchNames.glass(), down, _stood_s < RUN_REST_S)


## hasta-aqui: a player on the ground whom nobody can help, with nothing to drink, ends the wait by holding interact
## (UsePlan.may_let_go); the host is asked, for a player who is down sends no intents. The button must come up
## first, so a press from before the fall ends nothing.
func count_let_go(body: PlayerBody, delta: float) -> void:
	if not body.intent.interact_held:
		_let_go_s = 0.0
		return
	if _let_go_s < 0.0 or not body.downed:
		_let_go_s = -1.0
		return
	var session := CoopSession.of(body)
	if not UsePlan.may_let_go(body, session):
		_let_go_s = -1.0
		return
	_let_go_s += delta
	if _let_go_s >= PartyTuning.standard().let_go_hold_s:
		_let_go_s = -1.0
		session.let_go()


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	var body := get_parent() as PlayerBody
	if body != null:
		body.intent = build_intent()
		count_let_go(body, delta)
		_attack(body)


# primero-lo-que-pasa: nobody swings lying down, nor with the press that got them up. A tap that came and went within
# one long frame is asked about before it is forgotten.
func _attack(body: PlayerBody) -> void:
	if not InputMap.has_action(ATTACK_ACTION):
		return
	var pressed: bool = Input.is_action_just_pressed(ATTACK_ACTION) and not _taken.has(ATTACK_ACTION)
	held(ATTACK_ACTION)
	if not pressed or body.menu_holds_input or body.rest_state != 0:
		return
	var session := CoopSession.of(body)
	if session != null:
		session.attack()
