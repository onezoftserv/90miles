class_name HostLostScreen
extends CanvasLayer
## The "host lost" screen (coop-networking "Disconnect handling"): shown on a client when the
## host goes away. The level decides where "Volver" leads (the title or the lobby, once one
## exists).
## vuelve-a-entrar: in a run it also offers "Volver a entrar", straight back to the same host, and says
## that the player's body waits (CoopSession.DISCONNECT_DOWNED_S).

## The player asked to leave the screen.
signal back_requested
## vuelve-a-entrar: the player asked to go back into the run.
signal return_requested

## What the player can do next (run-menu design D8).
const NEXT_STEP: String = "Vuelve al inicio para unirte otra vez o jugar a solas."
const NEXT_STEP_IN_RUN: String = "Si la partida sigue abierta, tu cuerpo te espera hasta %d segundos."
## aunque-se-caiga: the host's game keeps the run as it goes, so one that crashed can be opened again.
const RUN_WAITS: String = "Y si a quien hospeda se le cerró el juego, puede abrir el viaje otra vez con lo tuyo dentro. Si lo abandonó, se acabó."

## seguir-juntos: the host left the run for later.
const PUT_AWAY_TITLE: String = "Viaje guardado"
const PUT_AWAY: String = "Quien hospeda guardó el viaje."
const PUT_AWAY_NEXT: String = "Cuando lo abra otra vez, entra igual que hoy y sigues con lo tuyo."

## me-estan-llamando: the host's phone stopped the game.
const AWAY_TITLE: String = "Un momento"
const AWAY: String = "Quien hospeda está al teléfono."
const AWAY_NEXT: String = "El viaje se para hasta que cuelgue. ¿Tú le colgarías a tu mamá?"
const AWAY_LEAVE: String = "Salir"
## The way out shows only when it takes this long: most looks at a phone are over before.
const AWAY_LEAVE_S: float = 5.0

## seguir-juntos: the run is kept for another day, so there is no game to go back to now.
var put_away: bool = false
# me-estan-llamando: this is a wait, and leaves only by its button.
var _waits: bool = false

@onready var title: Label = %Title
@onready var message: Label = %Message
@onready var next_step: Label = %Next
@onready var back_button: Button = %Back
@onready var return_button: Button = %Return


func _ready() -> void:
	MenuLook.keep_rows(self)
	next_step.text = NEXT_STEP
	back_button.pressed.connect(back_requested.emit)
	return_button.pressed.connect(return_requested.emit)
	back_button.grab_focus()


## vuelve-a-entrar: the run may still be on: the way back shows, with the focus.
func offer_return() -> void:
	next_step.text = "%s %s" % [Habla.t(NEXT_STEP_IN_RUN) % roundi(CoopSession.DISCONNECT_DOWNED_S), Habla.t(RUN_WAITS)]
	return_button.visible = true
	return_button.grab_focus()


## seguir-juntos: nothing is lost: the run goes on when its host opens it again.
func tell_put_away() -> void:
	put_away = true
	title.text = PUT_AWAY_TITLE
	message.text = PUT_AWAY
	next_step.text = PUT_AWAY_NEXT


## me-estan-llamando: the run waits for the host's phone. Whatever was being pressed when it came does not leave
## the run: the button shows later, and has no focus until it is looked for.
func tell_away() -> void:
	_waits = true
	title.text = AWAY_TITLE
	message.text = AWAY
	next_step.text = AWAY_NEXT
	back_button.text = AWAY_LEAVE
	back_button.release_focus()
	back_button.visible = false
	get_tree().create_timer(AWAY_LEAVE_S).timeout.connect(back_button.show)


## Esc and the gamepad back button leave as "Volver" does.
func _unhandled_input(event: InputEvent) -> void:
	if _waits:
		if back_button.visible and not back_button.has_focus() and _looks_for_it(event):
			back_button.grab_focus()
		if not event is InputEventMouse:
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


static func _looks_for_it(event: InputEvent) -> bool:
	for action: StringName in [&"ui_cancel", &"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next"]:
		if event.is_action_pressed(action):
			return true
	return false
