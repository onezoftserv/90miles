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
## The buttons of the intent, which a window may take a press of.
const INTENT_ACTIONS: Array[StringName] = [&"run", &"crouch", &"interact"]
# el-mando-a-la-mano: the buttons whose press a window took: they do nothing until let go.
static var _taken: Array[StringName] = []


func _init() -> void:
	# Run before the body so its intent is current in the same physics frame.
	process_physics_priority = -10


## A window used `event` (a gamepad's B closed it, and B is also crouch): the actions it pressed do
## nothing in the player's intent until they are let go.
static func take(event: InputEvent) -> void:
	for action: StringName in INTENT_ACTIONS:
		if event.is_action_pressed(action) and not _taken.has(action):
			_taken.append(action)


# Whether `action` is held for the intent: down, and not a press some window took.
static func _held(action: StringName) -> bool:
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
	intent.run = _held(&"run")
	intent.crouch = _held(&"crouch")
	var body := get_parent() as PlayerBody
	var held_by_hud: bool = body != null and body.hud_holds_interact
	intent.interact_held = _held(&"interact") and not held_by_hud
	if hold_to_break_free and intent.interact_held and body != null and body.gripped:
		intent.interact_held = (Engine.get_physics_frames() / HOLD_TAP_TICKS) % 2 == 0
	return intent


func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	var body := get_parent() as PlayerBody
	if body != null:
		body.intent = build_intent()
		if not body.menu_holds_input and InputMap.has_action(ATTACK_ACTION) and Input.is_action_just_pressed(ATTACK_ACTION):
			var session := CoopSession.of(body)
			if session != null:
				session.attack()
