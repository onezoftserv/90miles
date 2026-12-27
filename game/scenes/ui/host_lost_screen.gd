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
const RUN_WAITS: String = "Y si a quien hospeda se le cerró el juego, puede reabrir el viaje: empiezas en la orilla, y lo que hiciste en esta isla no vuelve."
## a-las-claras: the same for a player who had died: no body waits, and nothing starts over for them. If they have
## not come back yet this run, they do at its next landing (el-que-vuelve).
const DEAD_NEXT: String = "Si el viaje sigue, entras como estabas: a mirar y a opinar."
const RETURNS_NEXT: String = "Vuelves a la vida en la próxima isla."

## seguir-juntos: the host left the run for later.
const PUT_AWAY_TITLE: String = "Viaje guardado"
const PUT_AWAY: String = "Quien hospeda guardó el viaje."
const PUT_AWAY_NEXT: String = "Cuando lo abra otra vez, entras igual que hoy. Empiezas en la orilla, y lo que hiciste o encontraste en esta isla no vuelve."
const PUT_AWAY_NEXT_DEAD: String = "Cuando lo abra otra vez, entras igual que hoy. Sigues como estabas: a mirar y a opinar."

## se-acabo-pa-todos: the host gave the run up.
const CALLED_OFF_TITLE: String = "Se acabó el viaje"
const CALLED_OFF: String = "Quien hospeda lo dio por terminado."
const CALLED_OFF_NEXT: String = "Este ya no sigue, pero para otro lo que sobra es mar."

## me-estan-llamando: the host's phone stopped the game.
const AWAY_TITLE: String = "Un momento"
const AWAY: String = "Quien hospeda está al teléfono."
const AWAY_NEXT: String = "El viaje se para hasta que cuelgue. ¿Tú le colgarías a tu mamá?"
const AWAY_LEAVE: String = "Salir"
## The way out shows only when it takes this long: most looks at a phone are over before.
const AWAY_LEAVE_S: float = 5.0

## me-estan-llamando: the host said that the run is kept for another day, or over: there is no game to go back to now.
var closed: bool = false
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


## vuelve-a-entrar: the run may still be on: the way back shows, with the focus. `dead`: the player had died, and
## `returns` at the next landing. `waits_s`: how long their place is kept.
func offer_return(dead: bool = false, returns: bool = false, waits_s: float = CoopSession.DISCONNECT_DOWNED_S) -> void:
	next_step.text = dead_line(DEAD_NEXT, returns) if dead else "%s %s" % [Habla.t(NEXT_STEP_IN_RUN) % roundi(waits_s), Habla.t(RUN_WAITS)]
	return_button.visible = true
	return_button.grab_focus()


## seguir-juntos: nothing is lost: the run goes on when its host opens it again.
func tell_put_away(dead: bool = false, returns: bool = false) -> void:
	closed = true
	title.text = PUT_AWAY_TITLE
	message.text = PUT_AWAY
	next_step.text = dead_line(PUT_AWAY_NEXT_DEAD, returns) if dead else PUT_AWAY_NEXT


## `line`, in the player's language, and that they come back at the next landing if they do.
static func dead_line(line: String, returns: bool) -> String:
	return "%s %s" % [Habla.t(line), Habla.t(RETURNS_NEXT)] if returns else line


## se-acabo-pa-todos: nobody will open that run again.
func tell_called_off() -> void:
	closed = true
	title.text = CALLED_OFF_TITLE
	message.text = CALLED_OFF
	next_step.text = CALLED_OFF_NEXT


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
