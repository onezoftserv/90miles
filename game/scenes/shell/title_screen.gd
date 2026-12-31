class_name TitleScreen
extends Control
## ui-shell "Title screen": the logo over an animated sea with a raft out on the sun's glitter
## (art-balsa), a vertical menu (Shattered Pixel Dungeon's title), one panel that describes the
## focused option (DCSS's main menu) and the version. It only asks: the shell decides what each
## choice does.
## a-la-entrada: the ways to play stand in one column, a picture on each, the rest of the menu in two
## under them, and the panel stands beside the focused button.
## oficio-cierto: "Jugar a solas" asks the oficio first (Shattered Pixel Dungeon's hero select): the
## oficio window opens over the menu with the saved one focused; a pick saves it and only then asks
## for the solo run (`solo_requested`); "Volver" or Esc leaves the menu as it was.

signal solo_requested
## la-pausa-larga: "Seguir el viaje": the solo run left halfway goes on.
signal go_on_requested
signal host_requested
## seguir-juntos: the co-op run this player hosted goes on.
signal go_on_group_requested
## aunque-se-vaya-la-luz: the player said that the kept run last saved `at` may go (`party`: the one they hosted).
signal run_let_go(party: bool, at: float)
signal join_requested
## los-recuerdos: the Recuerdos page (what carries between runs, and the keepsakes to bring).
signal recuerdos_requested
signal settings_requested
## la-otra-lengua: the first launch's name window changed the language, already saved.
signal language_changed
## los-menus-en-grande: it changed the size of the letters, already saved; with the name as far as it is `written`.
signal letters_changed(written: String)
signal controls_requested
signal credits_requested
signal quit_requested

const HOST_DESCRIPTION: String = "Abre una partida para hasta 4 jugadores. Los demás se unen por IP en el puerto UDP 7777."
## One per menu button, in order.
const DESCRIPTIONS: Array[String] = [
	"Una persona, sin red: nadie espera a nadie. Sobrevive y busca cómo salir de la isla.",
	HOST_DESCRIPTION,
	"Entra a una partida con su dirección IP.",
	"Lo que te llevas de una travesía a otra: lo aprendido, los puntos y los recuerdos que escoges.",
	"Tu nombre, la pantalla, la escala y el volumen.",
	"Las teclas y los botones del mando para cada cosa.",
	"Quién hizo el arte y las fuentes del juego, y con qué licencias.",
	"Cierra el juego.",
]

## la-pausa-larga: the button's own line (which island and which day), and the question a new run asks
## while there is one to go on with.
const GO_ON_LINE: String = "Tu viaje a medias: isla %d, día %d. Empiezas otra vez en la orilla de esa isla."
const NEW_QUESTION: String = "¿Empezar otro viaje?"
const NEW_LINE: String = "El que dejaste a medias se pierde."
const NEW_ACTION: String = "Empezar"

## seguir-juntos: what "Hospedar partida" says and asks while the party's run waits.
const GROUP_QUESTION: String = "¿Seguir el viaje del grupo?"
const GROUP_LINE: String = "Isla %d, día %d, con %s."
const GROUP_LINE_ALONE: String = "Isla %d, día %d."
const GROUP_ACTION: String = "Seguir"
const GROUP_NEW: String = "Viaje nuevo"
const GROUP_WAITS: String = "El viaje del grupo está guardado: isla %d, día %d. Aquí lo sigues."
## el-que-se-va-primero: the run left halfway as somebody's guest is on that somebody's computer.
const GUEST_WAITS: String = "Si %s guardó el viaje que llevan juntos (isla %d), que lo abra en su juego. Tú entras por aquí."
const GUEST_QUESTION: String = "¿Hospedar otro viaje?"
const GUEST_LINE: String = "Si %s guardó el que llevan juntos, está en su juego: que lo abra allá, y tú dale a «Unirse». Aquí empiezas uno nuevo."
## No kept run is in a new one's way.
const NO_RUN: float = -1.0

## contar-un-fallo: what the first title after a crash says, on the red band.
const CRASHED: String = "La última vez el juego se cerró de golpe. Cuéntalo en Ajustes, «Contar un fallo»."

## The most a row of the goal takes across the title.
const GOAL_PX: float = 480.0
const GOAL_ROWS: int = 2

const CONFIRM_SCENE: PackedScene = preload("res://scenes/ui/confirm_box.tscn")
const NAME_PROMPT_SCENE: PackedScene = preload("res://scenes/shell/name_prompt.tscn")
const OFICIO_SCENE: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
## The raft's two frames stand side by side in its texture; the second has the raft a pixel higher
## on the swell, and they swap every RAFT_BOB_S.
const RAFT_FRAME: Vector2 = Vector2(176.0, 108.0)
const RAFT_BOB_S: float = 0.9
## a-la-entrada: the hint never goes below this row, where the version stands.
const HINT_BOTTOM: float = 344.0

## aunque-se-vaya-la-luz: when the kept run that a new one would take the place of was last saved, or NO_RUN:
## the one offered, or one that may be another window's or the one this game has just crashed out of.
var solo_at: float = NO_RUN
var group_at: float = NO_RUN
## el-que-se-va-primero: the player was told whose computer has their run, and wants to host another.
signal guest_run_told

## Looks at the kept runs again (the shell sets it): another window may have left one, or taken it, since the
## title came up.
var look_again: Callable = Callable()
## The first-launch name window while it is open (run-menu design D7), else null.
var name_prompt: NamePrompt = null
## oficio-cierto: the oficio window "Jugar a solas" opened, while it is open; else null.
var oficio_screen: OficioScreen = null
## oficio-cierto: the install's settings, where the oficio picked before a solo run is kept (the
## shell sets them). Without them the window marks the fresh install's background and keeps nothing.
var settings: GameSettings = null

## la-pausa-larga: "Seguir el viaje", above the rest; hidden with no run to go on with.
@onready var go_on: Button = %GoOn
@onready var sea: ColorRect = %Sea
@onready var logo: TextureRect = %Logo
@onready var flavour: Label = %Flavour
@onready var goal: Label = %Goal
@onready var goal_plate: PanelContainer = %GoalPlate
@onready var description: Label = %Description
@onready var version: Label = %Version
## A failure to host, on a red band under the description; hidden until show_error (design D6).
@onready var status: Label = %Status
@onready var _menu: VBoxContainer = %Menu
## Ajustes, Controles, Créditos and Salir, two and two under the ways to play.
@onready var _more: GridContainer = %More
## The description and the red band, beside the focused button.
@onready var hint: VBoxContainer = %Hint
## The raft against the last sun, bobbing between its two frames.
@onready var raft: TextureRect = %Raft

var _bob_s: float = 0.0
# a-la-entrada: the menu's buttons in DESCRIPTIONS' order, and the one the hint stands beside.
var _choices: Array[Button] = []
var _described: Button = null
var _go_on_line: String = ""
var _question: ConfirmBox = null
# seguir-juntos: the party's run that waits, and what hosting asks about it; empty with none.
var _group_line: String = ""
var _group_waits: String = ""
# el-que-se-va-primero: what "Unirse" says of the run left as a guest, and whether hosting still has to ask.
var _guest_waits: String = ""
var _guest_line: String = ""
## la-clave: the number of the clave put in before a solo run, or 0; the shell gives it to the trip.
var clave: int = 0
# oficio-cierto: the open oficio window had a pick, so its closing asks for the solo run.
var _oficio_picked: bool = false
# aunque-se-vaya-la-luz: the kept run (its last save) the player has said may go.
var _let_go_at: float = NO_RUN


func _ready() -> void:
	version.text = "v%s" % ProjectSettings.get_setting("application/config/version", "")
	# Its own copy of the frame window, so the bob never edits the scene's shared texture.
	raft.texture = raft.texture.duplicate()
	var requests: Array[Signal] = [solo_requested, host_requested, join_requested, recuerdos_requested, settings_requested, controls_requested, credits_requested, quit_requested]
	_choices = buttons()
	var menu := _choices
	for i: int in menu.size():
		# oficio-cierto: "Jugar a solas" asks the oficio before it asks for the run.
		if i == 0:
			menu[i].pressed.connect(ask_solo)
		elif requests[i] == host_requested:
			menu[i].pressed.connect(ask_host)
		else:
			menu[i].pressed.connect(requests[i].emit)
		menu[i].focus_entered.connect(_describe.bind(i))
		menu[i].mouse_entered.connect(menu[i].grab_focus)
	go_on.pressed.connect(go_on_requested.emit)
	go_on.focus_entered.connect(func() -> void: _hint_beside(go_on, _go_on_line))
	go_on.mouse_entered.connect(go_on.grab_focus)
	HudStyle.keep_rows(description)
	HudStyle.keep_rows(status)
	hint.minimum_size_changed.connect(_place_hint)
	_menu.sort_children.connect(_place_hint)
	menu[0].grab_focus()
	_describe(0)


## una-meta-a-tu-alcance: under the name of the game, what `perfil` is closest to: the same line the last
## run's summary ended on. Nothing before the first run.
func show_goal(perfil: Perfil) -> void:
	var next: Recuerdos.Goal = Recuerdos.closest(perfil if perfil != null and perfil.runs > 0 else null)
	say_goal(next.line, next.full)
	# las-paginas-claras: something won that has not been looked at waits in there.
	NewBadge.show_on(_menu.get_node(^"Recuerdos") as Button, perfil != null and not perfil.unseen.is_empty())


## a-la-entrada: `words` on a dark plate with the objective's flag, as wide as they are and two rows at most, so
## they are read over any part of the sky; no plate with nothing to say. a-las-claras: `full` in their place when it
## takes no more rows than that.
func say_goal(words: String, full: String = "") -> void:
	goal.text = full if not full.is_empty() and HudStyle.rows_in(goal, full, GOAL_PX) <= GOAL_ROWS else words
	HudStyle.even(goal, GOAL_PX)
	goal_plate.visible = not words.is_empty()


## la-pausa-larga: there is a run to go on with, on island `index` on day `day`, last saved `at`. The focus
## goes to it unless the player has already moved.
func offer_run(index: int, day: int, at: float = 0.0) -> void:
	solo_at = at
	_go_on_line = Habla.t(GO_ON_LINE) % [index, day]
	if go_on.visible:
		if go_on.has_focus():
			_hint_beside(go_on, _go_on_line)
		return
	var untouched: bool = buttons()[0].has_focus()
	go_on.visible = true
	# Behind a window it waits for the focus with the others.
	go_on.focus_mode = Control.FOCUS_NONE if is_covered() else Control.FOCUS_ALL
	if untouched:
		go_on.grab_focus()


## aunque-se-vaya-la-luz: there is no run to go on with, or not any more. `at`: one is kept that may be another
## window's.
func offer_no_run(at: float = NO_RUN) -> void:
	solo_at = at
	if not go_on.visible:
		return
	var had_it: bool = go_on.has_focus()
	go_on.visible = false
	if had_it:
		focus_button(&"Solo")


## seguir-juntos: there is a co-op run to go on with, on island `index`, day `day`, with `names`.
func offer_group_run(index: int, day: int, names: Array, at: float = 0.0) -> void:
	group_at = at
	_group_line = Habla.t(GROUP_LINE_ALONE) % [index, day] if names.is_empty() else Habla.t(GROUP_LINE) % [index, day, ", ".join(names)]
	_say_group_waits(Habla.t(GROUP_WAITS) % [index, day])


## The same as `offer_no_run`, for the party's.
func offer_no_group_run(at: float = NO_RUN) -> void:
	group_at = at
	_group_line = ""
	_say_group_waits("")


func _say_group_waits(text: String) -> void:
	_group_waits = text
	var host := _menu.get_node(^"Host") as Button
	if host.has_focus():
		_hint_beside(host, _group_waits if not _group_waits.is_empty() else HOST_DESCRIPTION)


## el-que-se-va-primero: a run left halfway as the guest of `host_name`, on island `index`. `ask`: hosting says so
## once before it begins another.
func tell_guest_run(host_name: String, index: int, ask: bool) -> void:
	_guest_waits = Habla.t(GUEST_WAITS) % [host_name, index]
	_guest_line = Habla.t(GUEST_LINE) % host_name if ask else ""
	var join := _menu.get_node(^"Join") as Button
	if join.has_focus():
		_hint_beside(join, _guest_waits)


## a-las-claras: whoever comes from reading that a run still waits for them finds the way back in under their hand.
func point_at_join() -> void:
	if not _guest_waits.is_empty():
		focus_button(&"Join")


## "Hospedar partida": straight to the lobby, or first which run while the party's waits.
func ask_host() -> void:
	_let_go_at = NO_RUN
	_look_again()
	if _group_line.is_empty():
		if _guest_line.is_empty() or group_at != NO_RUN:
			_ask_new_run(true, host_requested.emit)
		elif not is_covered():
			_ask_guest()
		return
	if is_covered():
		return
	_open_question(&"Host").ask(GROUP_QUESTION, _group_line, GROUP_ACTION, true)
	_question.offer_other(GROUP_NEW)
	_question.other_chosen.connect(func() -> void:
		_close_question(&"Host")
		_ask_new_run(true, host_requested.emit))
	_question.confirmed.connect(func() -> void:
		_close_question(&"Host")
		go_on_group_requested.emit())


func _ask_guest() -> void:
	_open_question(&"Host").ask(GUEST_QUESTION, _guest_line, GROUP_NEW, true)
	_question.confirmed.connect(func() -> void:
		_close_question(&"Host")
		_guest_line = ""
		guest_run_told.emit()
		_ask_new_run(true, host_requested.emit))


## "Jugar a solas": straight to the oficio, or the question first while a run is waiting.
func ask_solo() -> void:
	_let_go_at = NO_RUN
	_ask_new_run(false, ask_oficio)


# aunque-se-vaya-la-luz: does `then`, what a new run (the party's, or solo) begins with. While a kept run is
# in its way it asks first, and a yes is for the run asked about: for that one as it was last saved.
func _ask_new_run(party: bool, then: Callable) -> void:
	_look_again()
	var at: float = group_at if party else solo_at
	if at == NO_RUN or at == _let_go_at:
		then.call()
		return
	if is_covered():
		return
	var button: StringName = &"Host" if party else &"Solo"
	_open_question(button).ask(NEW_QUESTION, NEW_LINE, NEW_ACTION, true)
	_question.confirmed.connect(func() -> void:
		_close_question(button)
		_let_go_at = at
		run_let_go.emit(party, at)
		_ask_new_run(party, then))


func _look_again() -> void:
	if look_again.is_valid():
		look_again.call()


## Whether a window is open over the menu.
func is_covered() -> bool:
	return _question != null or oficio_screen != null or name_prompt != null


func _open_question(back_to: StringName) -> ConfirmBox:
	_give_focus_up()
	_show_menu(false, false)
	_question = CONFIRM_SCENE.instantiate() as ConfirmBox
	add_child(_question)
	_question.cancelled.connect(_close_question.bind(back_to))
	return _question


func _close_question(back_to: StringName) -> void:
	_question.queue_free()
	_question = null
	_show_menu(true)
	_take_focus_back()
	focus_button(back_to)


func _give_focus_up() -> void:
	for button: Button in buttons():
		button.focus_mode = Control.FOCUS_NONE


func _take_focus_back() -> void:
	for button: Button in buttons():
		button.focus_mode = Control.FOCUS_ALL


func _process(delta: float) -> void:
	_bob_s += delta
	raft_frame(int(_bob_s / RAFT_BOB_S) % 2)


## Shows the raft's frame `index` (0 or 1).
func raft_frame(index: int) -> void:
	var window := raft.texture as AtlasTexture
	var region := Rect2(Vector2(RAFT_FRAME.x * float(index), 0.0), RAFT_FRAME)
	if window != null and window.region != region:
		window.region = region


## The menu buttons that show, top to bottom.
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _menu.get_children() + _more.get_children():
		var button := child as Button
		if button != null and button.visible:
			found.append(button)
	return found


## Shows `text` on the red band under the description panel, until the title is left. Moving the
## focus or the pointer changes only the description.
func show_error(text: String) -> void:
	status.text = text
	status.visible = not text.is_empty()


## Opens the first-launch name window over the menu: the buttons give up the focus until it
## closes, then "Jugar a solas" takes it.
func ask_name(source: GameSettings) -> void:
	if name_prompt != null:
		return
	_give_focus_up()
	_show_menu(false, false)
	name_prompt = NAME_PROMPT_SCENE.instantiate() as NamePrompt
	add_child(name_prompt)
	name_prompt.closed.connect(_on_name_given)
	name_prompt.language_changed.connect(language_changed.emit)
	name_prompt.letters_changed.connect(func() -> void: letters_changed.emit(name_prompt.field.text))
	name_prompt.ask(source)


func _on_name_given() -> void:
	if name_prompt != null:
		name_prompt.queue_free()
		name_prompt = null
	_show_menu(true)
	_take_focus_back()
	buttons()[0].grab_focus()


## oficio-cierto: opens the oficio window over the menu (the buttons give up the focus until it
## closes); a pick asks for the solo run, a close without one gives "Jugar a solas" the focus back.
func ask_oficio() -> void:
	if oficio_screen != null or name_prompt != null:
		return
	_give_focus_up()
	_show_menu(false)
	oficio_screen = OFICIO_SCENE.instantiate() as OficioScreen
	oficio_screen.heading_text = OficioScreen.START_HEADING
	oficio_screen.takes_clave = true
	oficio_screen.clave = clave
	oficio_screen.clave_changed.connect(func(number: int) -> void: clave = number)
	add_child(oficio_screen)
	oficio_screen.picked.connect(_on_oficio_picked)
	oficio_screen.closed.connect(_on_oficio_closed)
	oficio_screen.ask(settings)


# con-ojos-frescos: a window opened over the menu takes its buttons and signs away, or half words stand round it;
# one as large as the oficios' (`whole`) stands over the sea alone, as Ajustes and Controles do.
func _show_menu(on: bool, whole: bool = true) -> void:
	for piece: Control in [_menu, hint] + ([logo, flavour, raft, version] if whole else []):
		piece.visible = on
	goal_plate.visible = on and not goal.text.is_empty()


func _on_oficio_picked(_id: StringName) -> void:
	_oficio_picked = true


func _on_oficio_closed() -> void:
	if oficio_screen != null:
		oficio_screen.queue_free()
		oficio_screen = null
	_show_menu(true)
	_take_focus_back()
	buttons()[0].grab_focus()
	if _oficio_picked:
		_oficio_picked = false
		# aunque-se-vaya-la-luz: a run that turned up while the oficio was being picked is asked about now.
		_ask_new_run(false, solo_requested.emit)


## Puts the focus on the button named `node_name` (as in the scene: "Settings", "Controls"), as
## when a screen it opened closes. A window over the title (the first launch's name) keeps the focus.
func focus_button(node_name: StringName) -> void:
	var button := _menu.get_node_or_null(NodePath(String(node_name))) as Button
	if button == null:
		button = _more.get_node_or_null(NodePath(String(node_name))) as Button
	if button != null and button.focus_mode != Control.FOCUS_NONE:
		button.grab_focus()


func _describe(index: int) -> void:
	var words: String = DESCRIPTIONS[index]
	if words == HOST_DESCRIPTION and not _group_waits.is_empty():
		words = _group_waits
	elif _choices[index].name == &"Join" and not _guest_waits.is_empty():
		words = _guest_waits
	_hint_beside(_choices[index], words)


# a-la-entrada: the panel says `words` beside `button`.
func _hint_beside(button: Button, words: String) -> void:
	_described = button
	description.text = words
	_place_hint()


# The hint's top is the button's, unless its words would run under the version.
func _place_hint() -> void:
	if _described == null:
		return
	var high: float = hint.get_combined_minimum_size().y
	hint.size.y = high
	hint.position.y = minf(_described.get_global_rect().position.y - get_global_rect().position.y, HINT_BOTTOM - high)
