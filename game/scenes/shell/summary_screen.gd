class_name SummaryScreen
extends Control
## ui-shell "Run summary", grown by endings-progression: the run's totals (islands reached, days,
## length, companions, texts) and one row per player with the fate, the cause of death and a Cuban
## one-liner, like the end-of-run cards of DCSS and Brogue CE. Solo and a co-op host get "Otra vez"
## beside "Volver al inicio"; a co-op client gets only "Volver al inicio" and a note that it waits
## for the host (endings-progression "Rematch from a co-op summary"), and a client whose host left
## sees that note instead.
## menu-clarity: the heading follows this peer's own fate ("Llegaste" or "Fin del viaje"), empty
## totals hide, the list's inset fits its rows, and for 0.8 s after it shows no press of any device
## reaches its buttons, so a button still held from the run cannot skip it (design D3-D5).
## la-travesia: under the players' rows the list shows this peer's libreta ("La libreta": a header
## and a line per island reached, unfinished after a death). After a landing this peer lived
## through, the landing card (LibretaEnding) plays first over the hidden panel; when it ends the
## panel shows under the heading "Llegaste: noventa millas" and the 0.8 s gate starts then.
## las-estampas: the card is handed the ending's picture (EndingPicture, built here from this peer's
## own summary) and draws it behind the scene's pages.

## el-premio-en-la-mano: the list reads from this peer's player outwards: their own row, "Lo que ganaste"
## (a PrizeRow for each thing the run won, shown one after another with a chime), "Para el próximo viaje",
## the other players' rows and the libreta. A run that won nothing has no "Lo que ganaste".
## lo-ganado: "Para el próximo viaje" says what the next run is like: the points while they buy something,
## the skills this run raised, the level, and the closest thing left to win. "Recuerdos" opens that page
## over the summary, so the points are spent before "Otra vez". Up and down scroll the list.
## en-que-paro: every total has its picture and they stand in one row while they fit, a line runs beside each
## heading, a picture stands before each line about the next run, and the libreta's pages read as a list, the
## day and the mile on the left. The window never leaves the screen: the list gives way first.
## siempre-a-la-vista: the closest thing left to win stands on a plate of its own over the buttons, whatever the list
## holds. A press while the prizes still come out shows them all, and the buttons wait again. A button that leads
## to something new has a badge.
## antes-de-zarpar: it opens with what the next run sets out with, the oficio and the keepsakes. A lone
## player's "Otra vez" passes no lobby, so "Tu oficio" and "Tu pinta" open those windows here.
## cada-cosa-a-su-hora: it tells one thing at a time, once the fade has cleared: a death's bells ring out, a record is
## cheered, what was won comes out row by row, and when all of it is `told` MenuSounds plays the level and the tune.
## a-tono: the ending's theme and the falling tune of a lost run are two bands, so the theme waits for the tune to end, and
## the tune for whatever band is still on its way out. A scene left before its tune leaves it for the end of the telling.

signal home_requested
signal restart_requested
## la-balsa-con-nombre: the player changed on the Recuerdos page what their raft is called or what they fly on it.
signal raft_changed

const HOST_LEFT_NOTE: String = "Quien hospeda cerró la partida."
## aunque-se-caiga: the notes and the heading of a run that may go on without this peer's player.
const CUT_NOTE: String = "Si fue tu conexión, entra ya. Si se le cerró el juego a quien hospeda, cuando lo abra empiezas en la orilla."
## a-las-claras: the same when the host left it for later.
const SAVED_NOTE: String = "Cuando quien hospeda reabra el viaje, empiezas en la orilla, y lo que hiciste en la última isla no vuelve."
## The same for whoever had died (el-que-vuelve).
const SAVED_NOTE_DEAD: String = "Cuando quien hospeda reabra el viaje, puedes entrar a mirar."
const CUT_NOTE_DEAD: String = "Si el viaje sigue, puedes entrar a mirar."
const LEFT_NOTE: String = "El viaje sigue sin ti. Si te arrepientes, entra otra vez."
## irse-tambien-cuenta: the same for the last one alive, whose place is kept for as long as their body waits.
const LEFT_LAST_NOTE: String = "Sin ti no queda nadie en pie. Si te arrepientes, apúrate."
const CUT_HEADING: String = "Se cayó la conexión"
## irse-tambien-cuenta: the headings of a run its player left on their feet, and of one given up.
const LEFT_HEADING: String = "Hasta aquí por hoy"
const GIVEN_UP_HEADING: String = "Aquí lo dejaste"
## se-acabo-pa-todos: the heading and the note of a run whose host gave it up.
const CALLED_OFF_HEADING: String = "Hasta aquí llegó el viaje"
const CALLED_OFF_NOTE: String = "Quien hospeda lo dio por terminado. Lo que ganaste es tuyo."
## A co-op client's note: only the host can start again. The same words as the client's lobby.
const WAITING_NOTE: String = "Esperando a quien hospeda…"
## al-bote: the host opened another run while a client was still on its summary: it stays up, says so and has
## the way there.
const BOAT_NOTE: String = "Ya se está armando otro viaje. Mira lo tuyo, pero no te duermas: sale cuando diga quien hospeda."
const BOAT_TEXT: String = "Al bote"
## de-una-pantalla-a-otra: what moves the focus along the row of buttons, or the list.
const DIRECTIONS: Array[StringName] = [&"ui_left", &"ui_right", &"ui_up", &"ui_down", &"ui_focus_next", &"ui_focus_prev"]
## The heading for a player who left by a route alive, and for one who did not.
const ARRIVED_HEADING: String = "Llegaste"
const ENDED_HEADING: String = "Fin del viaje"
## el-estrecho: the heading of a run that ended `devuelto`.
const RETURNED_HEADING: String = "{Devuelto|Devuelta}"
## los-que-se-quedan: the heading of a run whose party stayed with the family.
const STAYED_HEADING: String = "Se quedaron"
## The heading of a win: this peer's player landed at the end of the journey.
const LANDED_HEADING: String = "Llegaste: noventa millas"
const LIBRETA_HEADING: String = "La libreta"
const LIBRETA_BOX: StringName = &"LibretaBox"
## el-premio-en-la-mano: what the run won, a PrizeRow each.
const PRIZES_BOX: StringName = &"PrizesBox"
const PRIZES_HEADING: String = "Lo que ganaste"
## Seconds before the first prize shows, and between one and the next.
const PRIZE_FIRST_S: float = 0.5
const PRIZE_EVERY_S: float = 0.35
## cada-cosa-a-su-hora: seconds the bells of a death ring, and from a record's cheer to the first prize.
const BELLS_S: float = 2.4
const AFTER_CHEER_S: float = 0.6
## el-ambiente: the tune a lost run falls with.
const LOST_TUNE: StringName = &"lost_tune"
const LANDING_TUNE: StringName = &"landing_tune"
## la-experiencia: what the next run is like: the points, the skills, the world's level.
const EXPERIENCIA_BOX: StringName = &"ExperienciaBox"
const EXPERIENCIA_HEADING: String = "Para el próximo viaje"
## que-viaje-es: in place of all of it, for a run that does not count.
## la-clave (ui-shell "The words to give a friend").
const CLAVE_LINE: String = "La clave de este viaje: %s"
const NOT_COUNTED: String = "Este viaje no suma. Pero lo bailao no te lo quita nadie."
const EXPERIENCIA_UP: String = "Ayuda del mar: %d (antes %d). %s"
## una-meta-a-tu-alcance: a landing's, for a player who had died before the party landed.
const EXPERIENCIA_DOWN_WITHOUT: String = "Ayuda del mar: %d (antes %d). Tu gente llegó, y el mar se picó: eso es respeto."
## una-meta-a-tu-alcance: a client's level is for the runs it hosts or plays alone.
const EXPERIENCIA_GUEST: String = "Esa ayuda es pa' tus viajes: en bote ajeno vale la de quien lo puso."
const EXPERIENCIA_SAME: String = "Ayuda del mar: %d. %s"
## antes-de-zarpar: the oficio and the keepsakes the next run sets out with.
const SETS_OUT_AS: String = "Sales de %s."
const SETS_OUT_WITH: String = "En tu bulto: %s."
## algo-que-querer: the oficio the next run plays has never landed, and another one has.
const NEVER_LANDED: String = "Ese todavía no ha visto la Yuma."
const OFICIO_SCENE: String = "res://scenes/shell/oficio_screen.tscn"
const PINTA_SCENE: String = "res://scenes/shell/pinta_screen.tscn"
## la-herencia: the skills the next run starts with, when this one raised any.
const CARRIED: String = "De lo aprendido, te llevas: %s."
## los-puntos: what this run banked and what there is. cada-cosa-su-nombre: and that no more fit.
const POINTS: String = "Puntos: +%d (tienes %d)."
const POINTS_UP_FULL: String = "Puntos: +%d (tienes %d y no caben más)."
const POINTS_FULL: String = "Puntos: tienes %d y no caben más."
const POINTS_HAVE: String = "Puntos: tienes %d."
## el-premio-en-la-mano: after spending some on the page.
const POINTS_LEFT: String = "Puntos: te quedan %d."
## What they are for. la-balsa-con-nombre: with every boost bought and nothing for the raft yet, a name for it, by
## its own words when the bank pays for one.
const POINTS_SPEND: String = "Gástalos en Recuerdos."
const POINTS_SAVE: String = "Ve juntando: en Recuerdos lo más barato vale %d."
const POINTS_RAFT_NAME: String = "Te alcanza pa' ponerle a la balsa «%s», en Recuerdos."
## a-las-claras: the names stay in Spanish, so English says what they mean, as the raft's own page does.
const POINTS_RAFT_NAME_GLOSS: String = "Te alcanza pa' ponerle a la balsa «%s» (%s), en Recuerdos."
const POINTS_RAFT: String = "Ya compraste todo lo que ayuda. Ve juntando: los puntos también sirven pa' ponerle nombre a la balsa, en Recuerdos."
## guardado-entero: the profile could not be written.
const UNSAVED: String = "No se pudo guardar lo de este viaje: mira si queda espacio en el disco."
const SCROLL_STEP_PX: int = 32
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
## el-premio-en-la-mano: the kinds of creature seen first in this run, after the album's total.
const ALBUM_NEW: String = " (+%d)"
const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
## No press reaches the buttons for this long after the summary shows.
const ACCEPT_DELAY_S: float = 0.8
## The list's inset grows with its rows up to this height, then scrolls.
const INSET_CAP_PX: float = 200.0
## con-el-dedo-al-final: the page in large letters (a phone's, or a computer's with "Grande") gives the list
## all the room there is, and it needs no more than this.
var inset_cap_px: float = INSET_CAP_PX
## siempre-a-la-vista: the most a row of the goal takes; in large letters it stands beside the foot's buttons and has less.
const GOAL_PX: float = 520.0
var goal_px: float = GOAL_PX
## a-las-claras: how many rows it may have, and in large letters.
const GOAL_ROWS: int = 2
const GOAL_ROWS_LARGE: int = 3
## en-que-paro: what is left between the window and the screen's edge, above and below.
const EDGE_PX: float = 6.0
const ART: SummaryArt = preload(SummaryArt.STANDARD_PATH)

## The RunSummary on show, or null before show_summary.
var summary: RunSummary
## Seconds now; the shell hands over its own clock, tests a fake one.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0
## de-una-pantalla-a-otra: whether the shell's fade still hides this screen: no button takes a press and
## the landing card does not begin to read meanwhile. And the page the shell turns between that card and
## the totals. Neither for a summary with no shell.
var in_the_dark: Callable = Callable()
var turn_page: Callable = Callable()
## When the summary showed, on `clock`.
var shown_at_s: float = 0.0
# cada-cosa-a-su-hora: seconds that something else still has the ear: the bells, the cheer just heard, the button that
# brought the list back, or the tune that fell over a scene.
var _ear_taken_s: float = 0.0
## A press brought the rest of what was won out at once.
var hurried: bool = false
# Seconds until the tune of the run's scene, 0 with none to come.
var _scene_tune_in_s: float = 0.0
# a-tono: the ending's theme waits for the falling tune of a lost run, over its scene or the one MenuSounds closes the
# telling with; and the seconds until that is over, INF while it has not begun.
var _theme_waits: bool = false
var _theme_in_s: float = INF
# a-tono: a press brought the rows out while the tune of their scene still sounds: seven seconds is long to wait for them.
var _over_the_tune: bool = false
## lo-ganado: the profile the run was counted in, for the Recuerdos page; null hides the button.
var perfil: Perfil = null:
	set(value):
		perfil = value
		if is_node_ready():
			_show_doors()
			_refill_experiencia()
## The Recuerdos page while it is open over the summary, else null.
var recuerdos: RecuerdosScreen = null
## antes-de-zarpar: a lone player's settings, for "Tu oficio" and "Tu pinta"; null hides both (a party
## picks them in its lobby).
var settings: GameSettings = null:
	set(value):
		settings = value
		if is_node_ready():
			_show_doors()
			_refill_experiencia()
## The oficio or look window while it is open over the summary, else null.
var window: Control = null
## la-clave: writes to the clipboard. Tests replace it.
var copy: Callable = DisplayServer.clipboard_set
## The landing card while it plays, else null.
var ending: LibretaEnding
## hasta-donde-llegaste: how far the run got of the 90 miles, under the heading.
var strip: JourneyStrip = JourneyStrip.new()
# el-premio-en-la-mano: the prizes on show, how many have shown, and the seconds to the next.
var _prizes: Array[PrizeRow] = []
var _prizes_shown: int = 0
var _prize_left_s: float = 0.0
# una-meta-a-tu-alcance: this peer's own player died, whatever became of the party.
var _died: bool = false
# las-estampas-guardadas: this player's look, for the pictures on the Finales page.
var _pinta: String = ""
# siempre-a-la-vista: what is left of the delay since the shell's fade cleared.
var _dark_left_s: float = 0.0
# Whether every direction has been let go since a press counts: what was held from before is dropped.
var _let_go: bool = false
# siempre-a-la-vista: the oficio and look windows have been opened from here, so their buttons tell nothing new.
var _seen_oficio: bool = false
var _seen_pinta: bool = false
var _slot: int = 0

@onready var panel: PanelContainer = $Panel
@onready var heading: Label = %Heading
@onready var extras: HBoxContainer = %ExtrasRow
## con-ojos-frescos: the paper the list is on; the list scrolls inside its edge, never over it.
@onready var inset: PanelContainer = %Inset
@onready var scroll: ScrollContainer = %Scroll
@onready var islands: Label = %Islands
@onready var days: Label = %Days
@onready var run_length: Label = %Length
@onready var companions: Label = %Companions
@onready var texts: Label = %Texts
## el-album: "Álbum: 5 de 13" beside the other totals.
@onready var album: Label = %Album
@onready var note: Label = %Note
@onready var restart_button: Button = %Restart
@onready var copy_button: Button = %CopyClave
@onready var clave_line: Label = %ClaveLine
@onready var home_button: Button = %Home
@onready var recuerdos_button: Button = %Recuerdos
@onready var oficio_button: Button = %Oficio
@onready var pinta_button: Button = %Pinta
@onready var _rows: VBoxContainer = %Rows
@onready var goal_plate: PanelContainer = %GoalPlate
@onready var goal: Label = %Goal


## "m:ss" for a run length in seconds (never negative).
static func format_length(seconds: float) -> String:
	var total: int = maxi(0, floori(seconds))
	return "%d:%02d" % [floori(total / 60.0), total % 60]


## "ninguno" until companions exist, else how many were saved and lost.
static func format_companions(saved: int, lost: int) -> String:
	if saved == 0 and lost == 0:
		return Habla.t("ninguno")
	return Habla.t("%d a salvo, %d sin llegar") % [saved, lost]


## "ninguno" until found texts exist, else how many.
static func format_texts(found: int) -> String:
	return Habla.t("ninguno") if found <= 0 else str(found)


func _ready() -> void:
	(heading.get_parent().get_node(^"Rule") as Control).add_sibling(strip)
	strip.visible = false
	strip.cheered.connect(func() -> void: _ear_taken_s = AFTER_CHEER_S)
	var totals: Dictionary[StringName, Label] = {
		&"islands": islands, &"days": days, &"time": run_length, &"company": companions, &"texts": texts, &"album": album,
	}
	for mark: StringName in totals:
		(totals[mark].get_parent().get_node(^"Mark") as TextureRect).texture = ART.marks[mark]
	(%Flag as TextureRect).texture = ART.marks[&"next"]
	home_button.pressed.connect(_on_home)
	restart_button.pressed.connect(_on_restart)
	copy_button.pressed.connect(copy_clave)
	ReadOn.hold(scroll, _reads_on)
	recuerdos_button.pressed.connect(open_recuerdos)
	oficio_button.pressed.connect(open_oficio)
	pinta_button.pressed.connect(open_pinta)
	_show_doors()
	shown_at_s = clock.call()
	_hold_buttons(true)
	home_button.grab_focus()


# los-menus-en-grande: whether a direction that is held goes on down the list: from any button of the one row, and not
# from the doors where they stand one over another (FingerMenus), nor with a push that began before there was
# anything to see.
func _reads_on() -> bool:
	if not _let_go or recuerdos != null or window != null or ending != null:
		return false
	var row: Array[Button] = [restart_button, home_button, copy_button]
	if recuerdos_button.get_parent() == restart_button.get_parent():
		row.append_array([recuerdos_button, oficio_button, pinta_button])
	return scroll.has_focus() or row.any(func(button: Button) -> bool: return button.has_focus())


## la-clave: puts the message with this run's words where the player can paste it.
func copy_clave() -> void:
	if summary == null or summary.number == 0:
		return
	copy.call(ShareText.clave(summary.number))
	copy_button.text = PauseMenu.COPIED_CLAVE_TEXT


## Whether the buttons take presses yet (ACCEPT_DELAY_S after the summary showed).
func accepts_presses() -> bool:
	return ending == null and clock.call() - shown_at_s >= ACCEPT_DELAY_S and not (in_the_dark.is_valid() and in_the_dark.call())


## de-una-pantalla-a-otra: the game is still in view and the dark closes on it: nothing of this screen shows before
## `seen` is emitted, and the time before it takes a press begins there.
func stay_unseen(seen: Signal) -> void:
	modulate.a = 0.0
	seen.connect(_on_seen, CONNECT_ONE_SHOT)


func _on_seen() -> void:
	modulate.a = 1.0
	shown_at_s = clock.call()


# de-una-pantalla-a-otra: on a page it is seen from the moment it begins to come up.
func _is_unseen() -> bool:
	if in_the_dark.is_valid():
		return in_the_dark.call()
	return ScreenFade.hides(self)


func _process(delta: float) -> void:
	# siempre-a-la-vista: under a fade there is nothing to see yet, and the delay is still whole.
	if _prizes_shown < _prizes.size() or _dark_left_s > 0.0:
		_dark_left_s = ACCEPT_DELAY_S if _is_unseen() else _dark_left_s - delta
	_let_go = _takes_directions() and (_let_go or not DIRECTIONS.any(Input.is_action_pressed.bind(false)))
	step_prizes(EarClock.s(delta))
	if _scene_tune_in_s > 0.0:
		_scene_tune_in_s -= EarClock.s(delta)
		if _scene_tune_in_s <= 0.0:
			_play_scene_tune()
	if _theme_waits:
		_theme_in_s -= EarClock.s(delta)
		if _theme_in_s <= 0.0:
			_start_theme()
	if home_button.mouse_filter == Control.MOUSE_FILTER_IGNORE and accepts_presses():
		_hold_buttons(false)
	# Wrapped one-liners know their height only once laid out at the inset's width.
	_fit_inset()


func _takes_directions() -> bool:
	return accepts_presses() and _dark_left_s <= 0.0


# An accept press or release during the gate is dropped here, before the focused button sees it,
# so nothing is kept for later. siempre-a-la-vista: past the delay, one made while prizes are still coming brings
# them all out and starts the delay again. The wheel always reaches the list, and so does a press on it: a finger
# drags it, and there is nothing in it to press.
func _input(event: InputEvent) -> void:
	if not is_inside_tree():
		return
	var turn: bool = DIRECTIONS.any(func(action: StringName) -> bool: return event.is_action(action))
	if turn and event.is_echo() and not _let_go:
		get_viewport().set_input_as_handled()
		return
	var waits: bool = not _takes_directions()
	if not waits and (_prizes_shown >= _prizes.size() or not panel.is_visible_in_tree()):
		return
	var click := event as InputEventMouseButton
	if click != null and click.button_index not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		return
	# de-una-pantalla-a-otra: whoever dies walking still pushes the stick: that moves nothing nobody can see.
	if click == null and not (waits and turn) and not event.is_action(&"ui_accept"):
		return
	var drags: bool = click != null and panel.is_visible_in_tree() and scroll.get_global_rect().has_point(click.position)
	if not drags:
		get_viewport().set_input_as_handled()
	if not waits and event.is_pressed() and not event.is_echo():
		show_all_prizes()


# a-tono: whoever leaves takes the run's tune along: what comes next has music of its own.
func _exit_tree() -> void:
	AudioManager.let_go_sfx(LOST_TUNE)
	AudioManager.let_go_sfx(LANDING_TUNE)


func _on_home() -> void:
	if accepts_presses():
		home_requested.emit()


func _on_restart() -> void:
	if accepts_presses():
		restart_requested.emit()


## lo-ganado: opens the Recuerdos page over the summary, on the run's own profile; Volver and Esc come
## back to it.
func open_recuerdos() -> void:
	if not accepts_presses() or perfil == null or recuerdos != null or window != null:
		return
	_cover_list()
	recuerdos = RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	add_child(recuerdos)
	recuerdos.back_requested.connect(_close_recuerdos)
	recuerdos.raft_changed.connect(raft_changed.emit)
	recuerdos.pinta = _pinta
	recuerdos.slot = _slot
	recuerdos.show_profile(perfil)


func _close_recuerdos() -> void:
	if recuerdos == null:
		return
	recuerdos.queue_free()
	recuerdos = null
	_uncover_list()
	if summary != null:
		summary.count_points_left(perfil)
	_retell_keepsakes()
	_show_doors()
	_refill_experiencia()
	recuerdos_button.grab_focus()


## antes-de-zarpar: opens the oficio window over the summary, on the oficio this run opened when there is
## one, else on the one the page has just named (algo-que-querer). A pick is for the next run, and leaves "Otra vez" focused.
func open_oficio() -> void:
	if not accepts_presses() or settings == null or recuerdos != null or window != null:
		return
	_seen_oficio = true
	var screen := (load(OFICIO_SCENE) as PackedScene).instantiate() as OficioScreen
	screen.heading_text = OficioScreen.START_HEADING
	var other: BackgroundData = other_oficio()
	if other != null:
		screen.open_on = other.id
	for prize: RunPrize in summary.prizes if summary != null else [] as Array[RunPrize]:
		if prize.kind == RunPrize.Kind.OFICIO:
			screen.open_on = prize.id
	_open_window(screen)
	var picked: Array[bool] = [false]
	screen.picked.connect(func(_id: StringName) -> void: picked[0] = true)
	screen.closed.connect(func() -> void: _close_window(restart_button if picked[0] else oficio_button))
	screen.ask(settings)


## antes-de-zarpar: opens the look window over the summary.
func open_pinta() -> void:
	if not accepts_presses() or settings == null or recuerdos != null or window != null:
		return
	_seen_pinta = true
	var screen := (load(PINTA_SCENE) as PackedScene).instantiate() as PintaScreen
	_open_window(screen)
	# mijo-y-mija: the words go with the look at once; the ended run's own body is still the old one.
	screen.changed.connect(func(pinta: String) -> void:
		_pinta = pinta
		Habla.woman = Pinta.is_woman(pinta, _slot))
	screen.closed.connect(_close_window.bind(pinta_button))
	screen.ask(settings)


func _open_window(screen: Control) -> void:
	window = screen
	_cover_list()
	add_child(screen)


func _close_window(focused: Button) -> void:
	if window == null:
		return
	window.queue_free()
	window = null
	_uncover_list()
	_show_doors()
	_refill_experiencia()
	focused.grab_focus()


# cada-cosa-a-su-hora: a page or a window comes over the list. What has a row there waits; the tune of a lost run does
# not, for whoever opens a page has gone on, and it would answer the button that closes it.
func _cover_list() -> void:
	panel.visible = false
	_wait_no_more()


# The button that brings the list back is heard alone, and what was held back comes after it.
func _uncover_list() -> void:
	panel.visible = true
	_ear_taken_s = maxf(_ear_taken_s, PRIZE_FIRST_S)
	strip.ringing_s = maxf(strip.ringing_s, _ear_taken_s)


# The buttons that open a page need what the page is about. siempre-a-la-vista: one with something new behind it
# has the badge: what was won and not looked at, points that buy something, an oficio or a look this run opened.
func _show_doors() -> void:
	recuerdos_button.visible = perfil != null
	oficio_button.visible = settings != null
	pinta_button.visible = settings != null
	NewBadge.show_on(recuerdos_button, perfil != null and (not perfil.unseen.is_empty() or Puntos.can_spend(perfil)))
	NewBadge.show_on(oficio_button, not _seen_oficio and _won(RunPrize.Kind.OFICIO))
	NewBadge.show_on(pinta_button, not _seen_pinta and _won(RunPrize.Kind.LOOK))


func _won(kind: RunPrize.Kind) -> bool:
	return summary != null and summary.prizes.any(func(prize: RunPrize) -> bool: return prize.kind == kind)


# el-premio-en-la-mano: whether a keepsake just won comes along, again: the player may have taken it out of the
# bag on its page, or put it in.
func _retell_keepsakes() -> void:
	for row: PrizeRow in _prizes:
		var keepsake: KeepsakeData = Recuerdos.data(row.prize.id) if row.prize.kind == RunPrize.Kind.KEEPSAKE else null
		if keepsake != null:
			row.prize.use = RunPrize.keepsake(keepsake, perfil.chosen().has(keepsake.id)).use
			row.use.text = row.prize.use


# "Para el próximo viaje" again, after something it says changed.
func _refill_experiencia() -> void:
	var box: Node = _rows.get_node_or_null(NodePath(EXPERIENCIA_BOX))
	if box == null or summary == null:
		return
	for child: Node in box.get_children():
		if child.has_meta(&"experiencia_row"):
			box.remove_child(child)
			child.queue_free()
	_fill_experiencia(box, summary)


# The buttons stand in one row, so up and down are free to scroll the list.
func _unhandled_input(event: InputEvent) -> void:
	if recuerdos != null or window != null or ending != null:
		return
	if ReadOn.takes(event):
		scroll.scroll_vertical += ReadOn.way_of(event) * SCROLL_STEP_PX
	elif TouchNames.on and event.is_action_pressed(&"ui_cancel"):
		# con-los-dedos: a phone's back goes on to the title. siempre-a-la-vista: like any press, not in the dark, and
		# the first one with prizes still to come shows them.
		if _dark_left_s <= 0.0 and accepts_presses():
			if _prizes_shown < _prizes.size():
				show_all_prizes()
			else:
				_on_home()
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


# The pointer passes through the buttons during the gate; the focus stays where it is.
func _hold_buttons(held: bool) -> void:
	var filter: Control.MouseFilter = Control.MOUSE_FILTER_IGNORE if held else Control.MOUSE_FILTER_STOP
	for button: Button in [home_button, restart_button, copy_button, recuerdos_button, oficio_button, pinta_button]:
		button.mouse_filter = filter


## Shows `shown`: the heading for `local_peer`'s own fate, the totals, a row per entry, and "Otra
## vez" (focused) when `restart_text` is not empty, else only "Volver al inicio". The gate starts.
func show_summary(shown: RunSummary, restart_text: String = "", local_peer: int = 1) -> void:
	summary = shown
	shown_at_s = clock.call()
	# Until the first frame has looked for a fade.
	_dark_left_s = 0.001
	_died = _is_dead(shown, local_peer)
	# el-ambiente: a run's end has its tune, bright for a landing, falling for a lost run. cada-cosa-a-su-hora: a lost
	# run's comes last of all (`falls`, MenuSounds), or over its scene when it has one, once the ram has died away.
	# a-tono: with the effects' volume at nothing there is no falling tune, and nothing waits for one.
	_scene_tune_in_s = 0.0
	hurried = false
	_over_the_tune = false
	_theme_waits = _falls(shown) and _tune_length_s() > 0.0
	_theme_in_s = INF
	if shown.ending or shown.stayed:
		# A friend's death may have ended the same run: no feast over their bells.
		_scene_tune_in_s = shown.bells_s
		if shown.bells_s <= 0.0:
			_play_scene_tune()
	elif shown.plays_ending() and _theme_waits:
		_scene_tune_in_s = BELLS_S
	_ear_taken_s = shown.bells_s
	# la-musica: then the ending's theme, which fades in under a bright tune, or after a falling one (a-tono), and stays
	# until a menu.
	if not _theme_waits:
		_start_theme()
	_hold_buttons(true)
	_pinta = String(shown.looks.get(local_peer, {}).get("pinta", ""))
	_slot = int(shown.looks.get(local_peer, {}).get("slot", 0))
	heading.text = Habla.t(LANDED_HEADING if shown.ending else heading_for(shown, local_peer))
	strip.show_run(shown)
	strip.ringing_s = _ear_taken_s
	islands.text = Habla.t("Islas: %d") % shown.islands_reached
	days.text = Habla.t("Días: %d") % shown.days
	run_length.text = format_length(shown.length_s)
	companions.text = Habla.t("Compañeros: %s") % format_companions(shown.companions_saved, shown.companions_lost)
	texts.text = Habla.t("Textos: %s") % format_texts(shown.texts_found)
	# endings-progression "Run summary totals": each shows only once there is something to count.
	clave_line.visible = shown.number != 0
	clave_line.text = Habla.t(CLAVE_LINE) % Clave.words_of(shown.number) if shown.number != 0 else ""
	copy_button.visible = clave_line.visible
	copy_button.text = PauseMenu.COPY_CLAVE_TEXT
	companions.visible = shown.companions_saved > 0 or shown.companions_lost > 0
	texts.visible = shown.texts_found > 0
	_show_album(shown)
	extras.visible = companions.visible or texts.visible or album.visible
	for total: Label in [companions, texts, album]:
		(total.get_parent() as Control).visible = total.visible
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	var tipped: Dictionary[StringName, bool] = {}
	for entry: Dictionary in shown.entries:
		if is_own(entry, local_peer):
			_show_entry(entry, tipped, true)
	_show_prizes(shown)
	_show_experiencia(shown)
	for entry: Dictionary in shown.entries:
		if not is_own(entry, local_peer):
			_show_entry(entry, tipped, false)
	_show_libreta(shown)
	_show_goal(shown.closest, shown.closest_full)
	_show_doors()
	restart_button.visible = not restart_text.is_empty()
	restart_button.text = restart_text
	_first_button().grab_focus()
	_fit_inset()
	# el-estrecho: a `devuelto` run is no landing, but its scene still plays on the card (a player dead
	# at a landing still sees none).
	# los-que-se-quedan: so does the scene of a party that stayed.
	if shown.plays_ending():
		_play_ending(shown)


## Whether `entry` is `local_peer`'s own player.
static func is_own(entry: Dictionary, local_peer: int) -> bool:
	return local_peer != 0 and entry.get("peer", 0) == local_peer


# The row of `entry`. The tip for a cause is said once (`tipped`: the causes said): this peer's own row is
# the first shown, so it has theirs.
func _show_entry(entry: Dictionary, tipped: Dictionary[StringName, bool], own: bool) -> void:
	var made := SummaryRow.new()
	_rows.add_child(made)
	made.show_entry(entry, summary.looks.get(entry.get("peer", 0), {}), own)
	var cause: StringName = entry.get("cause", &"")
	if tipped.has(cause):
		made.set_tip("")
	tipped[cause] = true


# el-premio-en-la-mano: "Lo que ganaste" and a row per prize, hidden until its turn. Nothing for a run
# that won nothing.
func _show_prizes(shown: RunSummary) -> void:
	_prizes.clear()
	_prizes_shown = 0
	_prize_left_s = PRIZE_FIRST_S
	if shown.prizes.is_empty():
		return
	var box := VBoxContainer.new()
	box.name = PRIZES_BOX
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override(&"separation", 3)
	_rows.add_child(box)
	box.add_child(_heading(PRIZES_HEADING))
	for prize: RunPrize in shown.prizes:
		var row := PrizeRow.new(prize)
		row.modulate.a = 0.0
		_prizes.append(row)
		box.add_child(row)


## The prizes on show, top to bottom: "Recuerdo nuevo: Nudo del pescador. La balsa..."
func prize_lines() -> Array[String]:
	var found: Array[String] = []
	for row: PrizeRow in _prizes:
		found.append(row.title.text + " " + row.use.text)
	return found


## The prizes come out one after another while the summary can be seen; all at once under "Reducir
## destellos". cada-cosa-a-su-hora: after the bells and the cheer of a record. MenuSounds is heard with each.
## Tests step it by hand.
func step_prizes(delta: float) -> void:
	_ear_taken_s = maxf(_ear_taken_s - delta, 0.0)
	if (_prizes_shown >= _prizes.size() and _prize_left_s <= 0.0) or not _in_sight():
		return
	_prize_left_s -= delta
	if _ear_taken_s > 0.0 or strip.is_cheer_due():
		# The first one's own wait passes meanwhile.
		_prize_left_s = maxf(_prize_left_s, 0.0)
		return
	while _prizes_shown < _prizes.size() and (_prize_left_s <= 0.0 or HurtCues.reduce_flashes):
		_prizes[_prizes_shown].modulate.a = 1.0
		_prizes_shown += 1
		_prize_left_s += PRIZE_EVERY_S


## siempre-a-la-vista: every prize out at once, and the buttons wait ACCEPT_DELAY_S again. cada-cosa-a-su-hora: the level
## and the tune still wait for the bells and the cheer. a-tono: MenuSounds strums what came out in one look.
func show_all_prizes() -> void:
	hurried = true
	_over_the_tune = _theme_waits and _theme_in_s < INF
	for row: PrizeRow in _prizes:
		row.modulate.a = 1.0
	_prizes_shown = _prizes.size()
	shown_at_s = clock.call()


# siempre-a-la-vista: what is closest to win, on its own plate, as wide as its words; no plate with nothing to say.
# a-las-claras: `full` in its place when that fits too.
func _show_goal(brief: String, full: String = "") -> void:
	var fits: bool = not full.is_empty() and HudStyle.rows_in(goal, full, goal_px) <= (GOAL_ROWS if goal_px >= GOAL_PX else GOAL_ROWS_LARGE)
	var words: String = full if fits else brief
	goal.text = words
	# A Label counts the space after a row's last word too. A phone's letters are the large ones, and so are a
	# computer's with "Grande".
	var font: Font = goal.get_theme_font(&"font")
	var font_px: int = goal.get_theme_font_size(&"font_size")
	var space: float = HudStyle.text_px(" ", font, font_px) + 1.0
	goal.custom_minimum_size.x = HudStyle.snug_px(words, goal_px - space, font, font_px) + space
	goal_plate.visible = not words.is_empty()


## How many of the prizes have come out.
func prizes_shown() -> int:
	return _prizes_shown


## cada-cosa-a-su-hora: whether something of the run may be heard now: it can be seen, and the bells and the cheer of a
## record are over. a-tono: what a press brings out over the tune of its scene waits for neither.
func can_tell() -> bool:
	return _in_sight() and (_over_the_tune or _is_quiet())


## cada-cosa-a-su-hora: whether nothing more of the run is to come out: every prize is on show too.
func told() -> bool:
	return _in_sight() and _is_quiet() and _prizes_shown >= _prizes.size() and (_prize_left_s <= 0.0 or HurtCues.reduce_flashes)


func _is_quiet() -> bool:
	return _ear_taken_s <= 0.0 and not strip.is_cheer_due()


## cada-cosa-a-su-hora: whether the run on show is still to close on the falling tune (MenuSounds). a-tono: not once the
## theme plays, nor once the tune was heard over its scene.
func falls() -> bool:
	return _theme_waits and _theme_in_s == INF


## a-tono: whether that tune waits for a band on its way out: the title's, behind the window that told a guest that the line
## dropped, or the music of the run that a dead guest has just left. After a death that ended the run the bells outlast it.
func holds_tune() -> bool:
	return falls() and AudioManager.music_goes_out()


# A lost run. A line that dropped is no loss for whoever was alive: their run may go on.
func _falls(shown: RunSummary) -> bool:
	return not shown.ending and not shown.stayed and (_died or not shown.cut)


# How long the falling tune is heard: 0 when it is not there, or when its volume is at nothing.
static func _tune_length_s() -> float:
	var tune: SoundData = AudioManager.bank.entry(LOST_TUNE) if AudioManager.bank != null else null
	if tune == null or tune.stream == null or AudioBuses.share(AudioBuses.name_of(tune.bus)) < AudioBuses.SILENT:
		return 0.0
	return tune.stream.get_length()


## a-tono: the falling tune begins now: the theme comes as it ends.
func tune_fell() -> void:
	if falls():
		_theme_in_s = _tune_length_s()


# Nothing of the telling comes out for `seconds` more, nor is the raft there before.
func _keep_quiet(seconds: float) -> void:
	_ear_taken_s = maxf(_ear_taken_s, seconds)
	strip.ringing_s = _ear_taken_s


# Whoever opens a page before the tune has fallen is done with this run: the theme comes in at once and the tune is let go,
# for a page is no place for a minute of silence, and coming back from one no time for a wake.
func _wait_no_more() -> void:
	if falls():
		_start_theme()


# Not on the way out: the next screen has its own music.
func _start_theme() -> void:
	_theme_waits = false
	if AudioManager.bank != null and not is_queued_for_deletion():
		AudioManager.set_loop_level(AudioManager.bank.ending_theme(summary.ending_id), 1.0)


func _play_scene_tune() -> void:
	if summary.ending or summary.stayed:
		AudioManager.play_sfx(LANDING_TUNE)
		return
	AudioManager.play_sfx(LOST_TUNE)
	tune_fell()
	# Should the scene be over first, what was won waits for the tune.
	_keep_quiet(_theme_in_s)


# Whether the list can be seen: no scene, page or window is over it, nor the fade of the run's end.
func _in_sight() -> bool:
	return panel.is_visible_in_tree() and not _is_unseen()


## The libreta's lines on show under the rows, top to bottom ("" lines never show).
func libreta_lines() -> Array[String]:
	var found: Array[String] = []
	for label: Label in _said(LIBRETA_BOX, &"libreta_text"):
		found.append(label.text)
	return found


# The labels that say something under the heading of `box_name`, top to bottom: the ones marked `kind`.
func _said(box_name: StringName, kind: StringName) -> Array[Label]:
	var found: Array[Label] = []
	var box := _rows.get_node_or_null(NodePath(box_name))
	if box != null:
		for child: Node in box.find_children("*", "Label", true, false):
			if child.has_meta(kind):
				found.append(child as Label)
	return found


# Under the players: "La libreta", then each page's header and line. Nothing for an empty libreta.
func _show_libreta(shown: RunSummary) -> void:
	var pages: Array[Dictionary] = shown.again + shown.libreta + shown.landing
	if pages.is_empty():
		return
	var box := VBoxContainer.new()
	box.name = LIBRETA_BOX
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override(&"separation", 3)
	_rows.add_child(box)
	box.add_child(_heading(LIBRETA_HEADING))
	var heads: Array[Label] = []
	for page: Dictionary in pages:
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 8)
		box.add_child(row)
		var head := Label.new()
		head.theme_type_variation = &"PanelQuiet"
		head.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		head.text = page.get("header", "")
		row.add_child(head)
		heads.append(head)
		var line := _libreta_label(page.get("text", ""))
		line.set_meta(&"libreta_text", true)
		row.add_child(line)
	var widest: float = 0.0
	for head: Label in heads:
		widest = maxf(widest, head.get_combined_minimum_size().x)
	for head: Label in heads:
		head.custom_minimum_size.x = widest


## la-experiencia: the line under "La experiencia", or "" when the run was not counted.
## una-meta-a-tu-alcance: with what the level eases, unless a landing has just taken some of it away.
## `died`: this peer's player did not make it to the landing.
static func experiencia_text(shown: RunSummary, died: bool = false) -> String:
	if shown.experiencia_after < 0:
		return ""
	if shown.experiencia_after < shown.experiencia_before:
		if died:
			return Habla.t(EXPERIENCIA_DOWN_WITHOUT) % [shown.experiencia_after, shown.experiencia_before]
		return Habla.t(EXPERIENCIA_UP) % [shown.experiencia_after, shown.experiencia_before, Experiencia.tuning().win_line(shown.nth_landing)]
	var line: String = Experiencia.tuning().level_line(shown.experiencia_after, Habla.locale, shown.landings)
	var text: String = Habla.t(EXPERIENCIA_SAME) % [shown.experiencia_after, line]
	if shown.experiencia_after > shown.experiencia_before:
		text = Habla.t(EXPERIENCIA_UP) % [shown.experiencia_after, shown.experiencia_before, line]
	if shown.experiencia_after > 0:
		text += " " + (Habla.t(EXPERIENCIA_GUEST) if shown.guest else RecuerdosScreen.short_easing_text(shown.experiencia_after, shown.experiencia_after == shown.experiencia_before))
	return text


## la-experiencia, los-recuerdos: the lines on show under "La experiencia", top to bottom.
func experiencia_lines() -> Array[String]:
	var found: Array[String] = []
	for label: Label in _said(EXPERIENCIA_BOX, &"experiencia_text"):
		found.append(label.text)
	return found


# la-experiencia: "Para el próximo viaje" and what is said under it.
func _show_experiencia(shown: RunSummary) -> void:
	if shown.counted and experiencia_text(shown).is_empty():
		return
	var box := VBoxContainer.new()
	box.name = EXPERIENCIA_BOX
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override(&"separation", 3)
	_rows.add_child(box)
	if shown.counted:
		box.add_child(_heading(EXPERIENCIA_HEADING))
	_fill_experiencia(box, shown)


func _fill_experiencia(box: Node, shown: RunSummary) -> void:
	# que-viaje-es: nothing goes on to the next one, so one line says it.
	if not shown.counted:
		var only := _libreta_label(Habla.t(NOT_COUNTED))
		only.set_meta(&"experiencia_row", true)
		only.set_meta(&"experiencia_text", true)
		box.add_child(only)
		return
	var lines: Array[String] = won_lines(shown, _died)
	var other: BackgroundData = other_oficio()
	var dare: String = Habla.field(other, "dare") if other != null else ""
	if not dare.is_empty():
		lines.push_front(dare)
	var sets_out: String = sets_out_with()
	if not sets_out.is_empty():
		lines.push_front(sets_out)
	(box as Control).visible = not lines.is_empty()
	for won: String in lines:
		var row := HBoxContainer.new()
		row.set_meta(&"experiencia_row", true)
		row.add_theme_constant_override(&"separation", 6)
		box.add_child(row)
		var mark := TextureRect.new()
		mark.texture = ART.marks[&"bag" if won == sets_out else &"learned" if won == dare else mark_of(won, shown)]
		mark.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(mark)
		var label := _libreta_label(won)
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		label.set_meta(&"experiencia_text", true)
		row.add_child(label)


## en-que-paro: which of SummaryArt's marks stands before `line`, one of `won_lines(shown)`; the level's is the
## sea, that gets rougher or calmer.
static func mark_of(line: String, shown: RunSummary) -> StringName:
	if line == Habla.t(UNSAVED):
		return &"unsaved"
	if not shown.carried.is_empty() and line == Habla.t(CARRIED) % shown.carried:
		return &"learned"
	if line == points_line(shown):
		return &"points"
	return &"sea"


## antes-de-zarpar: what the next run sets out with: "Sales de Pescador. En tu bulto: Foto de la familia."
## A party picks its oficio in the lobby, so there it is the bag alone. "" with neither.
func sets_out_with() -> String:
	var parts := PackedStringArray()
	if settings != null and GameState.content != null:
		var oficio := GameState.content.get_entry(OficioScreen.CONTENT_TYPE, settings.background_id) as BackgroundData
		if oficio != null:
			parts.append(Habla.t(SETS_OUT_AS) % Habla.field(oficio, "name", Pinta.is_woman(settings.pinta, _slot)))
			if Recuerdos.is_untried_oficio(oficio.id, perfil):
				parts.append(Habla.t(NEVER_LANDED))
	if perfil != null:
		var names := PackedStringArray()
		for id: StringName in perfil.chosen():
			var keepsake := Recuerdos.data(id)
			if keepsake != null:
				names.append(Habla.field(keepsake, "name"))
		if not names.is_empty():
			parts.append(Habla.t(SETS_OUT_WITH) % ", ".join(names))
	return " ".join(parts)


## algo-que-querer: an oficio this player has never landed with, for the next run; null when the one they set out
## with is such a one. A party picks its own in the lobby, so there it is another than the one they played.
func other_oficio() -> BackgroundData:
	if perfil == null:
		return null
	var playing: String = settings.background_id if settings != null else perfil.run_log[0].get("oficio", "") if not perfil.run_log.is_empty() else ""
	return Recuerdos.other_oficio(perfil, StringName(playing))


## lo-ganado: the lines under "Para el próximo viaje", top to bottom: the points, the skills raised and the level.
## The points say nothing once they buy nothing (la-balsa-con-nombre: every boost and everything for the raft).
## siempre-a-la-vista: nor does a level that was 0 and stays 0.
static func won_lines(shown: RunSummary, died: bool = false) -> Array[String]:
	var lines: Array[String] = []
	if shown.unsaved:
		lines.append(Habla.t(UNSAVED))
	var points: String = points_line(shown)
	if not points.is_empty():
		lines.append(points)
	if not shown.carried.is_empty():
		lines.append(Habla.t(CARRIED) % shown.carried)
	if shown.experiencia_before > 0 or shown.experiencia_after > 0:
		lines.append(experiencia_text(shown, died))
	return lines


## los-puntos: what the run banked, what there is and what it is for; "" when points buy nothing any more, or
## there is nothing to say of them.
static func points_line(shown: RunSummary) -> String:
	var up: Array[int] = [shown.points_earned, shown.points_banked]
	var bank: String = ""
	if not shown.points_useful:
		return ""
	if shown.points_spent:
		bank = Habla.t(POINTS_LEFT) % shown.points_banked if shown.points_banked > 0 or shown.points_open_raft else ""
	elif shown.points_earned > 0:
		bank = Habla.t(POINTS_UP_FULL if shown.points_full else POINTS) % up
	elif shown.points_full:
		bank = Habla.t(POINTS_FULL) % shown.points_banked
	elif shown.points_open_raft:
		bank = Habla.t(POINTS_HAVE) % shown.points_banked
	if bank.is_empty() or (shown.points_spent and not shown.points_open_raft):
		return bank
	if not shown.points_open_raft:
		return bank + " " + (Habla.t(POINTS_SAVE) % shown.points_short_of if shown.points_short_of > 0 else Habla.t(POINTS_SPEND))
	if shown.points_raft_name.is_empty():
		return bank + " " + Habla.t(POINTS_RAFT)
	if Habla.locale.begins_with("en") and not shown.points_raft_gloss.is_empty():
		return bank + " " + Habla.t(POINTS_RAFT_NAME_GLOSS) % [shown.points_raft_name, shown.points_raft_gloss]
	return bank + " " + Habla.t(POINTS_RAFT_NAME) % shown.points_raft_name


# A heading of the list, and a line to the list's edge.
func _heading(text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	var label := Label.new()
	label.theme_type_variation = &"PanelHeading"
	label.text = text
	row.add_child(label)
	var rule := HSeparator.new()
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(rule)
	return row


func _libreta_label(text: String, variation: StringName = &"PanelLabel") -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = text
	HudStyle.keep_rows(label)
	return label


# The landing card over the hidden panel; when it ends, the panel shows and the gate starts.
func _play_ending(shown: RunSummary) -> void:
	panel.visible = false
	ending = ENDING_SCENE.instantiate() as LibretaEnding
	ending.in_the_dark = in_the_dark
	add_child(ending)
	ending.finished.connect(_on_ending_finished)
	# las-estampas: the ending's picture behind its scene, drawn from this peer's own summary.
	var picture: EndingPicture = picture_for(shown)
	var scene_pages: int = shown.ending_pages.size() if picture != null else 0
	# el-estrecho: the ending's scene first; a landing then reads the libreta back.
	ending.known = shown.ending_known()
	if shown.ending:
		var before: Array[Dictionary] = shown.ending_pages + shown.again + shown.libreta
		ending.play(before + shown.landing, scene_pages, picture, before.size())
	else:
		ending.play(shown.ending_pages, scene_pages, picture)


## las-estampas: the picture of `shown`'s ending, built from it, or null when the ending has none or
## the run wrote no scene for it.
static func picture_for(shown: RunSummary) -> EndingPicture:
	if shown.ending_pages.is_empty():
		return null
	var art: EndingArtData = EndingArtData.of(shown.ending_id)
	if art == null:
		return null
	var made := EndingPicture.new()
	made.build(art, shown, GameState.content)
	return made


func _on_ending_finished() -> void:
	if ending == null:
		return
	if turn_page.is_valid():
		turn_page.call()
	ending.queue_free()
	ending = null
	panel.visible = true
	shown_at_s = clock.call()
	# cada-cosa-a-su-hora: a lost run's scene left before its tune has it at the end, as a run without one.
	if falls():
		_scene_tune_in_s = 0.0
	_hold_buttons(true)
	_first_button().grab_focus()


## "Llegaste" when `local_peer`'s entry is alive and left by a route, else "Fin del viaje" (also
## for a peer with no entry, such as a removed client).
static func heading_for(shown: RunSummary, local_peer: int) -> String:
	# Whoever had died may still go in again: what ends a run is not that.
	if shown.cut and (shown.goes_on() or not _is_dead(shown, local_peer)):
		match shown.cut_by:
			RunSummary.CutBy.LEAVING, RunSummary.CutBy.SAVED:
				return LEFT_HEADING
			RunSummary.CutBy.GIVING_UP:
				return GIVEN_UP_HEADING
			RunSummary.CutBy.CALLED_OFF:
				return CALLED_OFF_HEADING
		return CUT_HEADING
	# el-estrecho: a party caught on the final crossing arrived nowhere.
	if shown.ending_id == DataEnums.Ending.DEVUELTO and not _is_dead(shown, local_peer):
		return RETURNED_HEADING
	# los-que-se-quedan: the living stayed on the key; a dead player's own fate still reads below.
	if shown.ending_id == DataEnums.Ending.SE_QUEDARON and not _is_dead(shown, local_peer):
		return STAYED_HEADING
	for entry: Dictionary in shown.entries:
		if entry.get("peer", 0) == local_peer and local_peer != 0:
			return ARRIVED_HEADING if not entry.get("dead", false) and entry.has("route") else ENDED_HEADING
	return ENDED_HEADING


static func _is_dead(shown: RunSummary, local_peer: int) -> bool:
	for entry: Dictionary in shown.entries:
		if entry.get("peer", 0) == local_peer and local_peer != 0:
			return entry.get("dead", false)
	return true


# The inset is as tall as its rows, up to `inset_cap_px`; beyond that it scrolls.
func _fit_inset() -> void:
	if not is_node_ready():
		return
	# The inset's own border sits round the scroll, so the rows get its height less the border.
	var border: float = inset.get_theme_stylebox(&"panel").get_minimum_size().y
	# en-que-paro: and never so tall that the window leaves the screen.
	var others: float = panel.get_combined_minimum_size().y - inset.get_combined_minimum_size().y
	var cap: float = minf(inset_cap_px, size.y - EDGE_PX * 2.0 - others)
	# lo-que-quedaba-suelto: the tail of a "g" hangs a pixel under its row, and the list ended with the last one.
	var under: float = scroll.get_theme_stylebox(&"panel").get_minimum_size().y
	var fitted: float = minf(_rows.get_combined_minimum_size().y + under, cap - border)
	if not is_equal_approx(scroll.custom_minimum_size.y, fitted):
		scroll.custom_minimum_size.y = fitted


## A co-op client's summary: only the host can pick "Otra vez", so the note says it waits for them.
func show_waiting_for_host() -> void:
	note.text = WAITING_NOTE
	note.visible = true


# al-bote: the button in focus when the summary shows: the way on, else (a client who waits) what they won.
# Leaving the party is never one careless press away.
func _first_button() -> Button:
	if restart_button.visible:
		return restart_button
	return recuerdos_button if recuerdos_button.visible else home_button


## al-bote: a client's host has the next run's lobby open. Nothing on show closes, the landing card
## included; "Al bote" (`restart_requested`) takes this player there when they are done.
func show_boat_ready() -> void:
	note.text = BOAT_NOTE
	note.visible = true
	restart_button.text = BOAT_TEXT
	restart_button.visible = true
	if ending == null and recuerdos == null and window == null:
		restart_button.grab_focus()


## A client whose host left after the run: the summary stays, with a note and only the way home.
## aunque-se-caiga: `text` says it another way.
func show_host_left(text: String = HOST_LEFT_NOTE) -> void:
	note.text = text
	note.visible = true
	restart_button.visible = false
	home_button.grab_focus()


## The fate of each player, top to bottom.
func rows() -> Array[String]:
	var found: Array[String] = []
	for child: Node in _rows.get_children():
		if child is SummaryRow:
			found.append((child as SummaryRow).fate.text)
	return found


## Each row's one-liner ("" for a survivor).
func one_liners() -> Array[String]:
	var found: Array[String] = []
	for child: Node in _rows.get_children():
		if child is SummaryRow:
			found.append((child as SummaryRow).line.text)
	return found


## Each row's tip line ("" until something sets it).
func tips() -> Array[String]:
	var found: Array[String] = []
	for child: Node in _rows.get_children():
		if child is SummaryRow:
			found.append((child as SummaryRow).tip.text)
	return found


## The row at `index`, or null.
func row(index: int) -> SummaryRow:
	var found: Array[SummaryRow] = []
	for child: Node in _rows.get_children():
		if child is SummaryRow:
			found.append(child as SummaryRow)
	return found[index] if index >= 0 and index < found.size() else null


func _show_album(shown: RunSummary) -> void:
	album.text = Habla.t("Álbum: %d de %d") % [shown.album_seen, shown.album_total]
	if shown.album_new > 0:
		album.text += ALBUM_NEW % shown.album_new
	album.visible = shown.album_total > 0 and shown.album_seen > 0
