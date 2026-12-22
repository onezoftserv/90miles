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
const NEXT_STEP: String = "Vuelve al inicio para unirte otra vez o jugar solo."
const NEXT_STEP_IN_RUN: String = "Si la partida sigue abierta, tu cuerpo te espera %d segundos."

## seguir-juntos: the host left the run for later.
const PUT_AWAY_TITLE: String = "Viaje guardado"
const PUT_AWAY: String = "El anfitrión guardó el viaje."
const PUT_AWAY_NEXT: String = "Cuando lo abra otra vez, entra igual que hoy y sigues con lo tuyo."

@onready var title: Label = %Title
@onready var message: Label = %Message
@onready var next_step: Label = %Next
@onready var back_button: Button = %Back
@onready var return_button: Button = %Return


func _ready() -> void:
	next_step.text = NEXT_STEP
	back_button.pressed.connect(back_requested.emit)
	return_button.pressed.connect(return_requested.emit)
	back_button.grab_focus()


## vuelve-a-entrar: the run may still be on: the way back shows, with the focus.
func offer_return() -> void:
	next_step.text = Habla.t(NEXT_STEP_IN_RUN) % roundi(CoopSession.DISCONNECT_DOWNED_S)
	return_button.visible = true
	return_button.grab_focus()


## seguir-juntos: nothing is lost: the run goes on when its host opens it again.
func tell_put_away() -> void:
	title.text = PUT_AWAY_TITLE
	message.text = PUT_AWAY
	next_step.text = PUT_AWAY_NEXT


## Esc and the gamepad back button leave as "Volver" does.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
