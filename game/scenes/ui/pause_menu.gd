class_name PauseMenu
extends CanvasLayer
## The run menu (ui-shell "Run menu" and "Abandoning a run", coop-networking "Pause"; run-menu
## design D1-D5; libreta-page; el-mapa): "Seguir", "Libreta", "Mapa", "Ajustes", "Controles" and
## "Abandonar viaje" in every mode. Solo
## freezes the whole simulation ("Pausa"); in co-op and for a host alone nothing pauses ("Menú",
## "La partida sigue.") and only this peer's player is held still, crouch kept. Ajustes, Controles
## and the abandon question open inside it in the dark run look; "Libreta" opens this peer's libreta
## and the route on paper (LibretaPage), read-only; "Mapa" opens the island as this peer's player
## knows it (MapPage), read-only, and the map key opens the menu straight on it and closes it again.
## Esc and the gamepad back button close one layer: an open view, else the menu. The back button
## never opens it (it is also crouch).

## "Abandonar" was confirmed: the shell ends this player's run and goes to the title.
signal abandon_confirmed
## la-clave: writes to the clipboard. Tests replace it.
var copy: Callable = DisplayServer.clipboard_set
## la-pausa-larga: "Guardar y salir" was confirmed: the shell keeps the run and goes to the title.
signal leave_confirmed
## Ajustes changed the display or "Reducir destellos": the shell applies it, as on the title.
signal display_changed
signal comfort_changed
signal volume_changed
## las-malas-palabras: "Sin malas palabras" changed in the run menu's Ajustes.
signal speech_changed
## el-ingles: "Idioma" changed in the run menu's Ajustes.
signal language_changed
## las-teclas-tuyas: a key or a button changed in the run menu's Controles.
signal keys_changed

enum Role {
	SOLO,
	HOST,
	CLIENT,
}

const ACTION: StringName = &"pause"
const CANCEL_ACTION: StringName = &"ui_cancel"
const SOLO_TAB: String = "Pausa"
const COOP_TAB: String = "Menú"
const COOP_LINE: String = "La partida sigue."
const ABANDON_QUESTION: String = "¿Abandonar el viaje?"
const ABANDON_ACTION: String = "Abandonar"
const ABANDON_LINES: Dictionary[Role, String] = {
	Role.SOLO: "Este viaje se pierde.",
	Role.HOST: "La partida se cierra y el viaje se pierde para todos.",
	Role.CLIENT: "El viaje sigue sin ti. Tu cuerpo te espera hasta 90 s; luego lo tuyo queda en el viaje hasta que vuelvas. Si paran todos, que guarde quien hospeda.",
}
## irse-tambien-cuenta: the same once the run is worth counting (LibretaKeeper.counts_now). A guest reads TAKE_LINE
## before theirs.
const COUNTED_LINES: Dictionary[Role, String] = {
	Role.SOLO: "El viaje se acaba aquí. Te llevas lo que ganaste.",
	Role.HOST: "La partida se cierra para todos. Te llevas lo que ganaste.",
}
const TAKE_LINE: String = "Te llevas lo que ganaste."
## irse-tambien-cuenta: a guest who is caught or down, whose things do not wait for them (PartySaveKeeper); the last
## one playing, without whom there is no run; and the last one, already down, who has not 90 s left.
const ABANDON_LINE_HELD: String = "El viaje sigue sin ti. Tu cuerpo te espera hasta 90 s. Si para entonces sigue en el suelo o con la guardia, vuelves sin tus cosas."
const ABANDON_LINE_LAST: String = "No queda nadie más en pie. Tu cuerpo te espera 90 s; si no vuelves, el viaje se acaba."
const ABANDON_LINE_END: String = "No queda nadie más en pie. Si te vas ahora, el viaje se acaba."
## aunque-se-caiga: the same for a guest whose player is dead: they leave with what they won.
const ABANDON_LINE_DEAD: String = "Sales de la partida y te llevas lo que ganaste hasta aquí."
## que-viaje-es: a dead guest's in a run that does not count.
const ABANDON_LINE_UNCOUNTED: String = "Sales de la partida. Este viaje no suma."
## palabra-de-balsero: what the host reads as well while the run can be left for later.
const SAVE_INSTEAD: String = "Para seguirlo otro día: «Guardar y salir»."
## el-que-se-va-primero: a guest gives nothing up, they leave.
const GO_QUESTION: String = "¿Salir de la partida?"
const GO_ACTION: String = "Salir"
const ABANDON_TEXT: String = "Abandonar viaje"
## la-clave (ui-shell "The words to give a friend"): the run's four words and the button that copies them.
const CLAVE_LINE: String = "Clave: %s"
const COPY_CLAVE_TEXT: String = "Copiar la clave"
const COPIED_CLAVE_TEXT: String = "Copiada"
const GO_TEXT: String = "Salir de la partida"
const LEAVE_QUESTION: String = "¿Dejar el viaje pa' después?"
const LEAVE_LINE: String = "Cuando vuelvas, empiezas en la orilla de esta isla, sin lo que hiciste ni encontraste en ella. La salud y las cosas que perdiste no vuelven; la sed, el hambre y la energía quedan casi como cuando empezaste en ella, y lo dormido no se pierde."
## seguir-juntos: the same for the host of a co-op run.
const LEAVE_LINE_HOST: String = "El viaje se guarda aquí con lo de cada uno y la partida se cierra para todos. Al abrirlo otra vez, se empieza en la orilla de esta isla, sin lo que se hizo ni se encontró en ella."
## el-que-se-va-primero: how much of the evening leaving now takes back, before either line.
const HERE_NEW: String = "Acabas de llegar a esta isla: es el mejor momento."
const HERE_NEW_HOST: String = "Acaban de llegar a esta isla: es el mejor momento."
const HERE_MIN: String = "Llevas %d minutos en esta isla."
const HERE_MIN_HOST: String = "Llevan %d minutos en esta isla."
## Fewer minutes than this on the island are no loss.
const NEW_MIN: int = 3
const LEAVE_ACTION: String = "Guardar y salir"
const SETTINGS_SCENE: PackedScene = preload("res://scenes/shell/settings_screen.tscn")
const CONTROLS_SCENE: PackedScene = preload("res://scenes/shell/controls_card.tscn")
const CONFIRM_SCENE: PackedScene = preload("res://scenes/ui/confirm_box.tscn")
## Loaded when the page opens, not preloaded: the page's script names the session, whose scripts
## lead back to the run HUD that preloads this menu.
const LIBRETA_SCENE: String = "res://scenes/shell/libreta_page.tscn"
## la-invitacion: how a friend gets into a run that is already going, for its host.
const INVITE_SCENE: String = "res://scenes/shell/invite_screen.tscn"
## el-mapa: loaded when the page opens, for the same reason.
const MAP_SCENE: String = "res://scenes/shell/map_page.tscn"
## el-mapa: the key that opens the menu on the map and closes it (M; a gamepad opens "Mapa").
const MAP_ACTION: StringName = &"map"

var session: CoopSession
## The install's settings, handed over by the shell; Ajustes saves into it.
var settings: GameSettings
## The open view (Ajustes, Controles or the question), or null when the buttons show.
var view: Control = null
var _opener: Button = null
# The open view came straight from play, by the map's own button.
var _from_play: bool = false
var _held_body: PlayerBody = null
# el-mando-entero: a panel (the crafting list, a talk) already held the player when the menu opened
# over it, so closing the menu leaves the hold to that panel.
var _held_before: bool = false

@onready var frame: Control = %Frame
@onready var title: Label = %Title
@onready var line: Label = %Line
## la-practica: this peer's player's skill levels, one compact row under the tab.
@onready var practica_row: Label = %Practica
@onready var resume_button: Button = %Resume
@onready var libreta_button: Button = %Libreta
@onready var map_button: Button = %Mapa
@onready var invite_button: Button = %Invite
@onready var settings_button: Button = %Settings
@onready var controls_button: Button = %Controls
@onready var leave_button: Button = %Leave
@onready var abandon_button: Button = %Abandon
@onready var clave_line: Label = %ClaveLine
@onready var copy_button: Button = %CopyClave
@onready var views: Control = %Views


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(resume)
	libreta_button.pressed.connect(open_libreta)
	map_button.pressed.connect(open_map)
	invite_button.pressed.connect(open_invite)
	settings_button.pressed.connect(open_settings)
	controls_button.pressed.connect(open_controls)
	leave_button.pressed.connect(ask_leave)
	abandon_button.pressed.connect(ask_abandon)
	copy_button.pressed.connect(copy_clave)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


## el-mando-entero: a solo run stops by itself when the player cannot be playing it: the game's window
## lost the focus. It waits on the menu until they press "Seguir".
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_alone()


# The gamepad was unplugged or ran out of battery mid-run.
func _on_joy_connection_changed(_device: int, connected: bool) -> void:
	if not connected:
		pause_alone()


## Opens the menu on a solo run that is going; false when it is not solo, is already stopped, or the
## run is over. A co-op run never stops, so nothing opens over it.
func pause_alone() -> bool:
	if not is_node_ready() or visible or role() != Role.SOLO or get_tree().paused:
		return false
	var hud := get_parent() as RunHud
	if hud != null and hud.screen_shown:
		return false
	return open()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(MAP_ACTION):
		if toggle_map() and is_inside_tree():
			get_viewport().set_input_as_handled()
		return
	var pause: bool = event.is_action_pressed(ACTION)
	var cancel: bool = event.is_action_pressed(CANCEL_ACTION)
	if not pause and not cancel:
		return
	if not visible:
		if pause and open() and is_inside_tree():
			get_viewport().set_input_as_handled()
		return
	if view != null:
		_back()
	else:
		resume()
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func toggle() -> bool:
	return resume() if visible else open()


## Shows the menu with "Seguir" focused. Solo freezes the run; otherwise this peer's player is held.
func open() -> bool:
	if session == null or not is_instance_valid(session):
		return false
	var frozen: bool = session.set_paused(true)
	title.text = SOLO_TAB if frozen else COOP_TAB
	line.text = COOP_LINE
	line.visible = not frozen
	var info: NetHostInfo = NetManager.host_info()
	var keeper := RunSaveKeeper.of(session)
	leave_button.visible = keeper != null and not keeper.waits()
	abandon_button.text = GO_TEXT if role() == Role.CLIENT else ABANDON_TEXT
	invite_button.visible = role() == Role.HOST and info != null and info.port > 0
	_show_practica()
	_show_clave()
	# la-pantalla-responde: the menu comes up as the dark does; the focus is its own from the first frame.
	if not visible:
		HudPop.play(frame, HudPop.SLIDE, Vector2.DOWN)
		HudShade.dim($Shade as CanvasItem)
	visible = true
	_hold(not frozen)
	resume_button.grab_focus()
	return true


## la-clave: puts the message with this run's words where the player can paste it.
func copy_clave() -> void:
	copy.call(ShareText.clave(RunDice.number_of(session)))
	copy_button.text = COPIED_CLAVE_TEXT


# la-clave: the same words for everybody in the party, host or guest.
func _show_clave() -> void:
	var number: int = RunDice.number_of(session)
	clave_line.visible = number != 0
	copy_button.visible = clave_line.visible
	copy_button.text = COPY_CLAVE_TEXT
	clave_line.text = Habla.t(CLAVE_LINE) % Clave.words_of(number) if number != 0 else ""


# la-practica: the row of this peer's player's levels ("Pesca 1 · Constr. 2 · ..."), read from the
# copy this peer holds; hidden with no player.
func _show_practica() -> void:
	var practica: Practica = Practica.of(session.body(session.multiplayer.get_unique_id()))
	practica_row.visible = practica != null
	practica_row.text = practica.row_text(CoopSession.locale_of(session)) if practica != null else ""


## Closes the menu (and any view) and lets the run go on.
func resume() -> bool:
	# la-b-no-agacha: a gamepad's B is also crouch.
	PlayerInput.take_new()
	close_view()
	if session != null and is_instance_valid(session):
		session.set_paused(false)
	_hold(false)
	visible = false
	return true


## This peer's part in the run: solo, the host (alone or not) or a client.
func role() -> Role:
	if session == null or not is_instance_valid(session):
		return Role.SOLO
	if session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return Role.SOLO
	return Role.HOST if session.multiplayer.is_server() else Role.CLIENT


## The libreta so far and the route, on paper (libreta-page): it reads this peer's libreta and,
## through the run HUD this menu is on, where the party is. Nothing is sent and nothing changes.
func open_libreta() -> void:
	var page := (load(LIBRETA_SCENE) as PackedScene).instantiate() as LibretaPage
	_open_view(page, libreta_button)
	page.bind(session, get_parent())
	page.back_requested.connect(close_view)


## el-mapa: the island this peer's player stands on, as far as they know it, on paper. Nothing is
## sent and nothing changes.
func open_map() -> void:
	var page := (load(MAP_SCENE) as PackedScene).instantiate() as MapPage
	_open_view(page, map_button)
	page.bind(session)
	page.back_requested.connect(_back)


## el-mapa: the map key. With the map open it closes the menu; otherwise it opens the menu, if it is
## not open, straight on the map. False with no session.
func toggle_map() -> bool:
	if visible and view is MapPage:
		return resume()
	var from_play: bool = not visible
	if from_play and not open():
		return false
	open_map()
	_from_play = from_play
	return true


## la-invitacion: the window about friends in other houses, in the dark run look.
func open_invite() -> void:
	var info: NetHostInfo = NetManager.host_info()
	if info == null:
		return
	var screen := (load(INVITE_SCENE) as PackedScene).instantiate() as InviteScreen
	_open_view(screen, invite_button)
	MenuLook.to_run(screen)
	screen.bind(settings, info.port, info.addresses[0] if not info.addresses.is_empty() else "")
	screen.back_requested.connect(close_view)


func open_settings() -> void:
	if settings == null:
		return
	var screen := SETTINGS_SCENE.instantiate() as SettingsScreen
	_open_view(screen, settings_button)
	screen.bind(settings)
	screen.hide_name()
	MenuLook.to_run(screen)
	screen.back_requested.connect(close_view)
	screen.display_changed.connect(display_changed.emit)
	screen.comfort_changed.connect(comfort_changed.emit)
	screen.volume_changed.connect(volume_changed.emit)
	screen.speech_changed.connect(speech_changed.emit)
	screen.language_changed.connect(_on_language_changed)
	screen.letters_changed.connect(_settings_in_other_letters, CONNECT_DEFERRED)


# los-menus-en-grande: the window is made again, where the player was.
func _settings_in_other_letters() -> void:
	# The menu may have closed in the same frame.
	if not visible or not view is SettingsScreen:
		return
	open_settings()
	(view as SettingsScreen).open_comfort()


# ultima-vuelta: the levels' row is written here, not by the menus' translation.
func _on_language_changed() -> void:
	language_changed.emit()
	_show_practica()


func open_controls() -> void:
	var card := CONTROLS_SCENE.instantiate() as ControlsCard
	_open_view(card, controls_button)
	card.for_run(role() == Role.SOLO)
	if settings != null:
		card.offer_keys(settings)
		card.keys_changed.connect(keys_changed.emit)
	MenuLook.to_run(card)
	card.back_requested.connect(close_view)


## la-pausa-larga: asks whether to leave the run for later, or says on the menu's line why not now.
func ask_leave() -> void:
	var refused: String = RunSaveKeeper.of(session).why_not()
	if not refused.is_empty():
		line.text = refused
		line.visible = true
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	var box := CONFIRM_SCENE.instantiate() as ConfirmBox
	_open_view(box, leave_button)
	MenuLook.to_run(box)
	box.ask(LEAVE_QUESTION, _leave_line(), LEAVE_ACTION)
	box.confirmed.connect(_on_leave_confirmed)
	box.cancelled.connect(close_view)


func _leave_line() -> String:
	var solo: bool = role() == Role.SOLO
	var minutes: int = RunSaveKeeper.of(session).here_min()
	var here: String = HERE_NEW if solo else HERE_NEW_HOST
	if minutes >= NEW_MIN:
		here = Habla.t(HERE_MIN if solo else HERE_MIN_HOST) % minutes
	return "%s %s" % [Habla.t(here), Habla.t(LEAVE_LINE if solo else LEAVE_LINE_HOST)]


func _on_leave_confirmed() -> void:
	resume()
	leave_confirmed.emit()


func ask_abandon() -> void:
	var box := CONFIRM_SCENE.instantiate() as ConfirmBox
	_open_view(box, abandon_button)
	MenuLook.to_run(box)
	var guest: bool = role() == Role.CLIENT
	var libreta := LibretaKeeper.of(session)
	var counted: bool = libreta != null and libreta.counts_now()
	var line: String = _guest_line(counted) if guest else (COUNTED_LINES if counted else ABANDON_LINES)[role()]
	if role() == Role.HOST and leave_button.visible:
		line = "%s %s" % [Habla.t(line), Habla.t(SAVE_INSTEAD)]
	box.ask(GO_QUESTION if guest else ABANDON_QUESTION, line, GO_ACTION if guest else ABANDON_ACTION)
	box.confirmed.connect(_on_abandon_confirmed)
	box.cancelled.connect(close_view)


# What a guest leaves behind, by how their player is.
func _guest_line(counted: bool) -> String:
	var own: PlayerBody = session.body(session.multiplayer.get_unique_id())
	if own == null:
		return ABANDON_LINES[Role.CLIENT]
	if own.meters.dead:
		return ABANDON_LINE_DEAD if RunKind.counts(session) else ABANDON_LINE_UNCOUNTED
	var line: String = ABANDON_LINES[Role.CLIENT]
	var down: bool = own.meters.downed or own.meters.last_stand
	if not session.others_play_on(session.peer_of(own)):
		line = ABANDON_LINE_END if down else ABANDON_LINE_LAST
	elif down or own.captive or own.taken:
		line = ABANDON_LINE_HELD
	return "%s %s" % [Habla.t(TAKE_LINE), Habla.t(line)] if counted else line


# suelta-al-caer: B, Esc or "Volver" on an open view. The map its own button opened from play goes back to
# play, as that button does; any other view goes back to the menu it was opened from.
func _back() -> void:
	if _from_play:
		resume()
	else:
		close_view()


## Closes the open view and gives the focus back to the button that opened it.
func close_view() -> void:
	_from_play = false
	if view == null:
		return
	var closing: Control = view
	view = null
	closing.visible = false
	closing.queue_free()
	frame.visible = true
	if visible and _opener != null:
		_opener.grab_focus()


func _open_view(opened: Control, opener: Button) -> void:
	close_view()
	_opener = opener
	view = opened
	frame.visible = false
	views.add_child(opened)
	HudPop.play(opened, HudPop.SLIDE, Vector2.DOWN)


func _on_abandon_confirmed() -> void:
	resume()
	abandon_confirmed.emit()


# Holds (or lets go of) this peer's player while the menu is open in co-op (run-menu design D2).
func _hold(on: bool) -> void:
	if is_instance_valid(_held_body):
		_held_body.menu_holds_input = _held_before
	_held_body = null
	if not on or session == null or not is_instance_valid(session):
		return
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id())
	if body != null:
		_held_before = body.menu_holds_input
		body.menu_holds_input = true
		_held_body = body
