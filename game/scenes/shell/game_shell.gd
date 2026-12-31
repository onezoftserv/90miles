class_name GameShell
extends Node
## ui-shell "Screen flow": the main scene. It owns the settings, fits the window, shows one
## screen at a time and builds the run (island + CoopSession) in its World. Screens only ask
## (signals); the shell alone talks to NetManager. Solo goes straight to a run on the offline
## peer, with nothing waiting for another player.
##
## Hosting and joining are NetManager requests (net-platform): READY, PENDING or FAILED. The run
## is built only once the request's peer is installed (_continue, on READY at once or on `settled`
## later), never under the offline peer standing in for a pending one, so a pending joiner never
## acts as host. A join from outside the game (an invite, --connect=) starts at once from a menu
## screen and otherwise waits for the title; a lobby or a run is never interrupted.
##
## A co-op host's "Otra vez" is a rematch (coop-networking "Rematch with the same party"): the host
## frees its run, calls every connected client through its `Rematch` child and opens a new lobby on
## the same connection; each client rebuilds its run inside that call and joins again.

enum Flow {
	TITLE,
	JOIN,
	LOBBY,
	RUN,
	SUMMARY,
	SETTINGS,
	HOST_LOST,
	CREDITS,
	CONTROLS,
	RECUERDOS,
}

## de-una-pantalla-a-otra: one screen began to give way to the next on this peer (`turn_page`).
signal page_turned

## el-que-se-va-primero: said as an island begins, STOP_WAITS_S in, to whoever has played for STOP_AFTER_S.
const STOP_HERE: String = "Buen momento pa' parar, si hace falta: hasta aquí ya está guardado."
const STOP_HERE_GUEST: String = "Buen momento pa' parar, si hace falta: que guarde quien hospeda."
const STOP_AFTER_S: float = 25.0 * 60.0
const STOP_WAITS_S: float = 8.0
const STOP_SHOWS_S: float = 6.0
const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const SETTINGS_SCENE: PackedScene = preload("res://scenes/shell/settings_screen.tscn")
const CREDITS_SCENE: PackedScene = preload("res://scenes/shell/credits_screen.tscn")
const CONTROLS_SCENE: PackedScene = preload("res://scenes/shell/controls_card.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const JOIN_SCENE: PackedScene = preload("res://scenes/shell/join_screen.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const HOST_LOST_SCENE: PackedScene = preload("res://scenes/ui/host_lost_screen.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TINT_SCENE: PackedScene = preload("res://scenes/world/day_night_tint.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
## de-una-pantalla-a-otra: from a player's feet to their middle, in pixels of the world.
const MIDDLE_PX: Vector2 = Vector2(0.0, -10.0)
## A run's first morning: the clock reads 06:00, the start of dawn (docs/GAME_DESIGN.md §5).
const RUN_START_TIME_S: float = 0.0
## The title's line when hosting failed and the backend table has no line for the reason (an
## unreadable table): ENet's own wording.
## comodidad "Temblor de pantalla": the share of the shake kept, by GameSettings.Shake.
const SHAKE_SHARES: Array[float] = [1.0, 0.4, 0.0]
const HOST_FAILED: String = "No se pudo abrir el puerto %d."
## seguir-juntos: how long a host who leaves a run for later stays, at most, to tell the others.
const PUT_AWAY_S: float = 3.0
## de-una-pantalla-a-otra: what works a button or moves the focus, so nothing of it reaches a screen in the dark.
const MENU_ACTIONS: Array[StringName] = [&"ui_accept", &"ui_cancel", &"ui_up", &"ui_down", &"ui_left",
	&"ui_right", &"ui_focus_next", &"ui_focus_prev"]
## ultima-vuelta: how often the picture's fit to the window is looked at.
const FIT_EVERY_S: float = 0.5

## Where the settings live; tests point it elsewhere.
@export var settings_path: String = GameSettings.DEFAULT_PATH
## The port to host on; tests use 0 (any free port).
@export var port: int = NetPeers.DEFAULT_PORT
## con-los-dedos: this shell is inside a phone's frame (PhoneFrame), which fits the picture to the glass.
var framed: bool = false
## un-momentico: every run asked for from the title, or again from the summary, is loaded behind `load_wait`'s line: a
## phone takes seconds over it (PhoneWait), and a-oscuras-se-carga: so does an old computer. The next island is then
## built once the screen is dark. Off for a shell that is not the game itself (a test's), and with no window.
var covers_loads: bool = false
## computadora-que-no-da: what a computer that cannot draw what its screen shows is spared. A phone has its own.
var spare: ComputerThrift = ComputerThrift.new()
## Shown after the host goes away, or null.
var host_lost_screen: HostLostScreen
## me-estan-llamando: the window while the host's phone is away, or null.
var away_screen: HostLostScreen = null
var _focus_before: Variant = null
# mirando-pa-otro-lado: another window has the player's eyes and keys.
var _looks_away: bool = false
## The run's HUD, or null outside a run.
var hud: RunHud

var settings: GameSettings
var flow: Flow = Flow.TITLE
## The screen on show, or null during a run.
var screen: Control
## The run's session and island, or null outside a run.
var session: CoopSession
var island: SandbarIsland
## Tints the world view while a run is on, or null.
var tint: DayNightTint
## The island keeper: waits for the party and loads the next island (null outside a run).
var travel: IslandTravel
## Crossings still running, and the results of those that ended.
var crossings: Array[Node] = []
## hasta-donde-llegaste: the furthest mile from Cuba a crossing of this run that ended had sailed to.
var sea_mile: int = 0
var crossing_results: Array[RefCounted] = []
## Seconds, for the run's length. Tests replace it.
var clock: Callable
## Rolls the run seed the host (or solo) starts every run with. Tests replace it.
var seed_source: Callable
## la-misma-mar: 0, or a number the run bot and tests put here to play the run's islands with other seas.
var another_sea: int = 0
## que-viaje-es: the next run's `kind`, `date` and `seed` (RunKind), said by whoever starts a trip and empty
## otherwise. `_build_run` reads and empties it, and a start that never gets that far empties it too, so a kind
## never sticks to the run after.
var next_run: Dictionary = {}
## The death one-liners the summary picks from (the content's unless a test sets others).
var death_lines: DeathLines
## endings-progression "Survivor one-liners": one line set per route id.
var arrival_lines: DeathLines
## The host's rematch call, on a child named "Rematch" that outlives every run (design D2).
var rematch: RunRematch
## los-avisos: what every menu sounds like, for as long as the game runs.
var menu_sounds: MenuSounds
## travel-fade: this peer's screen fade, over the HUD and the screens. Drawing only.
var fade: ScreenFade
## en-un-dos-por-tres: the line over the picture while a kept run's island is still being made.
var load_wait: LoadWait
## contar-un-fallo: what the game's log keeps of this launch.
var trail: RunTrail
## de-una-pantalla-a-otra: a shell that is not the game itself (a test's, a bot's, a recording's) goes from
## screen to screen in one frame, so nothing it does or shows sits under a fade, unless it says so here.
var with_pages: bool = false
## el-mando-a-la-mano: the mouse's pointer is out of sight, because a gamepad plays or the mouse rests.
var pointer_hidden: bool:
	get:
		return pointer.out_of_sight
var _run_started_s: float = 0.0
# cada-cosa-a-su-hora: when somebody last died here, on `clock`: the bells ring from then on.
var _died_at_s: float = -INF
# la-pausa-larga: the kept run that is being gone on with, while its session is made.
var _going_on: Dictionary = {}
# aunque-se-vaya-la-luz: by file, when the kept run was last saved as this title first saw it, for the
# runs that may be another window's.
var _seen_at: Dictionary[String, float] = {}
# By file, the kept run (its last save) the player said may go for a new one.
var _may_go: Dictionary[String, float] = {}
var _next_look: SceneTreeTimer = null
# aunque-se-caiga, irse-tambien-cuenta: what a run left, lost or given up was worth, counted and not shown yet, with
# the id of its player (_show_cut picks the line for under it).
var _cut: RunSummary = null
var _cut_peer: int = 0
# irse-tambien-cuenta: the profile it was counted in, until its summary is left; and whether it was a lone player's, who
# can go again from there.
var _cut_perfil: Perfil = null
var _cut_alone: bool = false
# se-acabo-pa-todos: how many times this host has told its guests how it leaves the run.
var _last_words: int = 0
# The last of them was that it gives the run up, and the guests may have heard it: closing the window ends it all the same.
var _giving_up: bool = false
## Client: the host said how long the run has lasted, so `_run_started_s` follows the host's.
var _run_age_heard: bool = false
# el-mando-entero: the fullscreen and scale settings the window was last fitted to.
var _display_applied: Vector2i = Vector2i(-1, -1)
# This shell's last host or join request (pending, or ready with its peer installed), or null.
var _request: NetRequest
# el-que-se-va-primero: when this evening's play began, or the player last heard that a stop costs nothing.
var _sat_down_s: float = 0.0
# quien-toca: the game this copy was last inside of when its host left (its target's label), "" when none.
var _was_in: String = ""
# toc-toc: the target of the "Toc, toc" this copy got in by last, and until when its way back is tried.
var _way_in: NetJoinTarget = null
var _way_back_until_s: float = 0.0
# A join of this shell is under way: from the request until it fails, is cancelled, or its lobby
# or run shows.
var _joining: bool = false
# The next lobby is a rematch (the host's "Otra vez"): it says so, until the run starts or the
# player goes home (menu-clarity design D7).
var _rematch_lobby: bool = false
# los-viajes-del-grupo: the runs the group has ended with this host and the furthest mile it got to. In memory, until
# the host goes back to the title; its session tells everybody who joins the next lobby (CoopSession.group).
var _party_runs: int = 0
var _party_mile: int = 0
# tu-mejor-viaje: how many of them landed.
var _party_landings: int = 0

## The world's own 640×360 view (ui-shell "Pixel filter"); the HUD and screens are outside it.
@onready var world_view: SubViewportContainer = $WorldView
@onready var world_viewport: SubViewport = $WorldView/Viewport
@onready var _world: Node2D = $WorldView/Viewport/World
@onready var _screens: Control = $Screens/Root
@onready var _backdrop: ColorRect = $Screens/Root/Backdrop
## desde-que-abre: the mouse's pointer, drawn as the game is.
@onready var pointer: GamePointer = $Pointer


func _init() -> void:
	clock = _ticks_s
	seed_source = _roll_seed


# la-experiencia: a shell freed mid-run takes its run's level with it, so nothing after it
# (another shell, a test) starts on a level it never chose.
func _exit_tree() -> void:
	spare.end()
	get_tree().node_added.disconnect(_on_node_added)
	IslandSource.give_up()
	Habla.woman = false
	GameState.experiencia_level = 0
	InputLabels.forget()
	_close_cut()


# aunque-se-caiga: closing the window is leaving the run too. The host's own is kept as it goes, like a lone player's,
# unless its file is still another window's: nobody could go on with it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_looks_away = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_looks_away = false
	if what != NOTIFICATION_WM_CLOSE_REQUEST or not is_inside_tree() or flow != Flow.RUN or session == null:
		return
	var saving := RunSaveKeeper.of(session)
	if not session.multiplayer.is_server():
		_add_up_cut(RunSummary.CutBy.LEAVING)
	elif _giving_up or saving != null and saving.waits():
		_give_up()
	# Once the run is kept, and before the game takes it apart.
	session.hang_up.call_deferred()


func _ready() -> void:
	settings = GameSettings.load_from(settings_path)
	get_tree().node_added.connect(_on_node_added)
	# The player id is kept from the first launch on (coop-reconnect).
	if not settings.identity_stored:
		# como-un-extrano: and so is the whole screen, on one too small for a window with its bar.
		if not settings.fullscreen_stored:
			settings.fullscreen = _screen_is_small()
		settings.save()
	_come_home()
	NetManager.join_failed.connect(_on_join_failed)
	NetManager.host_failed.connect(_on_host_failed)
	NetManager.outside_join_requested.connect(_on_outside_join)
	NetManager.turned_away.connect(_on_turned_away)
	death_lines = DeathLines.from_catalog(GameState.content)
	arrival_lines = DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
	rematch = RunRematch.new()
	rematch.name = "Rematch"
	add_child(rematch)
	rematch.called.connect(_on_rematch_called)
	trail = RunTrail.attach(self)
	_look_at_the_fit()
	_hear_the_window_key()
	# los-avisos: every menu's sounds, for as long as the game runs.
	menu_sounds = MenuSounds.new()
	menu_sounds.own_look = _own_look
	add_child(menu_sounds)
	fade = FADE_SCENE.instantiate() as ScreenFade
	add_child(fade)
	fade.still_to_come = _is_island_to_come
	load_wait = LoadWait.new()
	add_child(load_wait)
	if get_tree().current_scene == self and DisplayServer.get_name() != "headless":
		covers_loads = true
	apply_display()
	apply_pixel_filter()
	apply_comfort()
	apply_speech()
	apply_own_look()
	apply_language()
	apply_volume()
	apply_keys()
	show_title()


func _input(event: InputEvent) -> void:
	# de-una-pantalla-a-otra: a press in the dark picks nothing on a menu nobody can see yet; the fade, which
	# hears it first, took it as its skip. (In a run it goes on to the game; the summary holds its own
	# buttons, and the host-lost screen stands over the fade, in plain sight.)
	if not flow in [Flow.RUN, Flow.SUMMARY, Flow.HOST_LOST] and fade != null and (fade.is_dark() or fade.pressed_in_the_dark) and _picks(event):
		get_viewport().set_input_as_handled()


# A press or a release that would work a button or move the focus.
static func _picks(event: InputEvent) -> bool:
	return event is InputEventMouseButton or MENU_ACTIONS.any(func(action: StringName) -> bool: return event.is_action(action))


func _switch_fullscreen() -> void:
	settings.fullscreen = not settings.fullscreen
	settings.save()
	apply_display()
	settings.fullscreen_switched.emit()


## Fits the window to the settings: fullscreen, or the largest (or the fixed) whole-number
## scale of 640×360 that fits the usable screen. Does nothing on the headless display server.
func apply_display() -> void:
	_display_applied = _display_wanted()
	if framed or DisplayServer.get_name() == "headless":
		return
	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		var screen := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
		_leave_window(BootWindow.whole_lines(screen), BootWindow.own_scale(screen))
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	# el-mando-entero: below 640×360 the whole-number scale has no size left and cuts the view.
	DisplayServer.window_set_min_size(DisplayFit.BASE_SIZE)
	var screen_index := DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(screen_index)
	var bar := _title_bar_px()
	var size := DisplayFit.window_size(DisplayFit.window_scale(settings.ui_scale, usable.size, bar))
	var corner := DisplayFit.window_corner(usable, size, bar)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(corner)
	_leave_window(BootWindow.window_lines(size, corner))


# abre-como-se-cerro: how the window is now, for the next time the game opens. The engine opens on the first
# screen, so a window on another one leaves nothing.
func _leave_window(lines: String, scale: int = 0) -> void:
	if settings_path != GameSettings.DEFAULT_PATH:
		return
	if DisplayServer.window_get_current_screen() == DisplayServer.get_primary_screen():
		BootWindow.keep(lines, scale)
	else:
		BootWindow.forget()


# abre-como-se-cerro: a place is counted from the corner of all the screens together. With another screen plugged in or
# gone since then it can lie on the wrong one, and the window would stay there; the engine always opens on the first.
func _come_home() -> void:
	if framed or DisplayServer.get_name() == "headless" or settings_path != GameSettings.DEFAULT_PATH:
		return
	var kept: bool = int(ProjectSettings.get_setting("display/window/size/initial_position_type", 1)) == 0
	if kept and DisplayServer.window_get_current_screen() != DisplayServer.get_primary_screen():
		DisplayServer.window_set_current_screen(DisplayServer.get_primary_screen())


func _screen_is_small() -> bool:
	if framed or DisplayServer.get_name() == "headless":
		return false
	# abre-como-se-cerro: the settings can be gone and the window's own lines not. On the whole screen it has no bar
	# to measure.
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var screen_index := DisplayServer.window_get_current_screen()
	return DisplayFit.wants_whole_screen(DisplayServer.screen_get_size(screen_index), DisplayServer.screen_get_usable_rect(screen_index).size, _title_bar_px())


# How much of the window's title bar stands over the picture.
func _title_bar_px() -> int:
	return maxi(0, DisplayServer.window_get_position().y - DisplayServer.window_get_position_with_decorations().y)


# ultima-vuelta: on a busy computer the last change of size as the whole screen opens can be lost between the
# system and the engine (seen on Linux, one start in ten): the picture stayed as small as the window was a moment
# before, with black all round it, until the player switched the window by hand.
# Looked at in a pause too: the whole screen can be switched on from the pause menu.
func _look_at_the_fit() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var look := Timer.new()
	look.name = "FitLook"
	look.process_mode = Node.PROCESS_MODE_ALWAYS
	look.ignore_time_scale = true
	look.wait_time = FIT_EVERY_S
	look.autostart = true
	look.timeout.connect(_fit_the_picture)
	add_child(look)


# la-otra-mitad: the key for the whole screen, heard in a pause too.
func _hear_the_window_key() -> void:
	var keys := WindowKeys.new()
	keys.name = "WindowKeys"
	keys.fullscreen_pressed.connect(_switch_fullscreen)
	add_child(keys)


func _fit_the_picture() -> void:
	if framed:
		return
	var real: Vector2i = DisplayServer.window_get_size()
	var fitted: Vector2i = get_window().size
	if DisplayFit.is_misfit(fitted, real):
		RunTrail.say_refitted(fitted, real)
		get_window().size = real
		# The engine forgets the least size as it takes a new one (el-mando-entero, apply_display).
		if not settings.fullscreen:
			DisplayServer.window_set_min_size(DisplayFit.BASE_SIZE)


# What of the settings sizes the window: fullscreen and the scale.
func _display_wanted() -> Vector2i:
	return Vector2i(int(settings.fullscreen), settings.ui_scale)


## Nítido: the window enlarges the whole 640×360 picture with nearest filtering. Suave: the root
## canvas is drawn at the window's resolution and the world view runs the Scale2x shader.
func apply_pixel_filter() -> void:
	world_view.material = PixelFilter.material_for(settings.pixel_filter)
	if framed:
		return
	get_window().content_scale_mode = PixelFilter.stretch_mode(settings.pixel_filter)
	get_window().oversampling = PixelFilter.font_oversampling(settings.pixel_filter)


## de-una-pantalla-a-otra: whether a run begins and ends on a fade here: the game itself always, on a computer or
## in a phone's frame; a shell that a test, a bot or a recording holds only when it is told (`with_pages`).
func turns_pages() -> bool:
	return with_pages or framed or (is_inside_tree() and get_tree().current_scene == self)


## de-una-pantalla-a-otra: the screen on show is about to give way to a run (`opens`) or a run to a screen:
## it darkens as it was, the next one already stands under it, and that one comes up. This peer's own
## picture only: nothing waits for it and nothing is sent.
func turn_page(opens: bool = false) -> void:
	if not turns_pages():
		return
	fade.cover(fade.tuning.travel_color)
	fade.opening = opens
	page_turned.emit()


func show_title() -> void:
	var title := _show(TITLE_SCENE, Flow.TITLE) as TitleScreen
	apply_own_look()
	# oficio-cierto: "Jugar a solas" asks the oficio first and keeps it in these settings.
	title.settings = settings
	title.solo_requested.connect(func() -> void:
		# la-clave: the trip the player brought words for, if they did.
		next_run = _clave_run(title.clave)
		_load(start_solo))
	title.host_requested.connect(_load.bind(start_host))
	title.join_requested.connect(show_join)
	title.recuerdos_requested.connect(show_recuerdos)
	title.settings_requested.connect(show_settings)
	title.language_changed.connect(apply_language)
	title.letters_changed.connect(_title_in_other_letters, CONNECT_DEFERRED)
	title.controls_requested.connect(show_controls)
	title.credits_requested.connect(show_credits)
	title.go_on_requested.connect(_on_go_on)
	title.go_on_group_requested.connect(_load.bind(_on_go_on_group))
	# una-meta-a-tu-alcance: the last run's closing line, for whoever comes back another day.
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	title.show_goal(perfil)
	# el-que-se-va-primero: and who has the run they left as a guest.
	var whose: Dictionary = GuestBook.whose(perfil.guest_run)
	if not whose.is_empty():
		title.tell_guest_run(whose[GuestBook.HOST], whose[GuestBook.ISLAND], not perfil.guest_run.has(GuestBook.TOLD))
		title.guest_run_told.connect(func() -> void:
			# As it is by now: the album may have been looked at meanwhile.
			var latest := Perfil.load_from(Perfil.path_beside(settings_path))
			latest.guest_run[GuestBook.TOLD] = true
			latest.save())
	title.run_let_go.connect(func(party: bool, at: float) -> void: _may_go[(group_save() if party else run_save()).path] = at)
	_seen_at.clear()
	_may_go.clear()
	title.look_again = _offer_runs
	_offer_runs()
	# contar-un-fallo: once, on the first title after a session that did not close by itself.
	if trail.tells_of_a_crash():
		title.show_error(TitleScreen.CRASHED)
	title.quit_requested.connect(func() -> void: get_tree().quit())
	# ui-shell "First-launch name": once per install, while the name is still the default.
	if settings.player_name == GameSettings.DEFAULT_NAME and not settings.name_asked:
		title.ask_name(settings)
	# A join from outside the game kept during a lobby or a run (or one from the launch line)
	# starts now. Deferred: the title may show inside a NetManager signal.
	_take_outside_join.call_deferred()


# los-menus-en-grande: the size of the letters was picked in the first window: it and the title are made again, with the
# name as far as it was written.
func _title_in_other_letters(written: String) -> void:
	# The line about a crash is given once a launch, and nobody has read it under this window.
	var told: String = (screen as TitleScreen).status.text
	apply_comfort()
	show_title()
	(screen as TitleScreen).show_error(told)
	# Esc in the same frame closed it.
	var prompt: NamePrompt = (screen as TitleScreen).name_prompt
	if prompt != null:
		prompt.go_on(written)


# un-momentico: loads a run, in this same call unless every load is covered.
func _load(run: Callable) -> void:
	if covers_loads:
		await load_wait.cover(func() -> bool: return false)
	run.call()


func _offer_runs() -> void:
	_offer_run()
	_offer_group_run()


# aunque-se-vaya-la-luz: one look a second at most, however often the title's buttons are pressed.
func _offer_runs_soon() -> void:
	if _next_look == null or _next_look.time_left <= 0.0:
		_next_look = get_tree().create_timer(1.0)
		_next_look.timeout.connect(_offer_runs)


# la-pausa-larga: the title offers the run left halfway. One that another copy of the game seems to be
# playing is asked about again: after a crash the file still says so for a few seconds.
func _offer_run() -> void:
	var title := screen as TitleScreen
	if title == null or not is_instance_valid(title) or not saves_runs():
		return
	var save := run_save()
	var kept: Dictionary = _kept_in(save)
	if kept.is_empty() or save.in_use(kept):
		title.offer_no_run(_doubt(save, kept))
	else:
		title.offer_run(int(kept["arrival"]["island"]), int(kept["now"]["sky"]["day"]), kept["at"])
		KeptIsland.make(kept["arrival"])


# seguir-juntos: the same for the run this player hosted.
func _offer_group_run() -> void:
	var title := screen as TitleScreen
	if title == null or not is_instance_valid(title) or not saves_runs():
		return
	var save := group_save()
	var kept: Dictionary = _kept_in(save)
	if kept.is_empty() or save.in_use(kept):
		title.offer_no_group_run(_doubt(save, kept))
	else:
		var run: Dictionary = save.worst(kept)
		title.offer_group_run(run["island"], int(run["sky"]["day"]), PartySave.companions_of(run).values(), kept["at"])
		KeptIsland.make(run)


# aunque-se-vaya-la-luz: the run kept in `save`, or empty. One whose end this install's log has is over: its
# file stays only while its summary is up, or because the power went, or the game died, there.
func _kept_in(save: RunSave) -> Dictionary:
	var kept: Dictionary = save.read()
	if not _is_over(save, kept):
		return kept
	if not save.in_use(kept):
		save.forget()
	return {}


func _is_over(save: RunSave, kept: Dictionary) -> bool:
	return not kept.is_empty() and save.has_ended(kept, Perfil.load_from(Perfil.path_beside(settings_path)).run_log)


# aunque-se-vaya-la-luz: `kept` looks played by another window but may as well be the run this player's game
# has just crashed out of, while nothing has been written to it since it was first seen: a window that plays
# it writes every few seconds. When it was last saved then, else TitleScreen.NO_RUN.
func _doubt(save: RunSave, kept: Dictionary) -> float:
	if kept.is_empty():
		_seen_at.erase(save.path)
		return TitleScreen.NO_RUN
	_offer_runs_soon()
	return kept["at"] if _seen_at.get_or_add(save.path, kept["at"]) == kept["at"] else TitleScreen.NO_RUN


# aunque-se-vaya-la-luz: keeps the run that has just begun in `save`, from the moment the file is free.
func _keep_run(save: RunSave) -> void:
	var keeper: RunSaveKeeper = null
	if save is PartySave:
		keeper = PartySaveKeeper.attach_party(travel, save as PartySave, _run_age, _furthest_mile)
	else:
		keeper = RunSaveKeeper.attach(travel, save, _run_age, _furthest_mile)
	keeper.is_free = _is_free.bind(save)
	keeper.begin()


# Whether a new run may be written to `save`: nothing is kept there, or what is there is this launch's own,
# over, or the run the player said may go, and no other window has touched it since.
func _is_free(save: RunSave) -> bool:
	var kept: Dictionary = save.read()
	if kept.is_empty() or kept["writer"] == RunSave.writer():
		return true
	return not save.in_use(kept) and (kept["at"] == _may_go.get(save.path, TitleScreen.NO_RUN) or _is_over(save, kept))


func _on_go_on_group() -> void:
	if not go_on_group():
		show_title()


func _on_go_on() -> void:
	var save := run_save()
	var kept: Dictionary = save.read()
	if not kept.is_empty() and not save.in_use(kept) and not await _islands_made(kept["arrival"]):
		return
	if not go_on_solo():
		show_title()


# en-un-dos-por-tres: waits, behind a line, for the islands that going on with `run` builds. Not at all when they are
# made. False when another screen came meanwhile (a join from outside the game): nobody goes on then.
func _islands_made(run: Dictionary) -> bool:
	if not KeptIsland.make(run) and not covers_loads:
		return true
	var asked: int = screen.get_instance_id()
	var still_here := func() -> bool: return is_instance_valid(screen) and screen.get_instance_id() == asked
	await load_wait.cover(func() -> bool: return still_here.call() and KeptIsland.make(run))
	return still_here.call()


# suelta-al-caer: the title again, on the button that opened the page just closed, so a pad or the keys go
# on from there.
func _title_at(button: StringName) -> void:
	show_title()
	(screen as TitleScreen).focus_button(button)


func show_settings() -> void:
	var settings_screen := _show(SETTINGS_SCENE, Flow.SETTINGS) as SettingsScreen
	settings_screen.bind(settings)
	settings_screen.back_requested.connect(_title_at.bind(&"Settings"))
	settings_screen.display_changed.connect(_on_display_changed)
	settings_screen.comfort_changed.connect(apply_comfort)
	settings_screen.speech_changed.connect(apply_speech)
	settings_screen.language_changed.connect(apply_language)
	settings_screen.volume_changed.connect(apply_volume)
	settings_screen.pinta_changed.connect(apply_own_look)
	# los-menus-en-grande: the size was picked in it: the window is made again, where the player was.
	settings_screen.letters_changed.connect(func() -> void:
		if flow != Flow.SETTINGS:
			return
		show_settings()
		(screen as SettingsScreen).open_comfort(), CONNECT_DEFERRED)


## art-pass "Credits screen": who made the art and fonts, offline; Volver and Esc go back to the
## title, as the settings screen does.
func show_credits() -> void:
	var credits_screen := _show(CREDITS_SCENE, Flow.CREDITS) as CreditsScreen
	credits_screen.show_credits(load(ArtCredits.STANDARD_PATH) as ArtCredits)
	credits_screen.back_requested.connect(_title_at.bind(&"Credits"))


## ui-shell "Controles card" (run-menu design D6): on paper, offline; Volver and Esc go back to the
## title with "Controles" focused.
func show_controls() -> void:
	var card := _show(CONTROLS_SCENE, Flow.CONTROLS) as ControlsCard
	card.offer_keys(settings)
	card.keys_changed.connect(apply_keys)
	card.back_requested.connect(_title_at.bind(&"Controls"))


## los-recuerdos: the Recuerdos page, with this install's profile; Volver and Esc go back to the
## title with "Recuerdos" focused.
func show_recuerdos() -> void:
	var page := _show(RECUERDOS_SCENE, Flow.RECUERDOS) as RecuerdosScreen
	page.pinta = settings.pinta
	page.show_profile(Perfil.load_from(Perfil.path_beside(settings_path)))
	page.back_requested.connect(_title_at.bind(&"Recuerdos"))


## comodidad: what every cue, window and grip on this screen reads.
func apply_comfort() -> void:
	var before: Letra.Size = Letra.size
	HurtCues.reduce_flashes = settings.reduce_flashes
	HurtCues.shake_share = SHAKE_SHARES[settings.screen_shake]
	Letra.size = settings.text_size
	PlayerInput.hold_to_break_free = settings.hold_to_break_free
	PlayerInput.one_press = settings.one_press
	PlayerInput.toggles_pace = settings.toggles_pace
	PadShake.on = settings.vibration
	if hud != null and hud.strip != null:
		hud.strip.refresh()
	# The run's menu is made once a run.
	if hud != null and hud.pause_menu != null and Letra.size != before and not TouchNames.on:
		FingerMenus.follow(hud.pause_menu)


# los-menus-en-grande: a computer's windows for whoever picked the large letters, each as it is ready (on a phone they
# are all laid out for a finger, by PhoneFrame).
func _on_node_added(node: Node) -> void:
	if Letra.is_large() and not TouchNames.on and FingerMenus.knows(node):
		node.ready.connect(FingerMenus.lay_out.bind(node), CONNECT_ONE_SHOT)


## las-malas-palabras "Sin malas palabras": every line and found text reads it from Habla.
func apply_speech() -> void:
	Habla.soft = settings.soft_speech


## mijo-y-mija: whether this install's own player is a woman, which every text on this screen reads from Habla:
## by their body once they have one, else by the look in the settings in the seat they are in (a seat of its own
## look can be either).
func apply_own_look() -> void:
	var own: PlayerBody = session.body(multiplayer.get_unique_id()) if is_instance_valid(session) and session.is_inside_tree() else null
	if own != null:
		Habla.woman = own.is_woman()
		return
	var lobby := screen as LobbyScreen
	Habla.woman = Pinta.is_woman(settings.pinta, lobby.own_slot() if lobby != null else 0)


## el-ingles "Idioma": the menus' translation, the data's language and the run's HUD (the session's
## locale, read by every keeper and panel through CoopSession.locale_of).
func apply_language() -> void:
	Habla.set_locale(settings.language)
	if is_instance_valid(session):
		session.locale = Habla.locale
	if hud != null:
		hud.say_again()


## las-teclas-tuyas: the player's own keys and buttons, in the input map; a run's strip names them at
## once (every other line reads the map as it draws).
func apply_keys() -> void:
	KeyBinds.apply(settings.keys, settings.pads)
	InputLabels.picked_pad = settings.pad_names - 1
	if hud != null and hud.strip != null:
		hud.strip.refresh()


## sound-pass "Volume level": the stored volume, on every sound, and each part's own under it. Ajustes
## calls it after a change.
func apply_volume() -> void:
	var most: float = float(GameSettings.MAX_VOLUME)
	AudioManager.set_volume(settings.volume / most)
	AudioBuses.set_share(AudioBuses.MUSIC, settings.music / most)
	AudioBuses.set_share(AudioBuses.AMBIENCE, settings.ambience / most)
	AudioBuses.set_share(AudioBuses.SFX, settings.effects / most)
	AudioBuses.set_share(AudioBuses.TALK, settings.voices / most)
	WrittenSounds.on = settings.written_sounds


# el-mando-entero: the pixel filter alone leaves the window as the player sized it.
func _on_display_changed() -> void:
	if _display_wanted() != _display_applied:
		apply_display()
	apply_pixel_filter()


func show_join() -> void:
	var join := _show(JOIN_SCENE, Flow.JOIN) as JoinScreen
	join.back_requested.connect(back_to_title)
	join.settings = settings
	join.remember(settings.last_address)
	join.target_requested.connect(_join_target)
	join.target_given_up.connect(_stop_joining)
	join.connect_requested.connect(func(address: String, join_port: int) -> void:
		settings.last_address = NetPeers.spoken_address(address, join_port)
		settings.save()
		_join(address, join_port))


## Hosting: ask the backend for a session on `port`, gather players in the lobby, start when the
## host says so. A slower backend shows the lobby opening first; pressing again while it opens
## does nothing.
func start_host() -> void:
	if NetManager.pending_request() == null:
		_going_on = {}
		_open_host()


## seguir-juntos: hosts the co-op run left for later: the lobby gathers whoever comes back. False, with
## nothing changed, when there is none or another copy of the game is playing it.
func go_on_group() -> bool:
	var save := group_save()
	var kept: Dictionary = _kept_in(save)
	if kept.is_empty() or save.in_use(kept) or NetManager.pending_request() != null:
		next_run = {}
		return false
	_going_on = save.worst(kept)
	_open_host()
	return true


func _open_host() -> void:
	# The old run goes before the peer is swapped.
	_end_run()
	_joining = false
	_request = NetManager.request_host(port)
	match _request.state:
		NetRequest.State.READY:
			_continue(_request)
		NetRequest.State.PENDING:
			_show_opening()
			_request.settled.connect(_continue)
		_:
			_show_host_failure()


func show_lobby(is_host: bool) -> void:
	_joining = false
	var lobby := _show(LOBBY_SCENE, Flow.LOBBY) as LobbyScreen
	lobby.is_host = is_host
	lobby.rematch = _rematch_lobby
	_show_group(lobby)
	# oficio-cierto: each player picks their oficio in the lobby, kept in these settings.
	lobby.settings = settings
	# al-bote: what they have won, to pick from before the run.
	lobby.perfil_source = func() -> Perfil: return Perfil.load_from(Perfil.path_beside(settings_path))
	lobby.pinta_changed.connect(func(_pinta: String) -> void:
		apply_own_look()
		if is_instance_valid(session):
			session.change_pinta(_own_pinta()))
	lobby.raft_changed.connect(_on_raft_changed)
	lobby.follow_raft(session.run_record)
	lobby.show_trip(session.trip_kind(), session.trip_number())
	lobby.own_id = session.multiplayer.get_unique_id()
	lobby.show_roster(session.roster, CoopSession.HOST_ID, session.looks_aboard(), session.reading)
	apply_own_look()
	if not session.kept_run.is_empty():
		_show_kept_run(lobby)
	if is_host:
		# How others join comes from the backend: the port opened and, on ENet, the LAN addresses.
		var info := NetManager.host_info()
		if info != null:
			lobby.set_addresses(info.addresses, info.port)
		var note: String = NetManager.lobby_note()
		# A phone's lobby has its own (hospeda-el-telefono).
		if not note.is_empty() and not TouchNames.on:
			lobby.note.text = note
		lobby.start_requested.connect(_begin_party_run)
		lobby.clave_chosen.connect(_on_lobby_clave)
	lobby.back_requested.connect(back_to_title)


# la-clave (coop-networking "The party's clave"): the host's lobby put a clave in, or took it out (0). The lobby is
# made again with the new number, on the connections there are.
func _on_lobby_clave(number: int) -> void:
	if flow != Flow.LOBBY or not _going_on.is_empty():
		return
	next_run = _clave_run(number)
	_rematch()


# quien-toca: the lobby is where the host waits for friends, so that is where it reads who could not come in.
func _on_turned_away(reason: NetFailure.Reason, who: String) -> void:
	var lobby := screen as LobbyScreen
	if lobby != null:
		lobby.show_turned_away(reason, who)


# la-balsa-con-nombre: this player's look with what they fly on the raft.
func _own_pinta() -> String:
	return Pinta.with_flag(settings.pinta, RaftShop.flown_by(Perfil.load_from(Perfil.path_beside(settings_path))))


# la-balsa-con-nombre: the raft's page changed what this player flies or, the host's, the name. A client may be on
# it with its summary still up, already in the next lobby (al-bote).
func _on_raft_changed() -> void:
	if not is_instance_valid(session):
		return
	var own := Perfil.load_from(Perfil.path_beside(settings_path))
	session.change_pinta(Pinta.with_flag(session.local_pinta, RaftShop.flown_by(own)))
	if session.multiplayer.is_server() and _going_on.is_empty():
		LaBalsa.call_raft(session.run_record, RaftShop.painted_by(own))


# los-viajes-del-grupo: which trip of the group is about to start, once this peer knows.
func _show_group(lobby: LobbyScreen) -> void:
	if session.group.x > 0:
		lobby.show_party(session.group.x + 1, session.group.y, session.group.z)


# seguir-juntos: the lobby says which run goes on and, to its host, who of it has not come yet. What each
# one plays was picked long ago.
func _show_kept_run(lobby: LobbyScreen) -> void:
	var line: String = Habla.t(LobbyScreen.KEPT_LINE) % [session.kept_run["island"], session.kept_run["day"]]
	if session.multiplayer.is_server():
		var missing := PackedStringArray()
		var names: Dictionary[String, String] = PartySave.companions_of(_going_on)
		for id: String in names:
			if session.peer_playing(id) == IdentityRegistry.NOBODY:
				missing.append(names[id])
		if not missing.is_empty():
			line += "\n" + Habla.t(LobbyScreen.MISSING_ONE if missing.size() == 1 else LobbyScreen.MISSING_LINE) % ", ".join(missing)
	else:
		KeptIsland.make(session.kept_run["arrival"])
	if session.kept_run["mine"]:
		lobby.settings = null
	lobby.show_kept_line(line)
	lobby.start_button.text = LobbyScreen.GO_ON


# "Empezar viaje". A host who died in the run they go on with needs somebody alive in it.
func _begin_party_run() -> void:
	if not _going_on.is_empty() and not await _islands_made(_going_on):
		return
	if not _going_on.is_empty() and _going_on["players"][_going_on["host"]]["dead"]:
		var alive: bool = false
		for peer_id: int in session.roster:
			var row: Dictionary = _going_on["players"].get(session.player_id_of(peer_id), {"dead": false})
			alive = alive or (peer_id != CoopSession.HOST_ID and not row["dead"])
		if not alive:
			(screen as LobbyScreen).show_line(LobbyScreen.NOBODY_ALIVE)
			MenuSounds.say(MenuSoundTuning.Said.REFUSED)
			return
	session.begin_run()


# The host's lobby while the backend opens the session: only Salir, which cancels. No run exists
# yet; _on_hosting() builds it and shows the full lobby.
func _show_opening() -> void:
	var lobby := _show(LOBBY_SCENE, Flow.LOBBY) as LobbyScreen
	lobby.show_opening()
	lobby.back_requested.connect(back_to_title)


# Kept for the join screen and tests: an address and port.
func _join(address: String, join_port: int) -> void:
	var same_way: bool = _is_way_back_open() and NetPeers.spoken_address(address, join_port) == _way_in.label
	_join_target(_way_in if same_way else NetJoinTarget.at_address(address, join_port))


# toc-toc: whether who came in by a "Toc, toc" and lost the line would still find the body waiting, by the port the
# host goes on calling at.
func _is_way_back_open() -> bool:
	return _way_in != null and float(clock.call()) < _way_back_until_s


# toc-toc: the friend stopped waiting for the host's call and is back at the join screen.
func _stop_joining() -> void:
	_request = null
	_joining = false
	_end_run()
	NetManager.leave()


## Joins `target` (an address, or a platform token). The run is built only once the client peer
## is installed: at once on ENet, a few frames later on a slower backend. A failure shows on the
## join screen, which opens if it is not showing.
func _join_target(target: NetJoinTarget) -> void:
	_going_on = {}
	next_run = {}
	# irse-tambien-cuenta: the run they go into reads the profile from the disk.
	_save_cut()
	# The old run goes before the peer is swapped.
	_end_run()
	_joining = true
	_request = NetManager.request_join(target)
	match _request.state:
		NetRequest.State.READY:
			_continue(_request)
		NetRequest.State.PENDING:
			_request.settled.connect(_continue)
		_:
			_on_join_failed()


# The one continuation of a host or join request (design.md D3): called at once when the request
# comes back READY, or by its `settled` signal later. A cancelled, failed or replaced request is
# ignored; a late failure arrives through host_failed or join_failed instead.
func _continue(request: NetRequest) -> void:
	if request != _request or request.state != NetRequest.State.READY:
		return
	if request.kind == NetRequest.Kind.HOST:
		_on_hosting()
	else:
		_on_joining()


# The server peer is installed: the host's run, and the lobby with the host alone. A rematch passes
# the look slots each connected player keeps (art-pass "Look slots in a rematch").
func _on_hosting(kept_looks: Dictionary[int, int] = {}, kept_places: Dictionary[String, int] = {}) -> void:
	_build_run()
	session.carried_looks = kept_looks
	session.looks_away = kept_places
	# A kept trip deals the clothes its own people had in it first, below.
	session.looks_before.assign(settings.crew)
	if not _going_on.is_empty():
		# a-las-claras: a run left for later is still the group's, with what they had behind them.
		var behind: Vector3i = _going_on.get("group", Vector3i.ZERO)
		_party_runs = behind.x
		_party_mile = behind.y
		_party_landings = behind.z
	session.group = Vector3i(_party_runs, _party_mile, _party_landings)
	if not _going_on.is_empty():
		session.kept_run = {"island": _going_on["island"], "day": int(_going_on["sky"]["day"]), "mine": true, "arrival": _going_on}
		for id: String in _going_on["players"]:
			# no-ha-pasado: a run kept by an older copy says nothing of looks: the order they come in deals them.
			var look: int = _going_on["players"][id].get("look", -1)
			if id != _going_on["host"]:
				# la-firma: a run kept before it says nothing of how to know them.
				session.remember_player(id, _going_on["players"][id].get("proof", PackedByteArray()))
				if look >= 0:
					session.looks_away[id] = look
			elif look >= 0:
				session.carried_looks = {CoopSession.HOST_ID: look}
		session.before_the_rest = _go_on_together
	session.local_name = settings.player_name
	session.roster_updated.connect(_refresh_lobby)
	session.run_started.connect(_on_party_begun)
	session.start(true)
	show_lobby(true)


# The host's run has begun, everybody who was in the lobby in it.
func _on_party_begun() -> void:
	_enter_run()
	_remember_crew()
	if not _going_on.is_empty():
		_going_on = {}
		var saving := RunSaveKeeper.of(session) as PartySaveKeeper
		if saving != null:
			saving.settle()
	elif saves_runs():
		_keep_run(group_save())


# seguir-juntos: the host alone goes on with the run, just before the others come into it.
func _go_on_together() -> void:
	_enter_run()
	_run_started_s = clock.call() - float(_going_on["played_s"])
	var save := group_save()
	if save.in_use(save.read()):
		# Another copy of the game took the run while this lobby waited.
		_going_on = {}
		back_to_title.call_deferred()
		return
	PartySaveKeeper.attach_party(travel, save, _run_age, _furthest_mile).go_on(_going_on)


# The client peer is installed (and connecting): the run is built as a client in the same step, so
# the session exists before the first packet from the host is read.
func _on_joining() -> void:
	_build_run(true)
	session.local_name = settings.player_name
	session.roster_updated.connect(_refresh_lobby)
	session.lobby_received.connect(func(in_run: bool) -> void:
		_way_in = _request.target if _request != null and _request.target != null and _request.target.from_port > 0 else null
		if in_run:
			_enter_run()
		elif not (session.local_reading and flow == Flow.SUMMARY):
			show_lobby(false))
	session.run_started.connect(_enter_run)
	session.start()


# The title's line for a failed host: the reason's line, or ENet's own wording.
func _show_host_failure() -> void:
	next_run = {}
	if flow != Flow.TITLE:
		show_title()
	var title := screen as TitleScreen
	if title == null:
		return
	var text: String = NetManager.failure_text(NetManager.last_failure, NetManager.last_failure_args)
	title.show_error(text if not text.is_empty() else Habla.t(HOST_FAILED) % port)
	MenuSounds.say(MenuSoundTuning.Said.REFUSED)


# Hosting failed after the request returned: back to the title, which says why.
func _on_host_failed() -> void:
	if _request == null or _request.kind != NetRequest.Kind.HOST:
		return
	_request = null
	_going_on = {}
	_end_run()
	show_title()
	_show_host_failure()


# A join of this shell failed, in the call or later: the join screen (opened if it is not showing)
# shows the reason's line, or "No se pudo conectar." when there is none.
func _on_join_failed() -> void:
	if not _joining and not screen is JoinScreen:
		return
	_joining = false
	var target: NetJoinTarget = _request.target if _request != null else null
	var asked: String = target.label if target != null else ""
	_request = null
	_end_run()
	if not screen is JoinScreen:
		show_join()
	var text: String = NetManager.failure_text(NetManager.last_failure, NetManager.last_failure_args)
	# quien-toca: a door that opened before needs no firewall advice: the line dropped, or its host closed the game.
	# toc-toc: in by that, no door ever opened: the two games called each other, for as long as the body waits.
	var was_in: bool = NetManager.last_failure in JoinScreen.SILENCES and not asked.is_empty() and asked == _was_in \
			and (_way_in == null or target == _way_in and _is_way_back_open())
	if was_in and _way_in != null:
		text = Habla.t(JoinScreen.NOT_BACK_YET)
	elif was_in:
		text = Habla.t(JoinScreen.NOT_OPEN_YET)
		if NetManager.last_failure == NetFailure.Reason.NO_ANSWER_OUTSIDE:
			text = "%s %s" % [text, Habla.t(JoinScreen.PORT_AGAIN)]
		elif NetManager.last_failure == NetFailure.Reason.HOME_ADDRESS:
			text = "%s %s" % [text, Habla.t(JoinScreen.SAME_NET)]
	(screen as JoinScreen).show_failed(text if not text.is_empty() else JoinScreen.FAILED, NetManager.last_failure, was_in)


# An invite or a platform "join game". Taken on the next idle step if a menu screen shows,
# otherwise kept by NetManager until the title shows.
func _on_outside_join(_target: NetJoinTarget) -> void:
	_take_outside_join.call_deferred()


# Whether a join from outside the game may start now: on the title, settings, credits or an idle
# join screen, with no run and nothing under way.
func _can_take_outside_join() -> bool:
	if _joining or session != null or NetManager.pending_request() != null:
		return false
	return flow in [Flow.TITLE, Flow.SETTINGS, Flow.CREDITS, Flow.JOIN]


# Starts the kept join from outside the game, if any and if nothing would be interrupted: the join
# screen in its connecting mode with the target's label.
func _take_outside_join() -> void:
	if not is_inside_tree() or not _can_take_outside_join():
		return
	var target: NetJoinTarget = NetManager.take_outside_join()
	if target == null:
		return
	if not screen is JoinScreen:
		show_join()
	(screen as JoinScreen).show_connecting(target.label)
	_join_target(target)


func _refresh_lobby() -> void:
	var lobby := screen as LobbyScreen
	if lobby != null and session != null:
		lobby.show_roster(session.roster, CoopSession.HOST_ID, session.looks_aboard(), session.reading)
		apply_own_look()
		if not session.kept_run.is_empty():
			_show_kept_run(lobby)


func _on_host_lost() -> void:
	_close_away()
	if _joining:
		# Lost before the lobby or the run showed: a join that failed, said where it was asked.
		_joining = false
		_request = null
		_end_run.call_deferred()
		if not screen is JoinScreen:
			show_join()
		(screen as JoinScreen).show_failed(NetManager.failure_text(NetFailure.Reason.JOIN_DROPPED), NetFailure.Reason.JOIN_DROPPED)
		return
	_was_in = _request.target.label if _request != null and _request.target != null else ""
	var kept_s: float = session.place_kept_s(_own_body()) if is_instance_valid(session) else CoopSession.DISCONNECT_DOWNED_S
	_way_back_until_s = float(clock.call()) + kept_s
	if flow == Flow.SUMMARY:
		# A client that finished its run keeps the summary; the run behind it goes.
		(screen as SummaryScreen).show_host_left()
		MenuSounds.say(MenuSoundTuning.Said.LEFT)
		_backdrop.visible = true
		_end_run.call_deferred()
		return
	# de-una-pantalla-a-otra: out of a run it is a page; the screen that says it stands over the dark.
	if flow == Flow.RUN:
		turn_page()
	# vuelve-a-entrar: in a run the body waits, so the way back is one press.
	var in_run: bool = flow == Flow.RUN
	var way_back: NetJoinTarget = _request.target if in_run and _request != null and _request.kind == NetRequest.Kind.JOIN else null
	_close_screen()
	# An open run menu closes first, so it neither keeps the focus nor holds the input (design D8).
	if hud != null and hud.pause_menu != null:
		hud.pause_menu.resume()
	# con-nombre-y-apellido: the menus' sea behind the window and not a black screen: the run is going.
	_backdrop.visible = true
	flow = Flow.HOST_LOST
	# el-que-vuelve: whoever had died goes in again as they were, and may still come back later.
	var own: PlayerBody = _own_body() if in_run else null
	var dead: bool = own != null and own.meters.dead
	var returns: bool = _returns_next(own)
	if in_run and session != null:
		_add_up_cut(_how_it_went())
	# se-acabo-pa-todos: the line did not fall, so nothing sounds as if it had.
	var called_off: bool = session != null and session.called_off
	play_shell_music(flow)
	MenuSounds.say(MenuSoundTuning.Said.KEPT if session != null and session.put_away else MenuSoundTuning.Said.LEFT if called_off else MenuSoundTuning.Said.DROPPED)
	host_lost_screen = HOST_LOST_SCENE.instantiate() as HostLostScreen
	add_child(host_lost_screen)
	host_lost_screen.back_requested.connect(_leave_host_lost)
	if way_back != null and not called_off:
		host_lost_screen.return_requested.connect(_return_to_run.bind(way_back))
		host_lost_screen.offer_return(dead, returns, kept_s)
	if session != null and session.put_away:
		host_lost_screen.tell_put_away(dead, returns)
	elif called_off:
		host_lost_screen.tell_called_off()
	# The HUD reads bodies that are going: it takes no input until it is freed with the run.
	if hud != null:
		hud.set_screen_shown(true)
	# The session is inside its own signal: free it after this frame.
	_end_run.call_deferred()


# vuelve-a-entrar: joins the same host again, from the join screen, which says how it goes and keeps the
# address for another try.
func _return_to_run(target: NetJoinTarget) -> void:
	if host_lost_screen != null:
		host_lost_screen.queue_free()
		host_lost_screen = null
	show_join()
	(screen as JoinScreen).show_connecting(target.label)
	_join_target(target)


## me-estan-llamando: joins the friend's game this copy is in, or has just lost, once more. False, with nothing
## changed, when it hosts, plays alone or is in none, or when this copy has heard that the host kept the run for
## another day or gave it up.
func join_again() -> bool:
	if not flow in [Flow.LOBBY, Flow.RUN, Flow.HOST_LOST] or _request == null or _request.kind != NetRequest.Kind.JOIN:
		return false
	if host_lost_screen != null and host_lost_screen.closed or is_instance_valid(session) and (session.put_away or session.called_off):
		return false
	# quien-toca: if nobody answers, it is not for a firewall: this very door opened before.
	_was_in = _request.target.label
	_way_back_until_s = float(clock.call()) + CoopSession.DISCONNECT_DOWNED_S
	# irse-tambien-cuenta: nobody may be there to answer.
	if flow == Flow.RUN and session != null:
		_add_up_cut(_how_it_went())
	_return_to_run(_request.target)
	return true


## toc-toc: a game somebody else hosts was asked for and has not let this player in yet, which can take minutes.
func is_joining() -> bool:
	return _joining


# How the host of this guest's run went, by the last word it sent.
func _how_it_went() -> RunSummary.CutBy:
	if session.called_off:
		return RunSummary.CutBy.CALLED_OFF
	return RunSummary.CutBy.SAVED if session.put_away else RunSummary.CutBy.LINE


# me-estan-llamando: the host's phone stopped the game for everybody: a window over the run or the lobby says so
# until it is back. Under it nothing can be asked of a host who would answer it all late.
func _on_host_away() -> void:
	var away: bool = session != null and session.host_away and flow in [Flow.RUN, Flow.LOBBY]
	if away == (away_screen != null):
		return
	# recien-llegao: in a run it is a signal that goes and comes back (AlarmSounds). In the lobby nobody listens for one.
	if flow == Flow.LOBBY:
		MenuSounds.say(MenuSoundTuning.Said.NO_ANSWER if away else MenuSoundTuning.Said.DONE)
	if not away:
		_close_away()
		return
	_focus_before = get_viewport().gui_get_focus_owner()
	if hud != null:
		hud.pause_menu.resume()
		hud.set_screen_shown(true)
	away_screen = HOST_LOST_SCENE.instantiate() as HostLostScreen
	add_child(away_screen)
	away_screen.back_requested.connect(_abandon if flow == Flow.RUN else back_to_title)
	away_screen.tell_away()


func _close_away() -> void:
	if away_screen == null:
		return
	away_screen.queue_free()
	away_screen = null
	if hud != null:
		hud.set_screen_shown(false)
	if is_instance_valid(_focus_before) and (_focus_before as Control).is_visible_in_tree():
		(_focus_before as Control).grab_focus()
	_focus_before = null


func _leave_host_lost() -> void:
	if host_lost_screen != null:
		host_lost_screen.queue_free()
		host_lost_screen = null
	back_to_title()


# los-menus-contestan: the look slot of this machine's player, whose instrument they talk with (0 with no run).
func _own_look() -> int:
	var own: PlayerBody = session.body(session.multiplayer.get_unique_id()) if is_instance_valid(session) else null
	return own.look_slot if own != null else 0


## Solo: the offline peer, a session that spawns the one player at once, straight to the run. Any
## host or join under way is cancelled; the backend is asked for nothing.
func start_solo() -> void:
	_begin_solo({})
	if saves_runs():
		_keep_run(run_save())
	_wait_for_eyes()


# mirando-pa-otro-lado: a solo run that is there when the player has gone to another window waits on its menu, as
# one they leave does (PauseMenu): it had no menu to stop it yet when they went.
func _wait_for_eyes() -> void:
	if not _looks_away or hud == null:
		return
	# sin-soga-pero-zarpa: nothing of this run has had a frame: the map has no island yet, and the clock, the miles and the light
	# are those of a first dawn, also in one gone on with. They are brought up to it before it stops.
	MapKeeper.of(session).step()
	hud.clock.shown_day = 0
	hud.journey_row.forget()
	hud.refresh()
	tint.snap()
	tint.step(0.0)
	hud.pause_menu.pause_alone()


## la-pausa-larga: goes on with the solo run kept beside the profile. False, with nothing changed, when
## there is none or another copy of the game is playing it.
func go_on_solo() -> bool:
	var save := run_save()
	var kept: Dictionary = _kept_in(save)
	if kept.is_empty() or save.in_use(kept):
		next_run = {}
		return false
	var run: Dictionary = save.worst(kept)
	_begin_solo(run)
	_run_started_s = clock.call() - float(run["played_s"])
	RunSaveKeeper.attach(travel, save, _run_age, _furthest_mile).go_on(run)
	_wait_for_eyes()
	return true


## la-pausa-larga: whether this shell keeps its solo runs: the game itself does; a shell that a test, a
## bot or a recording holds does not.
func saves_runs() -> bool:
	return RunSave.enabled or framed or (is_inside_tree() and get_tree().current_scene == self)


func run_save() -> RunSave:
	return RunSave.new(Perfil.path_beside(settings_path))


func group_save() -> PartySave:
	return PartySave.new(Perfil.path_beside(settings_path))


# la-clave: what `next_run` says for the trip of a clave's `number`; nothing for 0, a run of its own.
static func _clave_run(number: int) -> Dictionary:
	return {"kind": RunKind.Kind.CLAVE, "seed": number} if number != 0 else {}


# la-clave (design D8): what "Otra vez" starts after the run there is: the same trip when it was a clave. (A run
# given up leaves a summary only when it counts, so no clave is started again with no session.)
func _trip_again() -> Dictionary:
	if session == null:
		return {}
	return _clave_run(RunDice.number_of(session) if RunKind.of(session) == RunKind.Kind.CLAVE else 0)


# Straight into a solo run: a new one, or (`going_on`) the kept one's first moment.
func _begin_solo(going_on: Dictionary) -> void:
	_request = null
	_joining = false
	# The old run goes before the peer is swapped.
	_end_run()
	NetManager.start_solo()
	_going_on = going_on
	_build_run()
	session.local_name = settings.player_name
	session.start()
	_going_on = {}
	_enter_run()


## "Otra vez": a clean solo run from the summary. The old run ends before the peer is swapped.
func _restart_solo() -> void:
	var again: Dictionary = _trip_again()
	_close_cut()
	_end_run()
	next_run = again
	start_solo()


## A co-op host's "Otra vez" (endings-progression "Rematch from a co-op summary"): a new lobby on the
## same connection, which every connected client follows. The order is the rule (design D3): the
## old run is freed first, so its despawns reach each client before the call; the new lobby opens
## last, so its spawns reach each client after the call, in the session it rebuilt. NetManager is
## asked for nothing and the port stays open.
func _rematch() -> void:
	if session == null or not session.multiplayer.is_server():
		return
	# la-clave (design D7): a lobby is made again when its host puts a clave in or takes it out. Nobody has a body
	# there, so the seats are the ones the lobby kept; and a party that has not played is not told of another trip.
	var again: bool = flow != Flow.LOBBY
	if again:
		turn_page()
		next_run = _trip_again()
		_rematch_lobby = true
	var kept_looks: Dictionary[int, int] = session.look_slots() if again else session.carried_looks.duplicate()
	# cual-es-cual: and by player, for whoever left at the summary or whose line drops on the way.
	var kept_places: Dictionary[String, int] = session.looks_away.duplicate()
	_end_run()
	rematch.call_party(again)
	_on_hosting(kept_looks, kept_places)


# A client, inside the host's rematch call (design D4): the run is rebuilt now, not deferred, so the
# new run's spawns that follow the call in the same poll land in the new session; the call arrives
# on the Rematch node, not on the session being freed. The new session joins again on the same
# connection, with the same name and player id. The lobby shows at once, its list empty until the
# host answers; that also leaves Flow.RUN, so a run the host starts at once is entered with its HUD.
func _on_rematch_called(again: bool) -> void:
	if session == null or session.multiplayer.is_server():
		return
	if again:
		_rematch_lobby = true
		MenuSounds.say(MenuSoundTuning.Said.CALLED)
	# al-bote: whoever is still reading how it went keeps their summary up, and goes when they are done.
	var reading: SummaryScreen = screen as SummaryScreen if flow == Flow.SUMMARY else null
	if reading == null and again:
		turn_page()
	_on_joining()
	if reading == null:
		show_lobby(false)
		return
	session.local_reading = true
	_backdrop.visible = true
	reading.show_boat_ready()


# al-bote: a client's "Al bote" on its summary: the lobby it is already in shows, and the host is told.
func _to_the_boat() -> void:
	if session == null:
		return
	turn_page()
	# cada-cosa-a-su-hora: they sit down, as the host hears them do.
	MenuSounds.say(MenuSoundTuning.Said.ABOARD)
	session.done_reading()
	show_lobby(false)


# The run's player leaves it, or gives it up. The menu's word comes at the end of the frame, and the host may have gone
# in it: then the window over the run has the way out.
func _abandon() -> void:
	if flow != Flow.RUN or session == null:
		return
	# se-acabo-pa-todos: whoever plays with this host is told that it is over, and not that the line fell.
	if session.multiplayer.is_server():
		_giving_up = true
		session.tell_put_away(false)
		if not await _until_heard():
			return
		_give_up()
	else:
		_add_up_cut(RunSummary.CutBy.LEAVING)
		_keep_words()
	back_to_title()


# Whoever hosts, or plays alone: what the run was worth, and its file does not wait for another day.
func _give_up() -> void:
	_giving_up = false
	_add_up_cut(RunSummary.CutBy.GIVING_UP)
	var saving := RunSaveKeeper.of(session)
	if saving != null and _cut != null:
		saving.stop()
	elif saving != null:
		saving.over()
	_keep_words()


# el-cuerpo-no-se-repite: what was read in the run was read, and (en-la-cosa) whoever was met was met, whatever becomes of it.
func _keep_words() -> void:
	var recuerdos := RecuerdosKeeper.of(session)
	if recuerdos != null:
		recuerdos.keep_people()
	var libreta := LibretaKeeper.of(session)
	if libreta != null:
		libreta.give_up()


# The host's last word gets to every guest before the connection closes, or PUT_AWAY_S go by. Whether to go on with
# it: not once the run is over, nor when the host has chosen another way out meanwhile.
func _until_heard() -> bool:
	_last_words += 1
	var word: int = _last_words
	var until_s: float = clock.call() + PUT_AWAY_S
	while is_instance_valid(session) and session.waits_to_be_heard() and clock.call() < until_s:
		await get_tree().process_frame
	return word == _last_words and flow == Flow.RUN


# la-pausa-larga: "Guardar y salir". A disk that refuses keeps the player in the run, told so.
func _leave_for_later() -> void:
	var saving := RunSaveKeeper.of(session)
	if saving != null and saving.leave():
		_giving_up = false
		MenuSounds.say(MenuSoundTuning.Said.KEPT)
		if saving is PartySaveKeeper:
			# irse-tambien-cuenta: given up or over while it waited: that screen stays.
			if not await _until_heard():
				return
			back_to_title()
			(screen as TitleScreen).focus_button(&"Host")
		else:
			back_to_title()
	elif hud != null:
		hud.notice.show_line(RunSaveKeeper.REFUSED)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)


## Ends the run (if any), cancels a host or join under way, goes offline and shows the title; before it, once, the
## summary of a run a guest did not get back into (aunque-se-caiga).
func back_to_title() -> void:
	# de-una-pantalla-a-otra: out of a run or its summary is a page; from one menu to another is not.
	if flow == Flow.RUN or flow == Flow.SUMMARY:
		turn_page()
	if _cut == null:
		_close_cut()
	_request = null
	_joining = false
	_rematch_lobby = false
	_party_runs = 0
	_party_mile = 0
	_party_landings = 0
	_going_on = {}
	# Salir while the session still opens never reached `_build_run`.
	next_run = {}
	if session != null:
		session.hang_up()
	_end_run()
	NetManager.leave()
	if _cut != null:
		_show_cut()
	else:
		show_title()


# A client's session exists before its connection completes, so only the caller knows it will not
# be the host: the host (or solo) places the island's pick-ups, a client receives them.
func _build_run(as_client: bool = false) -> void:
	_end_run()
	var solo: bool = not as_client and multiplayer.multiplayer_peer is OfflineMultiplayerPeer
	# que-viaje-es: the kept run first, then what was said for this one, then the dice.
	var asked: Dictionary = next_run
	next_run = {}
	var run_seed: Variant = 0
	if not _going_on.is_empty():
		run_seed = _going_on["seed"]
	elif not as_client:
		# Never 0, which RunDice reads as no run.
		run_seed = asked["seed"] if asked.get("seed", 0) != 0 else seed_source.call()
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	# los-parajes: the first island is the run's own, its far ground dressed from the run seed. A
	# client builds it as drawn until the host's world state names the seed; IslandTravel.follow
	# then builds the host's.
	if not as_client and run_seed is int:
		var first: Dictionary = IslandSource.resolve(IslandSource.source_id(island.layout), 1, run_seed)
		if not first.is_empty():
			island.layout = first["layout"]
	_world.add_child(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.locale = Habla.locale
	session.local_pinta = _going_on.get("pinta", _own_pinta())
	session.terrain = island.terrain
	session.climate = island.climate
	session.sky = WeatherManager.sky
	_run_age_heard = false
	if not as_client:
		session.run_age = _run_age
		# A run starts on day 1 at dawn, calm, before the island's creatures read the hour, and
		# with a seed of its own (endings-progression "A fresh run starts clean").
		WeatherManager.sky.start_at(RUN_START_TIME_S)
		session.world_state = {"run_seed": run_seed}
		# que-viaje-es: which trip it is, before the first island is made. A kept run is the one it was.
		var about: Dictionary = _going_on.get("about", {}) if not _going_on.is_empty() else \
				RunKind.facts(asked.get(RunKind.KIND_KEY, RunKind.Kind.NORMAL), asked.get(RunKind.DATE_KEY, 0), RunKind.new_id())
		session.world_state.merge(RunKind.facts(about.get(RunKind.KIND_KEY, RunKind.Kind.NORMAL), about.get(RunKind.DATE_KEY, 0), about.get(RunKind.ID_KEY, 0)))
		# la-experiencia: the host's profile sets the run's level; joiners hear it in the world state.
		var host_perfil := Perfil.load_from(Perfil.path_beside(settings_path))
		# ese-ya-me-lo-se: the jokes its player has read, so no screen says them again while there are others.
		session.world_state[CoopSession.TOLD_KEY] = RunSummary.jokes_in(host_perfil.read_lines, GameState.content)
		GameState.experiencia_level = host_perfil.experiencia_level if RunKind.brings(session) else 0
		GameState.experiencia_level = _going_on.get("experiencia", GameState.experiencia_level)
		session.world_state[Experiencia.STATE_KEY] = GameState.experiencia_level
		session.world_state[Finales.TELLINGS_KEY] = Finales.next_tellings(host_perfil)
		session.world_state[CoopSession.LANDED_KEY] = Finales.landings(host_perfil)
		if _going_on.is_empty() and saves_runs():
			_read_before(run_save() if solo else group_save(), host_perfil)
			if solo:
				_count_met(run_save(), host_perfil)
		session.world_state[VoiceTurns.STATE_KEY] = VoiceTurns.next(MeterVoices.CONTENT_ID, VoiceTurns.place_in(host_perfil), GameState.content)
		# aunque-se-vaya-la-luz: how far the run had sailed before it was left for later.
		sea_mile = _going_on.get("mile", 0)
		session.world_state[CoopSession.SEA_MILE_KEY] = sea_mile
		# la-balsa-con-nombre: the run's raft carries its host's name. A run gone on with keeps its own.
		if _going_on.is_empty():
			LaBalsa.call_raft(session.run_record, RaftShop.painted_by(host_perfil))
		else:
			LaBalsa.call_as_kept(session.run_record, _going_on["state"].get(RunSnapshot.RECORD, {}).get(&"flags", {}))
	else:
		GameState.experiencia_level = 0
		session.world_state_received.connect(_on_world_state)
		session.run_age_received.connect(_on_run_age)
	session.spawn_points = island.spawn_points(solo)
	session.player_spawned.connect(_on_player_spawned)
	session.player_rebound.connect(_on_player_rebound)
	session.local_identity = settings.identity_at_a_door() if as_client else settings.identity
	session.removal_recorded.connect(_on_removal_recorded)
	session.host_lost.connect(_on_host_lost)
	session.host_away_changed.connect(_on_host_away)
	_world.add_child(session)
	island.furnish(session)
	travel = IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	travel.is_dimming = _is_dimming
	travel.leaves_threads = true
	travel.island_loaded.connect(_on_island_loaded)
	travel.left_the_chain.connect(_check_run_over)
	# seguir-sin: past the last island there is no travel to wait for: the friend carried over ends the run.
	SeguirSin.of(session).brought.connect(func(_peers: Array[int]) -> void: _check_run_over())
	# la-travesia: this peer's libreta (its profile sits beside the settings file).
	LibretaKeeper.attach(travel, Perfil.path_beside(settings_path))
	# travel-fade: an island's line is also read on the fade that brings the island in.
	LibretaKeeper.of(session).line_written.connect(_on_libreta_line)
	LibretaKeeper.of(session).taken_up.connect(_put_cut_by)
	if not _going_on.is_empty():
		LibretaKeeper.of(session).kept_read = _going_on["state"].get(RunSnapshot.LIBRETA, {}).get(&"read_before")
	# first-voices: the run's standing NPCs (Ramón on the first reef).
	NpcKeeper.attach(travel)
	# recetas-de-oficio: the run's found pages (the mechanic's page beside the first empty raft).
	FoundPages.attach(travel)
	# el-diario-y-el-sobre: reading a found text from the inventory (its pages on the reader's card).
	Lectura.attach(travel)
	# botella-al-mar: the run's bottle and the wreck it points to on the next island.
	BotellaKeeper.attach(travel)
	# los-rumbos: the arrow post where the party sets its heading at a fork ahead.
	RumboKeeper.attach(travel)
	var routes := session.get_node(^"Routes") as IslandRoutes
	routes.route_started.connect(_on_route_started)
	routes.progress_received.connect(_on_progress_received)
	if not as_client:
		island.place_pickups(session)


func _enter_run() -> void:
	_joining = false
	_rematch_lobby = false
	if flow == Flow.RUN:
		return
	turn_page(true)
	_close_screen()
	flow = Flow.RUN
	_sat_down_s = clock.call()
	play_shell_music(Flow.RUN)
	menu_sounds.trip_begins()
	if not _run_age_heard:
		_run_started_s = clock.call()
	# The host owns the clock; a client runs its own between the host's resyncs (receive_sky)
	# without restarting the day or rolling weather.
	if session.multiplayer.is_server():
		# squall-pressure: the run seed picks when squalls break, and the islands reached how fast.
		var weather_seed: Variant = session.world_state.get("run_seed", 0)
		WeatherManager.start(RUN_START_TIME_S, weather_seed if weather_seed is int else 0)
		if travel != null:
			WeatherManager.sky.weather.islands_source = travel.get.bind(&"islands_reached")
			# el-alisio: the island the run is on weighs the phase roll (the trade wind's reef mornings).
			WeatherManager.sky.weather.family_source = travel.chain_family
	else:
		WeatherManager.follow()
	tint = TINT_SCENE.instantiate() as DayNightTint
	_world.add_child(tint)
	# la-chismosa: the night is dark away from light on this peer's screen (drawing only).
	tint.add_child(NightDarkness.make(session))
	# las-noventa-millas: Key West's glow on the north edge over the final bar (drawing only).
	tint.add_child(KeyWestGlow.make(session, travel.chain_family if travel != null else Callable()))
	hud = HUD_SCENE.instantiate() as RunHud
	hud.world_view = world_view
	add_child(hud)
	hud.bind(session, session.multiplayer.get_unique_id(), session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
	LibretaKeeper.of(session).open(hud)
	NpcKeeper.of(session).open(hud)
	# The run menu (run-menu design D1): its Ajustes saves into these settings, and "Abandonar"
	# leaves as "Volver al inicio" does, for every role (design D5). Deferred: the menu is freed
	# with the HUD.
	var menu: PauseMenu = hud.pause_menu
	menu.settings = settings
	menu.abandon_confirmed.connect(_abandon, CONNECT_DEFERRED)
	menu.leave_confirmed.connect(_leave_for_later, CONNECT_DEFERRED)
	menu.display_changed.connect(_on_display_changed)
	menu.comfort_changed.connect(apply_comfort)
	menu.speech_changed.connect(apply_speech)
	menu.language_changed.connect(apply_language)
	menu.keys_changed.connect(apply_keys)
	menu.volume_changed.connect(apply_volume)
	# sound-pass: this peer's cues; freed with the HUD, which lets the run's loops go out when the run ends.
	var sounds := RunSounds.new()
	hud.add_child(sounds)
	sounds.bind(session, session.multiplayer.get_unique_id(), hud.needle)
	hud.lure_watch.told.connect(sounds.guard.told)
	hud.meters.gains_told = sounds.gains.has_meters
	# la-musica: the Músico's song for this peer's player; freed with the HUD.
	var song_music := SaborMusic.new()
	hud.add_child(song_music)
	song_music.bind(session, session.multiplayer.get_unique_id())
	# patrol-sounds: this peer's landing steps and its own Pisadas; freed with the HUD.
	var patrol_cues := PatrolCues.new()
	hud.add_child(patrol_cues)
	patrol_cues.bind(session, session.multiplayer.get_unique_id())
	# la-bulla: this peer's creature voices, swings, puffs, boss, sightings and stove; freed with the HUD.
	var creature_sounds := CreatureSounds.new()
	hud.add_child(creature_sounds)
	creature_sounds.bind(session, session.multiplayer.get_unique_id())
	# el-griterio: this peer's swell, people's calls, boatman's motor, rites, smoke and trades; freed with
	# the HUD.
	var world_sounds := WorldSounds.new()
	hud.add_child(world_sounds)
	world_sounds.bind(session, session.multiplayer.get_unique_id())
	# la-balsa-suena: the vessel this peer's player rides, and what its riders do aboard; freed with the HUD.
	var sea_sounds := SeaSounds.new()
	hud.add_child(sea_sounds)
	sea_sounds.bind(session, session.multiplayer.get_unique_id())
	# lo-que-trae-la-mar: what the sea brings to that crossing; freed with the HUD.
	var sea_signs := SeaSigns.new()
	hud.add_child(sea_signs)
	sea_signs.bind(session, session.multiplayer.get_unique_id())
	# la-candela-y-el-ciclon: the island's fires, storm, lightning, palms and wells; freed with the HUD.
	var island_sounds := IslandSounds.new()
	hud.add_child(island_sounds)
	island_sounds.bind(session, session.multiplayer.get_unique_id())
	# las-manos-suenan: what the players' hands and bodies do ashore; freed with the HUD.
	var hand_sounds := HandSounds.new()
	hud.add_child(hand_sounds)
	hand_sounds.bind(session, session.multiplayer.get_unique_id(), hud.prompt, hud.strip)
	hud.worn_watch.blown_off.connect(hand_sounds.hat_gone)
	# un-no-tambien-se-oye: a press that got a no, and what whoever helps from afar asks for (never solo).
	hud.said_no.connect(hand_sounds.refused)
	var anima_keys := hud.get_node_or_null(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	if anima_keys != null:
		anima_keys.asks.connect(hand_sounds.anima_asked)
	# los-avisos: what goes wrong and what goes right with this peer's player and their party; freed with the HUD.
	var alarm_sounds := AlarmSounds.new()
	hud.add_child(alarm_sounds)
	alarm_sounds.bind(session, session.multiplayer.get_unique_id(), hud.journey_row)
	# la-guardia-y-los-bichos: the hunt as this peer's player hears it; freed with the HUD.
	var guard_sounds := GuardSounds.new()
	hud.add_child(guard_sounds)
	guard_sounds.bind(session, session.multiplayer.get_unique_id())
	# los-pasos-ajenos: everybody else's steps, and whoever sleeps; freed with the HUD.
	var company_sounds := CompanySounds.new()
	hud.add_child(company_sounds)
	company_sounds.bind(session, session.multiplayer.get_unique_id())
	# los-rincones: the small things of an island, what is put on, and the name of the next act; freed with the HUD.
	var corner_sounds := CornerSounds.new()
	hud.add_child(corner_sounds)
	corner_sounds.bind(session, session.multiplayer.get_unique_id(), hud.journey_row)
	# el-mando-tiembla: the gamepad in hand shakes with what happens to its player; freed with the HUD.
	hud.add_child(PadShake.new())
	# danger-music: this peer's danger stem and patrol layer; freed with the HUD.
	var danger_music := DangerMusic.new()
	hud.add_child(danger_music)
	danger_music.bind(session, session.multiplayer.get_unique_id())
	# la-vitrola: the calm music of the run, a tune at a time under every other; freed with the HUD.
	var vitrola := Vitrola.new()
	if travel != null:
		vitrola.family_source = travel.chain_family
		vitrola.run_source = _run_number
	hud.add_child(vitrola)
	vitrola.bind(session, session.multiplayer.get_unique_id())
	# work-wobble: this peer's work tells (wobble, chips, tick), drawn in the world; freed with the tint.
	var work_fx := WorkFx.new()
	tint.add_child(work_fx)
	work_fx.bind(session, session.multiplayer.get_unique_id(), hud.prompt)
	# radio-de-faena: this peer's work radio, by day while somebody works near camp; freed with the HUD.
	var radio := WorkRadio.new()
	radio.danger_state = danger_music.state
	radio.patrol_source = danger_music.patrol_level
	hud.add_child(radio)
	radio.bind(session, session.multiplayer.get_unique_id())
	work_fx.ticked.connect(radio.note_work)
	# el-monte-suena: this peer's surf, inland and lagoon beds, from the ground around its player.
	var monte := MonteAmbience.new()
	if travel != null:
		monte.island_source = func() -> Array[StringName]: return [travel.history.current_id(), travel.chain_variant()]
	hud.add_child(monte)
	monte.bind(session, session.multiplayer.get_unique_id())


# otra-conga: which run of this install's this is, from 1, by its own profile.
func _run_number() -> int:
	var libreta := LibretaKeeper.of(session)
	return libreta.perfil.run_number(RunKind.run_id(session)) if libreta != null else 1


# Host, una-sola-cuenta: seconds since the run began, under 0 with no run under way: nothing to tell.
# (A clock sent as the summary went up said 0, and a client yet to make its own read a run of no length.)
func _run_age() -> float:
	return maxf(clock.call() - _run_started_s, 0.0) if flow == Flow.RUN else -1.0


## en-la-mano: nobody played for `seconds` (a phone away with a call): they are no part of the run's length. Only
## whoever keeps that length may say so: a client reads the host's.
func leave_out(seconds: float) -> void:
	if session != null and session.multiplayer.is_server():
		_run_started_s += seconds


# Client: the run began when the host says it did, so a player who joined later or loaded slower reads
# the same length on the summary.
func _on_run_age(seconds: float) -> void:
	_run_age_heard = true
	_run_started_s = clock.call() - seconds


# la-experiencia: a joiner hears the host's level and puts it on the players it already holds.
func _on_world_state(state: Dictionary) -> void:
	var level: Variant = state.get(Experiencia.STATE_KEY, 0)
	GameState.experiencia_level = Experiencia.clamp_level(level if level is int else 0)
	# aunque-se-vaya-la-luz: and how far the party had sailed before they came.
	sea_mile = maxi(sea_mile, clampi(state.get(CoopSession.SEA_MILE_KEY, 0), 0, Journey.total_miles()))
	if session == null:
		return
	for peer_id: int in session.peer_ids():
		Experiencia.apply_to(session.body(peer_id))


# el-cuerpo-no-se-repite: a new run takes the place of the one kept in `save`. What was read in that one is in the
# profile since it was left (RunSaveKeeper.leave), unless it was cut short, by a crash or a power cut.
func _read_before(save: RunSave, perfil: Perfil) -> void:
	var kept: Dictionary = _kept_in(save)
	var heard: PackedStringArray = kept.get("now", {}).get("heard", PackedStringArray())
	if not heard.is_empty() and kept["open"]:
		perfil.keep_heard(heard)
		perfil.save()


# en-la-cosa: whoever was met in the run kept in `save`, which a new one replaces, was met, however it was left.
func _count_met(save: RunSave, perfil: Perfil) -> void:
	var kept: Dictionary = _kept_in(save)
	var people: PackedStringArray = kept.get("now", {}).get("people", PackedStringArray())
	# Another window may be playing it still: that one counts them as its run ends, and a count is not to be kept twice.
	if save.in_use(kept):
		people.clear()
	for id: String in people:
		if Conocidos.remembers(StringName(id)):
			perfil.add_count(Conocidos.COUNT_KEY % id)
	if not people.is_empty():
		perfil.save()


# Freed at once, before the peer is closed: closing a peer under live synchronizers logs
# engine errors.
func _end_run() -> void:
	# tu-parte-del-viaje: a guest who leaves a run, or loses it, finds their part of it if they come back.
	var libreta := LibretaKeeper.of(session)
	if libreta != null:
		libreta.put_aside()
	_close_away()
	GameState.experiencia_level = 0
	WeatherManager.stop()
	# The pause menu may have paused the tree under the summary.
	get_tree().paused = false
	# travel-fade: a fade a feature was holding over this run goes with it.
	if fade != null:
		fade.release()
	if tint != null:
		tint.free()
		tint = null
	if hud != null:
		hud.free()
		hud = null
	travel = null
	crossings.clear()
	crossing_results.clear()
	sea_mile = 0
	_giving_up = false
	if session != null:
		session.free()
		session = null
	if island != null:
		island.free()
		island = null


# cual-es-cual, the host: the colour of everybody who is in the run, for the next time: as it begins and as somebody
# comes into it, for a window that is closed or a phone that ends the game tells nobody.
func _remember_crew() -> void:
	var before: Dictionary[String, int] = settings.crew.duplicate()
	for peer_id: int in session.peer_ids():
		if peer_id != CoopSession.HOST_ID:
			settings.remember_seat(session.player_id_of(peer_id), session.body(peer_id).look_slot)
	if settings.crew != before or settings.crew.keys() != before.keys():
		settings.save()


func _on_removal_recorded(_peer_id: int, _player_name: String) -> void:
	_check_run_over()


func _on_player_spawned(_peer_id: int, body: PlayerBody) -> void:
	body.meters.died.connect(_on_player_died.bind(body))
	# la-experiencia: the run's easing on this player's meters (only the host's meters tick).
	Experiencia.apply_to(body)
	# The camera stays over the island, never past its edge.
	IslandArrival.fit_camera(body, island.bounds)
	if flow == Flow.RUN and multiplayer.is_server():
		_remember_crew()
	# recetas-de-oficio: this peer's own player plays the background this install saved.
	if _peer_id == multiplayer.get_unique_id():
		apply_own_look()
		_choose_oficio(body)
		# en-la-cosa: a lobby opened over a kept run and left again took nobody's place. A run that begins does, and its
		# player comes into it knowing who they met in the one before.
		if not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer) and multiplayer.is_server() and _going_on.is_empty() and saves_runs():
			_count_met(group_save(), Perfil.load_from(Perfil.path_beside(settings_path)))
		# los-recuerdos: this peer's player brings the keepsakes its profile chose.
		var recuerdos := RecuerdosKeeper.of(session)
		if recuerdos != null:
			recuerdos.bring(body)


func _on_player_died(fell: PlayerBody) -> void:
	_died_at_s = clock.call()
	_check_run_over(fell)


# cada-cosa-a-su-hora: seconds that the bells of the last death still ring. A run may end long after it, as a friend
# lands, or as one whose line fell is taken out of it.
func _bells_left_s() -> float:
	return maxf(SummaryScreen.BELLS_S - (float(clock.call()) - _died_at_s), 0.0)


# recetas-de-oficio: a rejoined player asks the host again, and hears what its body is and learned.
func _on_player_rebound(_old_peer: int, new_peer: int, body: PlayerBody) -> void:
	if new_peer == multiplayer.get_unique_id():
		apply_own_look()
		_choose_oficio(body)
		# tu-parte-del-viaje: what they learned in it is still theirs at the end.
		var recuerdos := RecuerdosKeeper.of(session)
		if recuerdos != null:
			recuerdos.watch(body)


func _choose_oficio(body: PlayerBody) -> void:
	var oficio := Oficio.of(body)
	if oficio != null:
		oficio.choose(settings.background_id if _going_on.is_empty() else _going_on["state"][RunSnapshot.PLAYER][&"background_id"])


# The riders of a started route enter the crossing on every peer; it keeps the run open until it
# ends.
func _on_route_started(route_id: StringName, peer_ids: Array[int]) -> void:
	var routes := session.get_node(^"Routes") as IslandRoutes
	var route := GameState.content.get_entry(&"routes", route_id) as RouteData
	if route == null:
		return
	var integrity: float = routes.departure_integrity.get(route_id, float(route.vessel_integrity))
	var fitted: Array[StringName] = []
	fitted.assign(routes.departure_fittings.get(route_id, []))
	# fogon-a-bordo: the raft's stove and its pot go aboard (the host's; empty on a client).
	var stove_state: Dictionary = routes.departure_stove.get(route_id, {})
	# la-jefa-avisa: the tiger that heard this raft leave follows it out (the host's; 0 on a client).
	var tiger_hit: float = routes.departure_ram.get(route_id, 0.0)
	# la-misma-mar: the run's seed deals this sea.
	var dice: RandomNumberGenerator = null
	if session.multiplayer.is_server():
		dice = SeaDice.for_launch(session.run_record, travel.run_seed(), travel.journey_index(), route_id, another_sea)
	var crossing := Crossing.launch(session, route, peer_ids, integrity, DataEnums.DistanceBand.COAST, dice, fitted, stove_state, tiger_hit)
	# la-fauna-del-cruce: the creatures ride along by how far out the island left is.
	CrossingCreatures.attach(crossing, island.layout.chain_family, CrossingCreatures.band_for_island(island.journey_index, Journey.data().islands.size()))
	crossing.ended.connect(_on_crossing_ended.bind(crossing))
	crossings.append(crossing)
	# travel-fade: this peer's own launch is a fade, not a cut. The crossing already runs under it.
	if peer_ids.has(session.multiplayer.get_unique_id()):
		fade.cover(fade.tuning.travel_color)
	elif hud != null:
		hud.tell_who_left(peer_ids)
	_check_run_over()


# A joiner (crossing-late-join): the crossings under way it restored are followed like launched
# ones, and riders whose crossing ended before the join leave play here too.
func _on_progress_received(restored: Array[Crossing]) -> void:
	for crossing: Crossing in restored:
		if not crossings.has(crossing):
			crossing.ended.connect(_on_crossing_ended.bind(crossing))
			crossings.append(crossing)
	var routes := session.get_node(^"Routes") as IslandRoutes
	for peer_id: int in routes.departed:
		var rider := session.body(peer_id)
		if rider != null and not _in_crossing(peer_id):
			IslandArrival.hold(rider)
	_check_run_over()


# The riders wait out of play on the shore; the island keeper loads the next island once nobody
# else is playing (or the run ends if there is none).
func _on_crossing_ended(finished: CrossingResult, crossing: Crossing) -> void:
	crossings.erase(crossing)
	crossing_results.append(finished)
	# los-recuerdos: a crossing this peer's player finished alive counts toward a keepsake.
	var recuerdos := RecuerdosKeeper.of(session) if session != null else null
	if recuerdos != null:
		recuerdos.crossed(finished)
	# travel-fade: this peer's own crossing ending is a fade; the island after it joins the same one.
	# el-cocodrilo-se-queda: not once the run is over (a death at sea), when the summary is on show.
	if flow == Flow.RUN and session != null and finished.riders.has(session.multiplayer.get_unique_id()):
		fade.cover(fade.tuning.travel_color)
	if session != null:
		# hasta-donde-llegaste: before the party moves on, while the miles are still this island's.
		sea_mile = maxi(sea_mile, travel.mile_at_sea(crossing.progress()))
		if session.multiplayer.is_server():
			session.world_state[CoopSession.SEA_MILE_KEY] = sea_mile
		travel.crossing_ended(finished)
		if hud != null and not finished.caught:
			hud.friends_across(finished.riders.keys())
	crossing.queue_free()
	_check_run_over()


# Whether `peer_id` rides a crossing this shell follows (crossing-late-join).
func _in_crossing(peer_id: int) -> bool:
	for node: Node in crossings:
		if is_instance_valid(node) and (node as Crossing).peers().has(peer_id):
			return true
	return false


# a-oscuras-se-carga: whether the travel fade has yet to cover the screen, which begins here for a host who did not
# ride (a dead one, whose party has just crossed).
func _is_dimming() -> bool:
	if not covers_loads:
		return false
	if not fade.is_busy():
		fade.cover(fade.tuning.travel_color)
	return fade.phase == ScreenFade.Phase.OUT


# a-oscuras-se-carga: on a friend's screen, whether the whole party has left and the host's word of the next island is
# still on its way (it waits for its own dark first). The host builds the island itself and never asks.
func _is_island_to_come() -> bool:
	return flow == Flow.RUN and session != null and travel != null and not session.run_over \
			and not session.multiplayer.is_server() and travel.check() == IslandTravel.Outcome.TRAVEL


# The next island is live: this is its node and its routes now.
func _on_island_loaded(loaded: SandbarIsland) -> void:
	island = loaded
	# cruce-sin-nadie: a crossing whose last rider died at sea goes with the island it left, and never ends.
	crossings.clear()
	# travel-fade: the island is already built and live; the fade only brings its picture in.
	fade.cover(fade.tuning.travel_color)
	var routes := session.get_node(^"Routes") as IslandRoutes
	routes.route_started.connect(_on_route_started)
	routes.progress_received.connect(_on_progress_received)
	_offer_a_stop()


# el-que-se-va-primero: whoever has played for a good while hears, as an island begins, that this is where a
# stop costs nothing. Once for each such while, and after the arrival's own lines.
func _offer_a_stop() -> void:
	if flow != Flow.RUN or not saves_runs() or clock.call() - _sat_down_s < STOP_AFTER_S:
		return
	# cinco-dias-despues: a second window whose run is not in the file has nothing "saved up to here".
	var saving := RunSaveKeeper.of(session)
	if session.multiplayer.is_server() and (saving == null or saving.waits()):
		return
	_sat_down_s = clock.call()
	var stopping: CoopSession = session
	await get_tree().create_timer(STOP_WAITS_S).timeout
	if is_instance_valid(stopping) and stopping == session and flow == Flow.RUN and hud != null:
		hud.notice.show_line(STOP_HERE if session.multiplayer.is_server() else STOP_HERE_GUEST, STOP_SHOWS_S, HudNotice.Priority.NEWS)


# The run ends when nobody is left playing and no island is next: every player is dead, or has
# left by a route on an island that names no next one. A dropped player keeps it open until they
# are removed (they may come back); the removal checks again.
# de-una-pantalla-a-otra: `fell` is whoever has just died, when that is why it is asked.
func _check_run_over(fell: PlayerBody = null) -> void:
	if flow != Flow.RUN or session == null:
		return
	if travel.check() != IslandTravel.Outcome.OVER:
		return
	# Before the summary is made, which takes its time: the bells ring meanwhile.
	var bells_s: float = _bells_left_s()
	var solo: bool = session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer
	session.run_over = true
	# aunque-se-vaya-la-luz: nor does the raft sail on behind the summary: whoever comes back to it reads this mile.
	for node: Node in crossings:
		if is_instance_valid(node):
			node.set_physics_process(false)
	var made: RunSummary = _collect()
	made.bells_s = bells_s
	if not solo and session.multiplayer.is_server():
		_party_runs += 1
		_party_mile = maxi(_party_mile, made.mile)
		_party_landings += int(travel.landed)
	LibretaKeeper.close(session, made)
	# el-estrecho: the ending and its handwritten scene.
	var tellings: Variant = session.world_state.get(Finales.TELLINGS_KEY, 0)
	EndingScene.fill(made, travel.devuelto, GameState.content, CoopSession.locale_of(session), tellings if tellings is int else 0, Finales.landed_before(session.world_state.get(CoopSession.LANDED_KEY)))
	# lo-ganado: the ending read is kept, then the summary says what is closest now.
	var libreta := LibretaKeeper.of(session)
	var run_perfil: Perfil = libreta.perfil if libreta != null else Perfil.load_from(Perfil.path_beside(settings_path))
	Finales.close_run(run_perfil, made)
	# que-viaje-es: a run that does not count moves no goal and names none; its words are saved all the same.
	if made.counted:
		# algo-que-querer: whose turn it is, once all this run won is known.
		Recuerdos.turn_goal(run_perfil)
	run_perfil.save()
	if made.counted:
		made.name_next(Recuerdos.closest(run_perfil))
	made.unsaved = run_perfil.unsaved
	# la-pausa-larga: a run that ended is not one to go on with (aunque-se-vaya-la-luz: said only now that
	# the profile has it).
	var saving := RunSaveKeeper.of(session)
	if saving != null:
		saving.ended(run_perfil)
	# travel-fade: white for this peer's landing, black for every other ending. The summary is
	# already up under it.
	# de-una-pantalla-a-otra: any end but a landing holds its last moment for a breath first, and a death closes, on
	# every screen, on the last one to fall.
	if made.ending:
		fade.cover(fade.ending_colour(true))
	elif fell != null and not travel.devuelto:
		fade.close_on(fade.ending_colour(false), _middle_of.bind(fell.get_instance_id()))
	else:
		fade.cover_ending(fade.ending_colour(false))
	WeatherManager.stop()
	# The HUD (and its pause menu) goes with the run: nothing under the summary can pause it. It
	# stops taking input first, so no key reaches it in the frame before it is freed (inventory-hud).
	if hud != null:
		hud.set_screen_shown(true)
		hud.queue_free()
		hud = null
	var hosting: bool = not solo and session.multiplayer.is_server()
	made.guest = not solo and not hosting
	var summary := _show(SUMMARY_SCENE, Flow.SUMMARY) as SummaryScreen
	# Solo starts again alone; a co-op host starts a rematch; a client waits for the host. The
	# heading reads this peer's own fate, and the 0.8 s gate runs on the shell's clock.
	summary.clock = clock
	# The run's own profile object: a keeper still standing behind the summary never saves over it. al-bote:
	# before the summary shows, so a client's focus is on what they won and not on the way out.
	summary.perfil = run_perfil
	if turns_pages():
		summary.turn_page = turn_page
	if turns_pages() or fade.phase == ScreenFade.Phase.CLOSE:
		summary.in_the_dark = fade.is_dark
	if fade.phase == ScreenFade.Phase.CLOSE:
		summary.stay_unseen(fade.uncovering)
		# Nobody's last words are cut by the edge of the dark, nor the crossing's own bar and lines.
		get_tree().call_group(SpeechBubble.GROUP, &"hide")
		get_tree().call_group(BossBar.GROUP, &"hide")
		for crossing: Node in crossings:
			if is_instance_valid(crossing) and crossing.has_node(^"Hud"):
				(crossing.get_node(^"Hud") as CanvasLayer).hide()
	summary.show_summary(made, "Otra vez" if solo or hosting else "", session.multiplayer.get_unique_id())
	if not solo and not hosting:
		summary.show_waiting_for_host()
		summary.raft_changed.connect(_on_raft_changed)
	# antes-de-zarpar: a lone player goes again with no lobby in between, so the summary has its windows.
	if solo:
		summary.settings = settings
	summary.home_requested.connect(back_to_title)
	summary.restart_requested.connect(_load.bind(_restart_solo) if solo else (_rematch if hosting else _to_the_boat))


func _collect() -> RunSummary:
	var made := RunSummary.collect(session, travel.islands_reached, WeatherManager.sky.clock.day,
			clock.call() - _run_started_s, death_lines, GameState.content, arrival_lines)
	made.mile = _furthest_mile()
	return made


# aunque-se-caiga: a guest's run may go on without them (its host was lost, or they leave it). What it was worth to
# them is counted now, while it stands; the run's end takes its place if they come back into it. The summary shows on
# their way to the title. irse-tambien-cuenta: a run given up counts the same, for good. Nothing for a run hardly
# begun: the first island with the player alive.
func _add_up_cut(by: RunSummary.CutBy) -> void:
	if _cut != null:
		return
	var libreta := LibretaKeeper.of(session)
	var body: PlayerBody = _own_body()
	if libreta == null or body == null or not libreta.counts_now():
		return
	# As it is, for the way back.
	libreta.put_aside()
	_cut = _collect()
	_cut_peer = session.peer_of(body)
	_cut.cut_short(by, _cut_peer)
	_cut.returns_next = _returns_next(body)
	_cut.last_one = by == RunSummary.CutBy.LEAVING and not body.meters.dead and not session.others_play_on(_cut_peer)
	# Only who hosts gives a run up, a lone player too. The connection may be gone, so it is not asked.
	_cut.guest = by != RunSummary.CutBy.GIVING_UP
	_cut_alone = session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer
	libreta.close_run(_cut)
	_cut_perfil = libreta.perfil


func _own_body() -> PlayerBody:
	var recuerdos := RecuerdosKeeper.of(session)
	return recuerdos.own_body() if recuerdos != null else null


# el-que-vuelve: as the HUD tells it to whoever watches.
func _returns_next(body: PlayerBody) -> bool:
	return ComeBack.waits(body) and ComeBack.has_landing(session)


# aunque-se-caiga: they are not going back, and the run is gone: what it was worth.
func _show_cut() -> void:
	var made: RunSummary = _cut
	_cut = null
	made.bells_s = _bells_left_s()
	var summary := _show(SUMMARY_SCENE, Flow.SUMMARY) as SummaryScreen
	# There is no run behind this one.
	_backdrop.visible = true
	summary.clock = clock
	if turns_pages():
		summary.turn_page = turn_page
		summary.in_the_dark = fade.is_dark
	summary.perfil = _cut_perfil
	# They may have been in a lobby since, and spent some there.
	summary.perfil.refresh()
	made.count_points_left(summary.perfil)
	Recuerdos.turn_goal(summary.perfil)
	made.name_next(Recuerdos.closest(summary.perfil))
	summary.perfil.keep_read(made.unread_lines)
	summary.perfil.save()
	made.unsaved = summary.perfil.unsaved
	var dead: bool = made.entries.any(func(entry: Dictionary) -> bool: return entry["peer"] == _cut_peer and entry["dead"])
	var may_go_back: bool = made.goes_on() and (not dead or made.returns_next)
	summary.home_requested.connect(_back_to_join if may_go_back else back_to_title)
	if made.cut_by != RunSummary.CutBy.GIVING_UP:
		summary.show_summary(made, "", _cut_peer)
		var leaving: String = SummaryScreen.LEFT_LAST_NOTE if made.last_one else SummaryScreen.LEFT_NOTE
		match made.cut_by:
			RunSummary.CutBy.LEAVING:
				summary.show_host_left(leaving)
			RunSummary.CutBy.CALLED_OFF:
				summary.show_host_left(SummaryScreen.CALLED_OFF_NOTE)
			RunSummary.CutBy.SAVED:
				summary.show_host_left(HostLostScreen.dead_line(SummaryScreen.SAVED_NOTE_DEAD, made.returns_next) if dead else SummaryScreen.SAVED_NOTE)
			_:
				summary.show_host_left(HostLostScreen.dead_line(SummaryScreen.CUT_NOTE_DEAD, made.returns_next) if dead else SummaryScreen.CUT_NOTE)
		return
	summary.show_summary(made, "Otra vez" if _cut_alone else "", _cut_peer)
	if _cut_alone:
		summary.settings = settings
		summary.restart_requested.connect(_load.bind(_restart_solo))


# a-las-claras: the title, on the way back into the run this guest has just read about.
func _back_to_join() -> void:
	back_to_title()
	if screen is TitleScreen:
		(screen as TitleScreen).point_at_join()


# aunque-se-caiga: a guest is in a run again. In the one they lost, its end tells what nobody has read yet.
func _put_cut_by() -> void:
	var libreta := LibretaKeeper.of(session)
	# irse-tambien-cuenta: a count the disk never took was not paid, and that end pays it all.
	var counted: bool = _cut_perfil != null and not _cut_perfil.unsaved
	if _cut != null and counted and GuestBook.fits(travel, libreta.perfil.guest_run):
		libreta.unread = _cut
	# Another run will not pay it.
	if _cut_perfil != null and _cut_perfil.run_key != RunKind.run_id(session):
		_save_cut()
	_cut = null
	_cut_perfil = null


# irse-tambien-cuenta: that summary is left. No run stands behind it to save its profile once more, on a disk that was
# full and may have room by now. The run's file goes only once the profile has it (_kept_in).
func _close_cut() -> void:
	_save_cut()
	_cut_perfil = null


func _save_cut() -> void:
	if _cut_perfil != null and _cut_perfil.unsaved:
		_cut_perfil.save()


# de-una-pantalla-a-otra: where the middle of the player `body_id` is on this screen, INF once they are gone.
func _middle_of(body_id: int) -> Vector2:
	var body := instance_from_id(body_id) as PlayerBody
	if body == null or not body.is_inside_tree():
		return Vector2.INF
	return world_view.get_global_transform() * (body.get_global_transform_with_canvas().origin + MIDDLE_PX)


# hasta-donde-llegaste: how far from Cuba this run got: its last island or, further out, the sea it was
# sailing or had sailed (a party sent back by a cutter had been that far). The run may end with a crossing
# still under way: the last player died aboard.
func _furthest_mile() -> int:
	if travel.landed:
		return Journey.total_miles()
	var furthest: int = maxi(sea_mile, Journey.mile_at(travel.islands_reached))
	for node: Node in crossings:
		if is_instance_valid(node):
			furthest = maxi(furthest, travel.mile_at_sea((node as Crossing).progress()))
	# aunque-se-vaya-la-luz: the far shore is only for whoever lands: a last crossing cut short rounds up to it.
	return mini(furthest, Journey.total_miles() - 1)


# travel-fade: an island's own libreta line (never a note about someone met) on the covered screen.
func _on_libreta_line(entry: Dictionary) -> void:
	if entry.has("note") or session == null:
		return
	var locale: String = CoopSession.locale_of(session)
	fade.set_line(Libreta.header(entry, locale), Libreta.text(entry, locale))


## computadora-que-no-da: whether somebody plays a run and looks at it, so that how fast it draws says how fast this
## computer is. A load, a fade and a night slept through take what they take.
func is_played() -> bool:
	return flow == Flow.RUN and is_instance_valid(hud) and not hud.pause_menu.visible and not _looks_away \
			and not load_wait.is_up() and not fade.is_busy() and Engine.time_scale <= 1.0


func _process(delta: float) -> void:
	# With no screen nothing is drawn.
	if not framed and DisplayServer.get_name() != "headless":
		spare.picture(self, delta, Time.get_ticks_usec(), is_played())
	# In a party's run menu, which stops nothing, the pointer stays as it does in every other menu.
	pointer.in_run = flow == Flow.RUN and not (is_instance_valid(hud) and hud.pause_menu.visible)
	# travel-fade "No blend behind a fade": the day's tint is never seen mid-blend as a fade clears.
	if tint != null and fade != null and fade.is_opaque():
		tint.snap()
	# guardar-sin-tirones: read at leisure here, not all at once as the first run ends.
	if flow != Flow.RUN:
		Pinta.read_one()


## What this peer's rider sees while waiting on the shore after their crossing ended: who is still
## playing, a disconnected one marked (escape-routes "Split parties"). "" for anyone not waiting there.
static func waiting_text(run_session: CoopSession) -> String:
	return RouteStay.waiting_line(run_session, run_session.multiplayer.get_unique_id())


func _show(scene: PackedScene, next: Flow) -> Control:
	_close_screen()
	play_shell_music(next)
	screen = scene.instantiate() as Control
	_backdrop.visible = next != Flow.TITLE and next != Flow.SUMMARY
	_screens.add_child(screen)
	flow = next
	return screen


## la-musica: the title's loop under every menu (title, join, Ajustes, credits, controls,
## Recuerdos, the host-lost window), silent in a run and under the summary; the endings' themes
## silent everywhere but the summary, which starts its own. con-otra-melodia: the lobby has a loop of its own, and the two
## cross by their fades, which are as long as each other.
func play_shell_music(next: Flow) -> void:
	var bank: SoundBank = AudioManager.bank
	if bank == null:
		return
	var here: StringName = &""
	if next == Flow.LOBBY and not bank.lobby_music.is_empty():
		here = bank.lobby_music
	elif next != Flow.RUN and next != Flow.SUMMARY:
		here = bank.title_music
	for id: StringName in bank.shell_music():
		if next != Flow.SUMMARY or id == bank.title_music or id == bank.lobby_music:
			AudioManager.set_loop_level(id, 1.0 if id == here else 0.0)


func _close_screen() -> void:
	if screen != null:
		# A screen on its way out keeps no focus: a text field it held (the first-launch name)
		# would otherwise read as typing until it is freed (run-menu design D7).
		var focused: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
		if focused != null and screen.is_ancestor_of(focused):
			focused.release_focus()
		screen.queue_free()
		screen = null
	_backdrop.visible = false


func _ticks_s() -> float:
	return Time.get_ticks_usec() / 1000000.0


# A fresh seed for a run. Never 0: seed 0 keeps the handmade islands exactly as drawn (los-parajes),
# which only tests and the dev scenes ask for.
func _roll_seed() -> int:
	var rolled: int = randi()
	return rolled if rolled != 0 else 1
