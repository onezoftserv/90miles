class_name RestKeeper
extends Node
## rest-and-sleep: the island's rest, on every peer (survival-meters "La siesta" and "Sleeping the
## night", weather-daynight "The night goes faster while the party sleeps", coop-networking "Rest
## on every peer"). The island adds it to the session in `furnish`, at the same path on each peer,
## so it goes with the island's furniture when the party travels; there is none at sea.
##
## The host decides everything. A peer presses the rest button and its request arrives here; the
## host lets the player lie down or answers with one line why not. A siesta (midday, in shade)
## gives energy back and costs extra thirst. At night, by a lit fire or under a roof, the player
## sleeps, and while every living player on the island sleeps the host's whole simulation runs
## `sleep_rate` times faster (one switch, `rate_sink`: the clock, the weather, the raid's countdown,
## the patrols, the fires and the meters all run on the same faster time, so nothing jumps and
## nothing is skipped). A raid's warning or a squad's landing wakes every sleeper; a hit, an empty
## thirst, a dead fire or any press of their own wakes one. Dawn wakes them all.
##
## el-sueno-cunde (survival-meters "Sleeping the night"): energy comes back every second of lying down
## (`sleep_energy_per_s` asleep, `siesta_energy_per_s` in a siesta or waiting) and stays, however short the
## rest was and whatever ended it; dawn pays nothing on top. The eyes-closed screen shows the bar filling.
##
## Each peer draws its own player's closed eyes with the ScreenFade and the RestOverlay (con-un-ojo-abierto:
## closed only once the whole party rests; until then they see the island), and a mark
## over every resting body. Drawing never changes what the host does.
##
## la-cama (survival-meters "A day in the family's bed"): a bed (a POI's BedData, stood as a Bed) lies a
## player down at any hour, in a fourth state, BED, once the host lets them (`lie_in_bed`): not while
## the island's hurricane is warned or blowing, under a threat, or with an empty thirst. They sleep until
## they have slept the bed's whole day (its `day_s` of the clock, added up over the stay), cared for
## (their thirst and hunger hold: the body's MeterContext), and then the host restores everything on
## their body (`SurvivalMeters.restore_all`) and gets them up. They count as asleep for the faster pace.
##
## el-domino (survival-meters "A night at the dominoes table"): a fifth state, DOMINO, is a player at the
## dominoes table, seated by the island's DominoNight (`sit_at_table`). They stand still, awake, and
## count as asleep for the faster pace, but sleep none of the night: the host counts the seconds the table
## plays apart (`played_s`). Nobody leaves mid-game: whatever would wake one of them (their own press or
## move, a hit, an empty thirst, a threat) or no lit fire within reach ends the game for the whole table
## at once (`break_table`), each told why. Dawn ends it too: a game of a full night (`full_night_s`) is
## `full`. Either way the host emits `table_ended`; the keeper of the game pays for a full one. They are
## awake: their screen is not darkened, the table gives no energy and the night runs at its `table_rate`.
##
## la-espera (survival-meters "Waiting for the dark"): a sixth state, WAIT. When the raft is built, or
## la-otra-salida another way off is ready, and a patrol boat would see it launch by day
## (Objective.leaving_waits), a player in shade may lie down until
## the dark. It counts as asleep for the faster pace, as the siesta does, so a party with nothing left to
## do lets the day go by in seconds and pays the same thirst and hunger for it, and the body rests as in
## a siesta (el-sueno-cunde). It ends at nightfall, or as soon as the launch may go (a squall, fog), and by
## whatever wakes a sleeper; a thirst down to `wait_thirst_min` ends it too, before it hurts.
##
## aguantar-el-ciclon (survival-meters "Waiting out the hurricane"): the same state while the island's
## hurricane blows, on a cell that shelters from it (a roof, or a pit the sea has not reached): there is
## nothing to do under a roof for four minutes. The siesta and the night's sleep come first in their
## hours. When the storm passes, whoever was waiting it out or in a siesta gets up; a night's sleeper
## sleeps on.
##
## el-sueno-que-paga (survival-meters "What a night's sleep pays is said"): each peer knows how much of the
## night its own player slept (the host says so when they lie down, get up or join; the clock adds the
## rest), for the line dawn says. The hint says what lying down here gives now (SleepLines). A
## player out in the dark with no bed is told once a night how the night goes by. A sleeper whose last
## fire burns low, with wood on them to feed it, is woken in time to.
##
## te-sacude (survival-meters "A companion in trouble wakes the sleepers"): closed eyes hide the companions'
## badges, and a night that goes by in fifteen seconds is long enough for one with nothing to drink to die in.
## So while the whole party sleeps the host looks after them: one who runs dry shakes everybody awake, and once
## more when close to dying; one who dies all the same is told at once. Each time once: whoever lies down
## again knowing it sleeps on.

## Every peer: who rests changed (the party count with it).
signal rest_changed
## Host: `peer`'s player woke, and why (a Note).
signal woke(peer: int, why: int)
## This peer, lo-callado: its player was just shown the line of `note` (a Note), the same one again too.
signal noted(note: int)
## el-domino, host: the game at the table ended for `peers` (everyone who sat at it), already on their
## feet: `full` when dawn ended a game of at least a full night, false when it broke up or was short.
signal table_ended(peers: Array[int], full: bool)

enum State {
	AWAKE,
	SIESTA,
	SLEEP,
	## la-cama: asleep in a bed, at any hour (PlayerBody.REST_BED by value).
	BED,
	## el-domino: at the dominoes table, awake, at night (PlayerBody.REST_TABLE by value).
	DOMINO,
	## la-espera: lying in shade by day until the raft may launch.
	WAIT,
}

## Why a player could not lie down, or what woke them. Each has its line in hud_text.tres.
enum Note {
	NONE,
	NOT_TIME,
	NO_SHADE,
	NO_FIRE,
	THREAT,
	WET,
	THIRST,
	WOKE_THREAT,
	WOKE_HIT,
	WOKE_FIRE,
	WOKE_SIESTA,
	WOKE_DAWN,
	WOKE_RESTED,
	## la-cama: the bed refused while the island's hurricane is warned or blowing, and the waking after
	## a whole day in it.
	BED_STORM,
	WOKE_BED,
	## el-domino: why the dealer could not deal (a game already at the table, in the water, a threat, an
	## empty thirst, nobody to play with), the seat taken, and how the game ended (somebody got up or was
	## woken, the fire went out, dawn after a full game, dawn after a short one).
	TABLE_BUSY,
	TABLE_WET,
	TABLE_THREAT,
	TABLE_THIRST,
	TABLE_NOBODY,
	TABLE_SAT,
	TABLE_BROKEN,
	TABLE_DARK,
	TABLE_PLAYED,
	TABLE_SHORT,
	## la-espera: no waiting in the sun, and how the wait ended (night fell; nobody would see the launch
	## any more).
	WAIT_SUN,
	WOKE_NIGHT,
	WOKE_CLEAR,
	## aguantar-el-ciclon: no waiting the hurricane out in the open.
	WAIT_STORM,
	## el-sueno-que-paga: the only fire in reach burns low and the sleeper carries wood for it.
	WOKE_LOW,
	## a-la-primera: out on a crossing, where no hour nor fire makes it a bed.
	AT_SEA,
	## la-misma-noche: no waiting for the dark with the hurricane on its way, or no more of it. (A new note goes
	## last: hand_sounds.tres keeps the ones that say no by their numbers.)
	WAIT_WARNED,
	## te-sacude: a companion on the island has nothing left to drink, is close to dying of thirst or hunger,
	## or died while everybody slept. The line names them (`shaken_by`).
	MATE_DRY,
	MATE_FADING,
	MATE_GONE,
	## lo-nunca-leido: what they waited beside is gone: a friend left on it.
	WOKE_LEFT,
}

const NODE_NAME: StringName = &"Rest"
const ACTION: StringName = &"rest"
const HOST_ID: int = CoopSession.HOST_ID
const MARK_NAME: StringName = &"RestMark"
const MARK_OFFSET: Vector2 = Vector2(-2.0, -44.0)
## la-ficha-en-alto: the tile over a player at the dominoes table, in the mark, and how far over the hair.
const TILE_NAME: StringName = &"Tile"
const TILE_GAP_PX: float = 1.0
const CREATURES_NAME: String = "Creatures"
## Seconds between two looks at whether this peer's player could rest here (the hint).
const HINT_EVERY_S: float = 0.25
## Steps of sleep do not add up exactly: this close to the full night counts as the full night.
const SLEPT_EPSILON_S: float = 0.001
## The lines in hud_text.tres (`lines`): one per Note, then the eyes-closed lines and the hints.
const NOTE_KEYS: Dictionary[int, StringName] = {
	# lo-que-se-lee-entero: after noon it is &"rest_after_siesta" (`_not_time_text`).
	Note.NOT_TIME: &"rest_before_siesta",
	Note.NO_SHADE: &"rest_no_shade",
	Note.NO_FIRE: &"rest_no_fire",
	Note.THREAT: &"rest_threat",
	Note.WET: &"rest_wet",
	Note.THIRST: &"rest_thirst",
	Note.WOKE_THREAT: &"rest_woke_threat",
	Note.WOKE_HIT: &"rest_woke_hit",
	Note.WOKE_FIRE: &"rest_woke_fire",
	Note.WOKE_SIESTA: &"rest_woke_siesta",
	Note.WOKE_DAWN: &"rest_woke_dawn",
	Note.WOKE_LOW: &"rest_woke_low",
	Note.WOKE_RESTED: &"rest_woke_rested",
	Note.BED_STORM: &"rest_bed_storm",
	Note.WOKE_BED: &"rest_woke_bed",
	Note.TABLE_BUSY: &"rest_table_busy",
	Note.TABLE_WET: &"rest_table_wet",
	Note.TABLE_THREAT: &"rest_table_threat",
	Note.TABLE_THIRST: &"rest_table_thirst",
	Note.TABLE_NOBODY: &"rest_table_nobody",
	Note.TABLE_SAT: &"rest_table_sat",
	Note.TABLE_BROKEN: &"rest_table_broken",
	Note.TABLE_DARK: &"rest_table_dark",
	Note.TABLE_PLAYED: &"rest_table_played",
	Note.TABLE_SHORT: &"rest_table_short",
	Note.WAIT_SUN: &"rest_wait_sun",
	Note.WOKE_NIGHT: &"rest_woke_night",
	Note.WAIT_WARNED: &"rest_wait_warned",
	Note.WOKE_CLEAR: &"rest_woke_clear",
	Note.WAIT_STORM: &"rest_wait_storm",
	Note.AT_SEA: &"rest_no_bed_at_sea",
	Note.MATE_DRY: &"rest_mate_dry",
	Note.MATE_FADING: &"rest_mate_fading",
	Note.MATE_GONE: &"rest_mate_gone",
	Note.WOKE_LEFT: &"rest_woke_left",
}
const LINE_KEYS: Array[StringName] = [&"rest_siesta", &"rest_sleep", &"rest_one_eye", &"rest_count", &"rest_get_up", &"let_go", &"let_go_promise", &"rest_hint_siesta", &"rest_hint_sleep", &"rest_bed", &"rest_bed_until", &"rest_bed_until_tomorrow", &"rest_table", &"rest_table_count", &"rest_table_get_up", &"rest_wait", &"rest_wait_count", &"rest_hint_wait", &"rest_hint_wait_shade", &"rest_storm", &"rest_hint_storm", &"rest_party_here", &"rest_party_shade", &"rest_party_fire", &"rest_party_storm", &"rest_party", &"rest_party_missing", &"rest_sleep_done", &"rest_night_tip", &"rest_woke_blink", &"rest_at_sea", &"rest_no_bed_at_sea", &"woke_dark", &"woke_hungry", &"rest_sleep_bugs", &"rest_sleep_mending", &"rest_sleep_no_mend", &"rest_sleep_starving", &"rest_meanwhile_still", &"rest_meanwhile_eat", &"rest_hint_roof", &"rest_wait_pays"]

## te-esperan: what a player on their feet reads while teammates lie down, by why they cannot join them
## where they stand (the plain count for any other reason).
const PARTY_KEYS: Dictionary[int, StringName] = {Note.NONE: &"rest_party_here", Note.NO_SHADE: &"rest_party_shade", Note.WAIT_SUN: &"rest_party_shade", Note.NO_FIRE: &"rest_party_fire", Note.WAIT_STORM: &"rest_party_storm"}

## la-misma-noche: the same count while more than one is still up, and the first night's tip to a party.
const PARTY_LINE_KEYS: Array[StringName] = [&"rest_party_more", &"rest_night_tip_party", &"rest_party_one", &"rest_at_sea_one"]

## te-sacude: what wakes the party for each CompanionKeeper.Trouble, by its number, in the order they get worse.
const MATE_NOTES: Array[Note] = [Note.NONE, Note.MATE_DRY, Note.MATE_FADING, Note.MATE_GONE]

## The eyes-closed title and the standing hint of each rest that has them.
const TITLE_KEYS: Dictionary[int, StringName] = {State.SLEEP: &"rest_sleep", State.SIESTA: &"rest_siesta", State.WAIT: &"rest_wait"}
const HINT_KEYS: Dictionary[int, StringName] = {State.SLEEP: &"rest_hint_sleep", State.SIESTA: &"rest_hint_siesta", State.WAIT: &"rest_hint_wait"}

## cinco-dias-despues: the lines that send somebody to a roof, by what gives this island its shade when it has no
## roof: each has a line under its key and this ending, but for a standing hint where there is no shade at all.
const SHADE_SUFFIXES: Dictionary[int, String] = {TerrainQuery.Shade.ROOTS: "_roots", TerrainQuery.Shade.CAR: "_car", TerrainQuery.Shade.PIT: "_pit", TerrainQuery.Shade.NONE: "_bare"}

var tuning: RestTuning = RestTuning.standard()
## This peer's screen fade (the shell's). Found by itself when not given; none in a bare test.
var fade: ScreenFade = null
var overlay: RestOverlay = null
## Host: whether a threat that wakes the party is under way (a raid's warning or march, a squad
## landing). The default asks the island's creature spawner.
var threat_source: Callable = Callable()
## la-cama: Host: whether the island's hurricane is warned or blowing (the bed is closed then). The
## default asks the island's HurricaneKeeper.
var storm_source: Callable = Callable()
## aguantar-el-ciclon: every peer: whether the island's hurricane is blowing now. The default asks the
## same keeper.
var blowing_source: Callable = Callable()
## la-espera: every peer: whether the raft is built and a boat would see it launch by day. The default
## asks the Objective, so the wait is offered exactly while the goal row says to wait for the dark.
var wait_source: Callable = Callable()
## la-cama: this peer: the time of day (seconds since dawn) its own player gets up from a bed, as the
## host last said; below 0, none.
var bed_until_s: float = -1.0
## Host: how fast the simulation runs now (1, `sleep_rate` or `table_rate`). The default sets the engine's
## time scale, which every host timer, the clock and the physics steps follow, and the steps a second.
var rate_sink: Callable = _set_engine_rate
## Host: the rate now.
var rate: float = 1.0
## Every peer: how many of the party sleep, and how many must for the night to go faster.
var asleep: int = 0
var needed: int = 0
## Every peer: the last line shown to this peer's player (a Note), for the tests.
var last_note: int = Note.NONE
## te-sacude: every peer: the companion the last waking of theirs was about, as the host said.
var shaken_by: StringName = &""

var _session: CoopSession
## Cells under a roof (the layout's hut): a night there needs no fire.
var _roof: Dictionary[Vector2i, bool] = {}
## Every peer: each resting peer's State.
var _states: Dictionary[int, int] = {}
## Host: seconds of this night each peer has slept, and each resting peer's health a step ago.
var _slept_s: Dictionary[int, float] = {}
var _health: Dictionary[int, float] = {}
## la-cama: Host: the seconds each peer has slept in a bed this stay (they add up; a whole day restores
## and starts again from 0), and the bed each bed sleeper lies in.
var _bed_s: Dictionary[int, float] = {}
var _bed_of: Dictionary[int, BedData] = {}
# la-cama-de-verdad: Host: who still holds the button that lay them down in a bed; it gets them up once it has
# been let go and pressed again.
var _bed_press: Dictionary[int, bool] = {}
## el-domino: Host: the seconds of this night each player at the table has played; while the table is
## being got up, so that one waking does not raise another (DCSS's interrupt_block).
var _played_s: Dictionary[int, float] = {}
var _breaking: bool = false
var _night: bool = false
# aguantar-el-ciclon: Host: whether the hurricane blew a step ago.
var _blew: bool = false
var _dirty: bool = false
## This peer: whether its player's eyes are closed by us, and the hint's clock.
var _holding_fade: bool = false
var _shown_state: int = State.AWAKE
# primero-lo-que-pasa: whether the eyes were closing on the last frame too.
var _shut_before: bool = false
var _hint_left_s: float = 0.0
## el-sueno-que-paga: this peer: the seconds of this night its player had slept when the host last said,
## and the hour it said so; whether it was night a frame ago, and the seconds awake in it with no bed.
var _told_slept_s: float = 0.0
var _told_at_s: float = 0.0
var _was_night: bool = false
var _bedless_s: float = 0.0
## Host: each sleeper whose fires all burned low a step ago (they are woken once, as it turns low).
var _saw_low: Dictionary[int, bool] = {}
# al-despertar: how this peer's player's energy and Salud go while they lie there, by meter; empty awake.
var _rest_trends: Dictionary[DataEnums.Meter, MeterTrend] = {}
## te-sacude: Host: the worst that has been told of each companion in trouble (one of MATE_NOTES).
var _mate_told: Dictionary[StringName, int] = {}
var _device: InputLabels.Device = InputLabels.current
var _text: HudText = null
# cinco-dias-despues: the ground whose shade was last looked for, and what gives it (`_where_shade_is`).
var _shade_in: TerrainQuery = null
var _shade_kind: TerrainQuery.Shade = TerrainQuery.Shade.ROOF


## Every peer: keeps the rest of `session`'s players; `roof_cells` are the cells under a roof. Call
## once, with this node in `session`.
func setup(session: CoopSession, roof_cells: Array[Vector2i] = []) -> void:
	_session = session
	_roof.clear()
	for cell: Vector2i in roof_cells:
		_roof[cell] = true
	_night = session.climate.phase == DataEnums.DayPhase.NIGHT
	session.join_state_sent.connect(_send_all)
	session.player_rebound.connect(_on_player_rebound)
	if overlay == null:
		overlay = RestOverlay.new()
		overlay.name = "RestOverlay"
		add_child(overlay)


# lo-que-ya-llevaba: what a player slept before their connection dropped still counts, toward this
# night and toward a whole day in the bed (the drop itself got them up).
func _on_player_rebound(old_peer: int, new_peer: int, _rebound: PlayerBody) -> void:
	PeerBook.move(_slept_s, old_peer, new_peer)
	PeerBook.move(_bed_s, old_peer, new_peer)


func _exit_tree() -> void:
	# The island goes (travel, the run's end): nobody rests any more and time runs as it did.
	for peer: int in _states.keys():
		var body := _body(peer)
		if body != null:
			body.rest_state = State.AWAKE
			_mark(body, false)
	_states.clear()
	_set_rate(1.0, false)
	_open_eyes()
	# el-sueno-claro: a lifted overlay lives beside the shell's fade; it goes with the island.
	if is_instance_valid(overlay) and overlay.get_parent() != self:
		overlay.queue_free()


func _physics_process(delta: float) -> void:
	if _session != null and _is_host():
		step(delta)


func _process(delta: float) -> void:
	if _session == null:
		return
	_draw_local(delta)
	for peer: int in _states:
		_clear_mark(_body(peer))


func _input(event: InputEvent) -> void:
	if _session == null or event.is_echo() or not event.is_pressed():
		return
	_device = InputLabels.device_after(event, _device)
	var body := _local_body()
	if body == null:
		return
	if local_state() != State.AWAKE:
		# Any press gets them up, except the one that only resizes the window.
		var is_button: bool = event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton
		# primero-lo-que-pasa: so is whatever else presses one of the hands' buttons: a gamepad's trigger, or an action by
		# its name.
		is_button = is_button or PlayerInput.is_for_the_hands(event)
		if is_button and not event.is_action(&"toggle_fullscreen"):
			# primero-lo-que-pasa: and it does nothing else.
			PlayerInput.take_waking(event)
			ask_wake()
		return
	if InputMap.has_action(ACTION) and event.is_action_pressed(ACTION) and not body.menu_holds_input:
		ask_rest()


# --- what any peer may ask or read -----------------------------------------------------------------

## This peer's player wants to lie down.
func ask_rest() -> void:
	if _local_id() != 0:
		request_rest.rpc_id(HOST_ID)


## This peer's player wants to get up.
func ask_wake() -> void:
	if _local_id() != 0:
		request_wake.rpc_id(HOST_ID)


## `peer`'s State.
func state_of(peer: int) -> State:
	return _states.get(peer, State.AWAKE) as State


## This peer's own player's State.
func local_state() -> State:
	return state_of(_local_id())


## What `body` would do if it lay down now: sleep at night, a siesta at siesta time, la-espera: the wait
## for the dark while what they leave on waits for it, aguantar-el-ciclon: the wait for the hurricane to pass while
## it blows (at night too, in a pit with no fire to sleep by), else nothing.
func kind_for(body: PlayerBody) -> State:
	if body.climate.phase == DataEnums.DayPhase.NIGHT:
		return State.WAIT if _blowing() and not _has_bed(body) else State.SLEEP
	if body.climate.phase == DataEnums.DayPhase.DAY and tuning.is_siesta_time(body.climate.time_of_day_s):
		return State.SIESTA
	return State.WAIT if _blowing() or _raft_waits() else State.AWAKE


## Why `body` cannot lie down where it stands now, or Note.NONE. The threat is the host's to add
## (`rest_for`): a client does not know the raid's state.
func refusal_for(body: PlayerBody) -> Note:
	var kind: State = kind_for(body)
	if kind == State.AWAKE:
		return Note.NOT_TIME
	var cell: Vector2i = body.cell()
	# aunque-entre-el-mar: no lying down in the wind, by a fire or by the beached car either, and in a flooded pit
	# it is the wind that is said.
	if _blowing() and not body.terrain.is_sheltered(cell):
		return Note.WAIT_STORM
	if TerrainQuery.is_water(body.terrain.terrain_at(cell)):
		return Note.WET
	if body.meters.thirst <= 0.0:
		return Note.THIRST
	if kind == State.SIESTA:
		return Note.NONE if body.terrain.is_shaded(cell) else Note.NO_SHADE
	if kind == State.WAIT:
		if body.meters.thirst <= tuning.wait_thirst_min:
			return Note.THIRST
		return Note.NONE if _blowing() or body.terrain.is_shaded(cell) else Note.WAIT_SUN
	return Note.NONE if _has_bed(body) else Note.NO_FIRE


## The line of `note` in this session's language.
func note_text(note: int) -> String:
	if note == Note.NOT_TIME:
		return _not_time_text()
	var key: StringName = NOTE_KEYS.get(note, &"")
	if key.is_empty():
		return ""
	var locale: String = CoopSession.locale_of(_session)
	if note == Note.NO_SHADE or note == Note.WAIT_SUN:
		return _texts().line(_where_shade_is(key, _local_body()), locale)
	var line: String = _texts().line(key, locale)
	match note:
		Note.NO_FIRE:
			return line % SleepLines.fire_inputs(_texts(), locale)
		Note.WOKE_DAWN:
			var hours: int = SleepLines.hours_slept(night_slept_s())
			return line % hours if hours > 0 else _texts().line(&"rest_woke_blink", locale)
		Note.MATE_DRY, Note.MATE_FADING, Note.MATE_GONE:
			var mate := GameState.content.get_entry(NpcKeeper.CONTENT_TYPE, shaken_by) as NpcData
			return line % mate.get_display_name(locale) if mate != null else ""
	return line


## el-sueno-que-paga: the seconds of this night this peer's own player has slept, as far as it knows.
func night_slept_s() -> float:
	if _session != null and _is_host():
		return slept_s(_local_id())
	if local_state() != State.SLEEP:
		return _told_slept_s
	var body := _local_body()
	var now_s: float = body.climate.time_of_day_s if body != null and body.climate != null else _told_at_s
	return _told_slept_s + maxf(now_s - _told_at_s, 0.0)


# lo-que-se-lee-entero: "not now" says when: before noon how long the siesta is off, after it how long
# the night is. lo-que-cuesta: and to a tired player what gives strength meanwhile; "" for whoever lies down, is
# held, or waits for the others on the next shore, where no hour would help.
func _not_time_text() -> String:
	var locale: String = CoopSession.locale_of(_session)
	var body := _local_body()
	if body != null and not _can_act(_local_id(), body):
		return ""
	var now_s: float = _session.climate.time_of_day_s if _session != null else 0.0
	var before: bool = now_s < tuning.siesta_start_s
	var key: StringName = &"rest_before_siesta" if before else &"rest_after_siesta"
	var left_s: float = (tuning.siesta_start_s if before else DayClock.NIGHT_START_S) - now_s
	var line: String = _texts().line(key, locale) % DayStrip.span_text(maxf(left_s, 0.0), _texts(), locale)
	return line + SleepLines.meanwhile(body.meters, _texts(), locale) if body != null else line


## "2 de 3 durmiendo" (la-espera: "2 de 3 descansando" for a siesta or a wait), or "" for a party of one.
func count_text() -> String:
	if needed <= 1:
		return ""
	var state: State = local_state()
	var key: StringName = &"rest_wait_count" if state == State.SIESTA or state == State.WAIT else &"rest_count"
	return _texts().line(key, CoopSession.locale_of(_session)) % [asleep, needed]


## te-esperan: the count over closed eyes, with the name of the one player still up when it is only one
## ("2 de 3 descansando. Falta Papo").
## el-sueno-cunde: while a friend is at sea, why the time does not race. quien-fue: by name when it is one.
func waiting_text() -> String:
	var at_sea: Array[int] = _friends_at_sea()
	if at_sea.size() == 1:
		return _texts().line(&"rest_at_sea_one", CoopSession.locale_of(_session)) % _session.player_name(at_sea[0])
	if not at_sea.is_empty():
		return _texts().line(&"rest_at_sea", CoopSession.locale_of(_session))
	var line: String = count_text()
	var up: Array[int] = []
	for peer: int in _party():
		if not _states.has(peer):
			up.append(peer)
	if line.is_empty() or up.size() != 1 or asleep != needed - 1:
		return line
	return _texts().line(&"rest_party_missing", CoopSession.locale_of(_session)) % [line, _session.player_name(up[0])]


## con-un-ojo-abierto (ui-shell "Eyes close together"): whether this peer's own player lies down while somebody
## of the party on the island is still up. Never alone, and never at the dominoes table.
func waits_for_friends() -> bool:
	var state: State = local_state()
	return state != State.AWAKE and state != State.DOMINO and needed > 1 and asleep < needed


## primero-lo-que-pasa: whether this peer's own player has their eyes closed, or the dark is still coming over them or
## going: not at the dominoes, nor with one eye open for a friend who is up.
func shuts_eyes() -> bool:
	var state: State = local_state()
	if state != State.AWAKE:
		return state != State.DOMINO and not waits_for_friends()
	return _holding_fade or (is_instance_valid(overlay) and overlay.is_leaving())


## The same of `session`'s island, for whatever is drawn on it.
static func eyes_shut(session: CoopSession) -> bool:
	var keeper := session.get_node_or_null(NodePath(NODE_NAME)) as RestKeeper if session != null else null
	return keeper != null and keeper.shuts_eyes()


## quien-fue, every peer: whether this peer's own player lies down and nobody of the party on the island is up any
## more, so that its eyes are closed or about to: the last one up may have just put to sea. Whoever waits for a raft that
## has left gets up instead.
func sleeps_on() -> bool:
	var state: State = local_state()
	if state == State.AWAKE or state == State.DOMINO or not _all_asleep():
		return false
	return state != State.WAIT or _blowing() or _raft_waits()


## te-esperan: whether teammates lie down and time would run faster if this peer's own player joined
## them. One who only takes a siesta for its energy asks nothing of a player who cannot take one here.
func party_waits(can_join: bool) -> bool:
	if needed <= 1 or asleep <= 0 or asleep >= needed or local_state() != State.AWAKE or _friend_at_sea():
		return false
	if can_join:
		return true
	for state: int in _states.values():
		if state != State.SIESTA:
			return true
	return false


## el-domino: "2 de 3 jugando o durmiendo" for a player at the table, or "" for a party of one.
## el-sueno-cunde: and while a friend is at sea, why the time does not race.
func table_count_text() -> String:
	if _friend_at_sea():
		return waiting_text()
	if needed <= 1:
		return ""
	return _texts().line(&"rest_table_count", CoopSession.locale_of(_session)) % [asleep, needed]


# dicho-como-es: the game's own day turns at dawn, and a clock's at midnight.
static func _since_midnight_s(time_of_day_s: float) -> float:
	return fposmod(time_of_day_s + DayClock.DAWN_HOUR * DayClock.HOUR_S, DayClock.DAY_S)


## la-cama: the line under a bed sleeper's title: when they get up ("Te levantas a las 14:00"), with the
## party's count after it in co-op; "" before the host has said. dicho-como-es: an hour the clock has already
## passed since midnight is tomorrow's, and says so.
func bed_text(locale: String) -> String:
	var parts: PackedStringArray = []
	if bed_until_s >= 0.0:
		var tomorrow: bool = _session != null and _since_midnight_s(bed_until_s) <= _since_midnight_s(_session.climate.time_of_day_s)
		parts.append(_texts().line(&"rest_bed_until_tomorrow" if tomorrow else &"rest_bed_until", locale) % clock_text(bed_until_s))
	var count: String = waiting_text() if _friend_at_sea() else count_text()
	if not count.is_empty():
		parts.append(count)
	return " · ".join(parts)


# --- the host ---------------------------------------------------------------------------------------

@rpc("any_peer", "call_local", "reliable")
func request_rest() -> void:
	if not _is_host():
		return
	var peer: int = _sender()
	var answer: Note = rest_for(peer)
	if answer != Note.NONE:
		_tell(peer, answer)


@rpc("any_peer", "call_local", "reliable")
func request_wake() -> void:
	if _is_host():
		wake_for(_sender(), Note.NONE)


## Host: `peer`'s player lies down if they may. Returns Note.NONE when they did (or already had),
## else why not; nothing changes then.
func rest_for(peer: int) -> Note:
	var body := _body(peer)
	if body == null or not _can_act(peer, body):
		return Note.AT_SEA if Crossing.ridden_by(_session, peer) != null else Note.NOT_TIME
	if _states.has(peer):
		return Note.NONE
	var why: Note = refusal_for(body)
	if why != Note.NONE:
		return why
	var kind: State = kind_for(body)
	if _threat():
		return Note.THREAT
	if kind == State.WAIT and _storm() and not _blowing():
		return Note.WAIT_WARNED
	_states[peer] = kind
	_health[peer] = body.meters.health
	_saw_low[peer] = _fires_low(body)
	_tell_slept(peer)
	_dirty = true
	_share()
	return Note.NONE


## Host: `peer`'s player gets up, and is told `why` when it is not Note.NONE. el-domino: a player at the
## table getting up ends the game for the whole table (`break_table`): their own press or move, a hit or
## an empty thirst reads as somebody getting up; a threat or the fire keep their own lines.
func wake_for(peer: int, why: Note) -> void:
	if not _states.has(peer):
		return
	if _states[peer] == State.DOMINO and not _breaking:
		break_table(why if why == Note.WOKE_THREAT or why == Note.TABLE_DARK else Note.TABLE_BROKEN)
		return
	if _states[peer] == State.SLEEP:
		_tell_slept(peer)
	_states.erase(peer)
	_health.erase(peer)
	_bed_of.erase(peer)
	_bed_press.erase(peer)
	_saw_low.erase(peer)
	_dirty = true
	if why != Note.NONE:
		_tell(peer, why)
	woke.emit(peer, why)
	_share()


## la-cama: Host: `peer`'s player lies down in `bed` if they may, at any hour. Returns Note.NONE when
## they did (or already lay in a bed), else why not, which they are told; nothing changes then. The
## refusals in order: they cannot act at all (NOT_TIME, told nothing), the island's hurricane is warned
## or blowing (BED_STORM), a threat is under way (THREAT), their thirst is empty (THIRST).
func lie_in_bed(peer: int, bed: BedData) -> Note:
	var body := _body(peer)
	if body == null or bed == null or not _can_act(peer, body):
		return Note.NOT_TIME
	if _states.get(peer, State.AWAKE) == State.BED:
		return Note.NONE
	var why: Note = Note.NONE
	if _storm():
		why = Note.BED_STORM
	elif _threat():
		why = Note.THREAT
	elif body.meters.thirst <= 0.0:
		why = Note.THIRST
	if why != Note.NONE:
		_tell(peer, why)
		return why
	_states[peer] = State.BED
	_bed_of[peer] = bed
	_bed_press[peer] = body.intent.interact_held
	_health[peer] = body.meters.health
	_dirty = true
	_tell_until(peer)
	_share()
	return Note.NONE


## la-cama: Host: the seconds `peer` has slept in a bed this stay, toward its whole day.
func slept_in_bed_s(peer: int) -> float:
	return _bed_s.get(peer, 0.0)


## el-domino: Host: `peers` sit down at the dominoes table, each told so. Whoever cannot act or already
## rests is left out; who may sit is the game's keeper's to say (DominoNight). Returns who sat.
func sit_at_table(peers: Array[int]) -> Array[int]:
	var seated: Array[int] = []
	for peer: int in peers:
		var body := _body(peer)
		if body == null or not _can_act(peer, body) or _states.has(peer) or seated.has(peer):
			continue
		_states[peer] = State.DOMINO
		_health[peer] = body.meters.health
		_played_s[peer] = 0.0
		seated.append(peer)
	if seated.is_empty():
		return seated
	_dirty = true
	_share()
	for peer: int in seated:
		_tell(peer, Note.TABLE_SAT)
	return seated


## el-domino: Host: the game at the table is over before dawn: everyone at it gets up at once and is
## told `note` (none for Note.NONE), and `table_ended` says so, not full. Nothing when nobody sits.
func break_table(note: Note) -> void:
	if _breaking:
		return
	var table: Array[int] = table_peers()
	if table.is_empty():
		return
	_breaking = true
	for peer: int in table:
		_played_s.erase(peer)
		wake_for(peer, note)
	_breaking = false
	table_ended.emit(table, false)


## el-domino: Every peer: the players at the table now, in peer order.
func table_peers() -> Array[int]:
	var table: Array[int] = []
	for peer: int in _states:
		if _states[peer] == State.DOMINO:
			table.append(peer)
	table.sort()
	return table


## el-domino: Host: the seconds of this night `peer` has played at the table.
func played_s(peer: int) -> float:
	return _played_s.get(peer, 0.0)


## el-domino: Host: `peer`'s player is shown the line of `note` (the dealer's refusals).
func tell(peer: int, note: Note) -> void:
	_tell(peer, note)


## el-domino: Host: whether a threat that wakes the party is under way now.
func under_threat() -> bool:
	return _threat()


## One host step: wakes whoever must wake, gives those lying down their energy (the siesta takes its
## thirst), counts the night's sleep, ends the night at dawn and sets how fast time runs.
func step(delta: float) -> void:
	var night: bool = _session.climate.phase == DataEnums.DayPhase.NIGHT
	if night and not _night:
		_slept_s.clear()
	elif _night and not night:
		_dawn()
	_night = night
	_storm_passes()
	for peer: int in _states.keys():
		_step_peer(peer, delta)
	if _sleepers() > 0 and _threat():
		# el-domino: a threat ends the game at the table too.
		break_table(Note.WOKE_THREAT)
		for peer: int in _states.keys():
			wake_for(peer, Note.WOKE_THREAT)
	_look_after_mates()
	_share()
	_set_rate(_rate_now())


# te-sacude: how it goes with each companion on the island. With everybody's eyes closed, one who is worse off
# than was told wakes the whole party, whoever is worst first. With somebody up the badges tell it. A trouble
# that ends is told again if it comes back; a death somebody was awake to see is not told again.
func _look_after_mates() -> void:
	var mates := CompanionKeeper.of(_session)
	if mates == null or mates.members.is_empty():
		return
	var closed: bool = _all_asleep() and table_peers().is_empty()
	var worst: Note = Note.NONE
	for id: StringName in mates.members:
		var trouble: Note = MATE_NOTES[mates.trouble_of(id)]
		if trouble == Note.NONE:
			_mate_told.erase(id)
		elif trouble > _mate_told.get(id, Note.NONE) and (closed or trouble == Note.MATE_GONE):
			_mate_told[id] = trouble
			if closed and trouble > worst:
				worst = trouble
				shaken_by = id
	if worst != Note.NONE:
		for peer: int in _states.keys():
			wake_for(peer, worst)


# el-sueno-cunde: a table being played is watched, so its night keeps a pace the eye can follow. Whoever
# crosses the sea meanwhile steers with their own hands, and gets the world's ordinary pace to do it in.
func _rate_now() -> float:
	if not _all_asleep() or _friend_at_sea():
		return 1.0
	return tuning.sleep_rate if table_peers().is_empty() else tuning.table_rate


## Host: whether every living player on the island sleeps (a party of one: that one).
func all_asleep() -> bool:
	return _all_asleep()


## Host: seconds of this night `peer` has slept.
func slept_s(peer: int) -> float:
	return _slept_s.get(peer, 0.0)


func _step_peer(peer: int, delta: float) -> void:
	# el-domino: a table got up earlier in this step is gone from the states.
	if not _states.has(peer):
		return
	var body := _body(peer)
	if body == null or not _can_act(peer, body):
		wake_for(peer, Note.NONE)
		return
	var before: float = _health.get(peer, body.meters.health)
	_health[peer] = body.meters.health
	if body.meters.health < before - tuning.hit_epsilon:
		wake_for(peer, Note.WOKE_HIT)
		return
	if not body.intent.interact_held:
		_bed_press.erase(peer)
	if body.intent.direction != Vector2.ZERO or (body.intent.interact_held and not _bed_press.get(peer, false)) or body.intent.run:
		wake_for(peer, Note.NONE)
		return
	if _states[peer] == State.BED:
		_step_bed(peer, body, delta)
		return
	if _states[peer] == State.DOMINO:
		_step_table(peer, body, delta)
		return
	if body.meters.thirst <= 0.0:
		wake_for(peer, Note.THIRST)
		return
	# bajo-techo: the sea came in where they lay. aunque-entre-el-mar: the surge leaves whoever was in a pit or back room
	# out in the wind, and whoever is under a roof only wet; and nobody goes on lying in the wind.
	var in_the_wind: bool = _blowing() and not body.terrain.is_sheltered(body.cell())
	if TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
		wake_for(peer, Note.WAIT_STORM if in_the_wind else Note.WET)
		return
	if in_the_wind:
		wake_for(peer, Note.WAIT_STORM)
		return
	if _states[peer] == State.SIESTA:
		var next: State = kind_for(body)
		if next == State.WAIT:
			# la-espera: the siesta's hours are over and the raft still waits: they stay down.
			_states[peer] = State.WAIT
			_dirty = true
			return
		if next != State.SIESTA:
			wake_for(peer, Note.WOKE_SIESTA)
			return
		body.meters.rest(delta, tuning.siesta_energy_per_s, tuning.siesta_thirst_per_s)
		_heal(body, delta)
		return
	if _states[peer] == State.WAIT:
		_step_wait(peer, body, delta)
		return
	if kind_for(body) != State.SLEEP:
		# Dawn is `_dawn`'s to announce; this is a sleeper the clock left behind (a host sync).
		wake_for(peer, Note.NONE)
		return
	if not _has_bed(body):
		wake_for(peer, Note.WOKE_FIRE)
		return
	var low: bool = _fires_low(body)
	if low and not _saw_low.get(peer, false) and _can_feed_a_fire(body):
		wake_for(peer, Note.WOKE_LOW)
		return
	_saw_low[peer] = low
	_slept_s[peer] = _slept_s.get(peer, 0.0) + delta
	body.meters.rest(delta, tuning.sleep_energy_per_s, 0.0)
	_heal(body, delta)


# aguantar-el-ciclon: the storm has just passed: whoever waited it out, or lay in a siesta under it, gets
# up with nothing to read (their own player says that it passed).
func _storm_passes() -> void:
	var blows: bool = _blowing()
	if _blew and not blows:
		for peer: int in _states.keys():
			if _states[peer] == State.WAIT or _states[peer] == State.SIESTA:
				wake_for(peer, Note.NONE)
	_blew = blows


# la-espera: one host step of the wait: it ends when the raft may go. aguantar-el-ciclon: under the
# hurricane, when the shelter is gone (the sea in the pit); a night that falls on a roof is slept.
# el-sueno-cunde: lying there rests the body as a siesta does, without its thirst.
func _step_wait(peer: int, body: PlayerBody, delta: float) -> void:
	if _blowing():
		if body.meters.thirst <= tuning.wait_thirst_min:
			wake_for(peer, Note.THIRST)
		elif kind_for(body) == State.SLEEP:
			_states[peer] = State.SLEEP
			_dirty = true
		else:
			body.meters.rest(delta, tuning.siesta_energy_per_s, 0.0)
		return
	if body.climate.phase == DataEnums.DayPhase.NIGHT:
		wake_for(peer, Note.WOKE_NIGHT)
	elif _storm():
		wake_for(peer, Note.WAIT_WARNED)
	elif body.meters.thirst <= tuning.wait_thirst_min:
		wake_for(peer, Note.THIRST)
	elif not _raft_waits():
		wake_for(peer, Note.WOKE_CLEAR if _can_leave() else Note.WOKE_LEFT)
	else:
		body.meters.rest(delta, tuning.siesta_energy_per_s, 0.0)


# aguantar-el-ciclon: whether the island's hurricane is blowing now.
func _blowing() -> bool:
	if blowing_source.is_valid():
		return bool(blowing_source.call())
	var keeper := HurricaneKeeper.of(_session) if _session != null else null
	return keeper != null and keeper.is_blowing()


func _raft_waits() -> bool:
	if wait_source.is_valid():
		return bool(wait_source.call())
	return Objective.leaving_waits(_session)


# lo-nunca-leido: whether there is still something to leave on.
func _can_leave() -> bool:
	return wait_source.is_valid() or Objective.can_leave(_session)


# la-cama: one host step of a day in a bed: neither the hour, nor a fire, nor an empty meter gets them
# up. el-sueno-cunde: energy comes back as in any sleep, so a while in it counts. A whole day slept (added
# up over the stay) restores everything, sets the bed's flag and gets them up; the count starts again from 0.
func _step_bed(peer: int, body: PlayerBody, delta: float) -> void:
	var slept: float = _bed_s.get(peer, 0.0) + delta
	var bed: BedData = _bed_of.get(peer, null)
	if bed == null or slept < bed.day_s - SLEPT_EPSILON_S:
		_bed_s[peer] = slept
		body.meters.rest(delta, tuning.sleep_energy_per_s, 0.0)
		return
	_bed_s[peer] = 0.0
	body.meters.restore_all()
	_health[peer] = body.meters.health
	if not bed.slept_flag.is_empty() and _session != null and _session.run_record != null:
		_session.run_record.set_flag(bed.slept_flag)
	wake_for(peer, Note.WOKE_BED)


# el-domino: one host step at the table: an empty thirst gets them up (and the table with them), no lit
# fire within reach ends the game (a roof gives no light to play by), the clock left behind ends it with
# no line; else the table plays on.
func _step_table(peer: int, body: PlayerBody, delta: float) -> void:
	if body.meters.thirst <= 0.0:
		wake_for(peer, Note.THIRST)
		return
	if body.climate.phase != DataEnums.DayPhase.NIGHT:
		break_table(Note.NONE)
		return
	if not _has_fire(body):
		break_table(Note.TABLE_DARK)
		return
	_played_s[peer] = _played_s.get(peer, 0.0) + delta


# dayana: a companion who heals (Dayana, HEAL_PER_NIGHT) tends a resting player within her range:
# a full night's sleep beside her gives her whole amount, a siesta its share of the same rate.
# bien-comio-y-dormio: on top of what the rest itself gives back, which eats into their hunger.
func _heal(body: PlayerBody, delta: float) -> void:
	body.meters.heal_from_food(tuning.heal_health_per_s * delta, tuning.heal_hunger_min)
	if tuning.full_night_s <= 0.0:
		return
	var per_night: float = CompanionSkill.heal_per_night_at(body)
	if per_night > 0.0:
		body.meters.add(DataEnums.Meter.HEALTH, per_night / tuning.full_night_s * delta)


# The night is over: every sleeper gets up, told whether they slept it through. The energy came with each
# second of sleep.
func _dawn() -> void:
	_end_table_at_dawn()
	for peer: int in _states.keys():
		if _states[peer] == State.SLEEP:
			var through: bool = _slept_s.get(peer, 0.0) >= tuning.full_night_s - SLEPT_EPSILON_S
			wake_for(peer, Note.WOKE_RESTED if through else Note.WOKE_DAWN)
	_slept_s.clear()


# el-domino: dawn ends the game at the table: it is full when everyone at it played a full night of it.
# Each is told how it ended.
func _end_table_at_dawn() -> void:
	var table: Array[int] = table_peers()
	if table.is_empty():
		return
	var full: bool = true
	for peer: int in table:
		if _played_s.get(peer, 0.0) < tuning.full_night_s - SLEPT_EPSILON_S:
			full = false
	_breaking = true
	for peer: int in table:
		_played_s.erase(peer)
		wake_for(peer, Note.TABLE_PLAYED if full else Note.TABLE_SHORT)
	_breaking = false
	table_ended.emit(table, full)


# Whether `body` may rest at all: alive, on its feet, free, connected and on the island. la-vuelta: a
# dropped sleeper gets up, so the night never runs fast through their time to come back.
func _can_act(peer: int, body: PlayerBody) -> bool:
	if body.meters.dead or body.meters.downed or body.meters.last_stand or body.captive or _session.is_dropped(peer):
		return false
	return not body.left_island and not body.taken and not _session.has_left(peer)


# A lit fire near enough, or a roof overhead.
func _has_bed(body: PlayerBody) -> bool:
	return _has_roof(body) or _has_fire(body)


# lo-armado-cumple: whether a roof is overhead: the island's own (the hut, the house), or a ship's deck
# over her rooms, as the terrain says (`is_roofed`; by the beached car too).
func _has_roof(body: PlayerBody) -> bool:
	return _roof.has(body.cell()) or (body.terrain != null and body.terrain.is_roofed(body.cell()))


# cinco-dias-despues: the line under `key` that sends `body` to the shade its island has: the roof's own, the one for
# its mangroves, for the beached car, for the pit somebody dug or for an island with none; "" where `key` has nothing to say there.
func _where_shade_is(key: StringName, body: PlayerBody) -> StringName:
	if body == null or body.terrain == null:
		return key
	if body.terrain != _shade_in:
		_shade_in = body.terrain
		_shade_kind = body.terrain.shade_kind()
	elif _shade_kind == TerrainQuery.Shade.PIT or _shade_kind == TerrainQuery.Shade.NONE:
		# Only a pit comes and goes.
		_shade_kind = TerrainQuery.Shade.PIT if body.terrain.has_pit() else TerrainQuery.Shade.NONE
	var there := StringName(key + SHADE_SUFFIXES.get(_shade_kind, ""))
	return there if _texts().lines.has(there) else &""


# A lit fire near enough (el-domino: the table plays by its light).
func _has_fire(body: PlayerBody) -> bool:
	return not _fires_near(body).is_empty()


func _fires_near(body: PlayerBody) -> Array[Node2D]:
	var near: Array[Node2D] = []
	var reach_px: float = tuning.sleep_fire_radius_tiles * PlayerBody.TILE_SIZE
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and body.global_position.distance_to(fire.global_position) <= reach_px:
			near.append(fire)
	return near


# el-sueno-que-paga: whether `body` has no roof and every lit fire in reach burns low.
func _fires_low(body: PlayerBody) -> bool:
	if _has_roof(body):
		return false
	var near: Array[Node2D] = _fires_near(body)
	for node: Node2D in near:
		var fire := node as Fire
		if fire == null or not fire.low:
			return false
	return not near.is_empty()


func _can_feed_a_fire(body: PlayerBody) -> bool:
	for node: Node2D in _fires_near(body):
		var fire := node as Fire
		if fire != null and fire.can_feed(body):
			return true
	return false


# The living players on the island: the ones who must all sleep.
func _party() -> Array[int]:
	var party: Array[int] = []
	for peer: int in _session.peer_ids():
		var body := _body(peer)
		if body == null or body.meters.dead or body.left_island or body.taken or _session.has_left(peer):
			continue
		party.append(peer)
	return party


func _sleepers() -> int:
	var count: int = 0
	for peer: int in _party():
		# la-cama: a player in a bed sleeps too, at any hour. el-domino: and one at the table counts.
		# la-espera: and one in a siesta or waiting for the dark: whoever rests lets the time go by.
		if _states.has(peer):
			count += 1
	return count


# el-sueno-cunde: every peer: whether anyone alive is out on a crossing now (a raft drifts on without its dead).
func _friend_at_sea() -> bool:
	return not _friends_at_sea().is_empty()


# quien-fue: who they are.
func _friends_at_sea() -> Array[int]:
	var riders: Array[int] = []
	if _session == null:
		return riders
	for crossing: Crossing in Crossing.under_way(_session):
		for peer: int in crossing.peers():
			var rider := _body(peer)
			if rider != null and not rider.meters.dead:
				riders.append(peer)
	return riders


# quien-fue: the friend who lies down in a party of two, 0 for none. One at the dominoes table does not rest.
func _friend_resting() -> int:
	if needed != 2:
		return 0
	for peer: int in _party():
		if peer != _local_id() and _states.get(peer, State.AWAKE) != State.AWAKE and _states[peer] != State.DOMINO:
			return peer
	return 0


func _all_asleep() -> bool:
	var party: Array[int] = _party()
	return not party.is_empty() and _sleepers() == party.size()


func _threat() -> bool:
	if threat_source.is_valid():
		return bool(threat_source.call())
	return island_threat(_session)


# la-cama D5: whether the island's hurricane is warned or blowing.
func _storm() -> bool:
	if storm_source.is_valid():
		return bool(storm_source.call())
	var keeper := HurricaneKeeper.of(_session) if _session != null else null
	return keeper != null and keeper.sea_closed()


## Whether `session`'s island has a raid warned or marching, or a patrol's squad out (rowing in,
## ashore or rowing out).
static func island_threat(session: CoopSession) -> bool:
	var spawner := session.get_node_or_null(CREATURES_NAME) as CreatureSpawner
	if spawner == null:
		return false
	if spawner.raid != null and (spawner.raid.state == RaidDirector.Stage.WARNING or spawner.raid.state == RaidDirector.Stage.RAID):
		return true
	if spawner.watch == null:
		return false
	for index: int in spawner.watch.boats.size():
		var boat: Variant = spawner.watch.boats[index]
		if not is_instance_valid(boat) or not boat is Creature:
			continue
		var route := (boat as Creature).brain as PatrolRoute
		if route != null and route.squad_ashore():
			return true
	return false


func _set_rate(next: float, tell_clients: bool = true) -> void:
	var held: float = maxf(next, 1.0)
	if is_equal_approx(held, rate):
		return
	var slowing: bool = held < rate
	rate = held
	if rate_sink.is_valid():
		rate_sink.call(rate)
	# The clients' clocks ran at their own pace meanwhile: they take the host's time now.
	if tell_clients and slowing and is_instance_valid(_session) and _session.is_inside_tree():
		_session.send_sky()


# el-sueno-cunde: the engine's time scale makes each step of the world longer, not more of them, so a
# faster world also takes more steps a second: none is ever longer than `longest_step_s` of its own time.
static func _set_engine_rate(next: float) -> void:
	var usual: int = ProjectSettings.get_setting("physics/common/physics_ticks_per_second", 60)
	var longest_s: float = RestTuning.standard().longest_step_s
	Engine.time_scale = next
	Engine.physics_ticks_per_second = maxi(usual, ceili(next / longest_s)) if longest_s > 0.0 else usual


# Host: every peer hears who rests, when it changed.
func _share() -> void:
	var party: Array[int] = _party()
	var sleeping: int = _sleepers()
	if not _dirty and sleeping == asleep and party.size() == needed:
		return
	_dirty = false
	var peers := PackedInt32Array()
	var states := PackedByteArray()
	for peer: int in _states:
		peers.append(peer)
		states.append(_states[peer])
	apply_rest(peers, states, sleeping, party.size())
	for peer: int in _peers_in_run():
		receive_rest.rpc_id(peer, peers, states, sleeping, party.size())


# Host: a joiner or a rejoined player hears who rests, after the world state that loads its island.
func _send_all(peer: int) -> void:
	if not is_inside_tree() or not _is_host() or not multiplayer.get_peers().has(peer):
		return
	var peers := PackedInt32Array()
	var states := PackedByteArray()
	for resting: int in _states:
		peers.append(resting)
		states.append(_states[resting])
	receive_rest.rpc_id(peer, peers, states, asleep, needed)
	_tell_slept(peer)


func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers


# Host: `peer`'s player is shown the line of `note`.
func _tell(peer: int, note: Note) -> void:
	if peer == _local_id():
		show_note(note)
	elif multiplayer.get_peers().has(peer):
		if MATE_NOTES.has(note):
			receive_mate.rpc_id(peer, String(shaken_by))
		receive_note.rpc_id(peer, note)


# la-cama: Host: `peer`'s player hears when they will get up from the bed: the time of day the rest of
# their day in it ends at (the clock runs the same at any pace, so the hour holds).
func _tell_until(peer: int) -> void:
	var bed: BedData = _bed_of.get(peer, null)
	if bed == null or _session == null:
		return
	var left_s: float = maxf(bed.day_s - _bed_s.get(peer, 0.0), 0.0)
	var until_s: float = fposmod(_session.climate.time_of_day_s + left_s, DayClock.DAY_S)
	if peer == _local_id():
		bed_until_s = until_s
	elif multiplayer.get_peers().has(peer):
		receive_bed_until.rpc_id(peer, until_s)


# el-sueno-que-paga: Host: `peer`'s player hears how much of this night they have slept.
func _tell_slept(peer: int) -> void:
	if peer != _local_id() and multiplayer.get_peers().has(peer):
		receive_slept.rpc_id(peer, slept_s(peer))


func _sender() -> int:
	var sender: int = multiplayer.get_remote_sender_id()
	return HOST_ID if sender == 0 else sender


# --- every peer -------------------------------------------------------------------------------------

@rpc("authority", "call_remote", "reliable")
func receive_rest(peers: PackedInt32Array, states: PackedByteArray, sleeping: int, party: int) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		apply_rest(peers, states, sleeping, party)


@rpc("authority", "call_remote", "reliable")
func receive_note(note: int) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		show_note(note)


## te-sacude: the companion (an NPC id) the next line is about, as the host says.
@rpc("authority", "call_remote", "reliable")
func receive_mate(npc_id: String) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		shaken_by = StringName(npc_id)


## la-cama: this peer's player gets up from the bed at `until_s` (seconds since dawn), as the host says.
@rpc("authority", "call_remote", "reliable")
func receive_bed_until(until_s: float) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID and until_s >= 0.0 and until_s < DayClock.DAY_S:
		bed_until_s = until_s


## el-sueno-que-paga: the seconds of this night this peer's player has slept, as the host says.
@rpc("authority", "call_remote", "reliable")
func receive_slept(seconds: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not is_finite(seconds) or seconds < 0.0:
		return
	var body := _local_body()
	_told_slept_s = minf(seconds, DayClock.DAY_S)
	_told_at_s = body.climate.time_of_day_s if body != null and body.climate != null else 0.0


## la-cama: "14:00" for `time_of_day_s` seconds since dawn on the one clock (dawn is 06:00, 30 s an hour).
static func clock_text(time_of_day_s: float) -> String:
	var at: float = fposmod(time_of_day_s, DayClock.DAY_S)
	var hour: int = (DayClock.DAWN_HOUR + int(at / DayClock.HOUR_S)) % 24
	var minute: int = int(fmod(at, DayClock.HOUR_S) * 2.0)
	return "%02d:%02d" % [hour, minute]


## Who rests, as the host says: `peers` and their `states` side by side, and the party count. A list
## that does not pair up, or a state that is none, is dropped.
func apply_rest(peers: PackedInt32Array, states: PackedByteArray, sleeping: int, party: int) -> void:
	if peers.size() != states.size() or peers.size() > NetPeers.MAX_PLAYERS:
		return
	var next: Dictionary[int, int] = {}
	for index: int in peers.size():
		if states[index] != State.AWAKE and states[index] < State.size():
			next[peers[index]] = states[index]
	_states = next
	# la-cama: up from the bed (or never in it), no hour to get up at.
	if _states.get(_local_id(), State.AWAKE) != State.BED:
		bed_until_s = -1.0
	asleep = clampi(sleeping, 0, NetPeers.MAX_PLAYERS)
	needed = clampi(party, 0, NetPeers.MAX_PLAYERS)
	if _session != null:
		for peer: int in _session.peer_ids():
			var body := _body(peer)
			if body == null:
				continue
			body.rest_state = _states.get(peer, State.AWAKE)
			_mark(body, body.rest_state != State.AWAKE)
	rest_changed.emit()


# quien-duerme: who of the party sleeps, this player first, over what this one sleeps by.
func _draw_sleepers(state: State) -> void:
	var body := _local_body()
	if body == null:
		return
	var who: Array[Dictionary] = [{"slot": body.look_slot, "pinta": body.pinta}]
	for peer: int in _party():
		# mijo-y-mija: the bed holds the heads of who lies in it, and of nobody asleep elsewhere.
		if state == State.BED and _states.get(peer, State.AWAKE) != State.BED:
			continue
		if peer != _local_id() and _states.get(peer, State.AWAKE) != State.AWAKE and _states[peer] != State.DOMINO:
			who.append({"slot": _body(peer).look_slot, "pinta": _body(peer).pinta})
	var by: RestPicture.By = RestPicture.By.NOTHING
	if state == State.BED:
		by = RestPicture.By.BED
	elif state == State.SLEEP and _has_fire(body):
		by = RestPicture.By.FIRE
	elif state == State.SIESTA or (state == State.WAIT and not _blowing()):
		by = RestPicture.By.ROOF
	overlay.show_sleepers(who, by, body.climate.time_of_day_s if body.climate != null else -1.0)


## Shows this peer's player the line of `note`.
func show_note(note: int) -> void:
	if not NOTE_KEYS.has(note):
		return
	last_note = note
	var line: String = note_text(note)
	# Nothing to say (a "not now" where no hour would help) is not said by a sound either.
	if line.is_empty():
		return
	if overlay != null:
		overlay.note(line, maxf(tuning.note_s, line.length() * tuning.note_glyph_s))
	noted.emit(note)


# The mark over a resting body, on every peer (el-domino: the table's own over a player at it).
func _mark(body: PlayerBody, on: bool) -> void:
	var mark := body.get_node_or_null(NodePath(MARK_NAME)) as Label
	if on and mark == null:
		mark = Label.new()
		mark.name = MARK_NAME
		mark.position = MARK_OFFSET
		mark.z_index = 20
		mark.add_theme_color_override(&"font_color", tuning.mark_color)
		var tile := Sprite2D.new()
		tile.name = TILE_NAME
		tile.texture = tuning.table_mark
		tile.centered = false
		mark.add_child(tile)
		body.add_child(mark)
	if on:
		var plays: bool = body.rest_state == State.DOMINO
		mark.text = "" if plays else tuning.mark_text
		var held := mark.get_node(NodePath(TILE_NAME)) as Sprite2D
		held.visible = plays
		if plays:
			held.position = _tile_at(body) - MARK_OFFSET
	elif not on and mark != null:
		body.remove_child(mark)
		mark.free()


# una-vuelta-mas: a sleeper's own words stand where the mark is, and it showed under their plate as a scrap of a
# letter: one thing over their head at a time.
func _clear_mark(body: PlayerBody) -> void:
	var mark := body.get_node_or_null(NodePath(MARK_NAME)) as Label if body != null else null
	if mark == null:
		return
	var says := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as CanvasItem
	# primero-lo-que-pasa: nor does it come up in their place in the frame that they go before the dark.
	mark.visible = says == null or not (says.visible or shuts_eyes())


# la-ficha-en-alto: the corner, in whole pixels, of the tile over `body`, clear of the hair and of a hurt teammate's name.
func _tile_at(body: PlayerBody) -> Vector2:
	var look := body.get_node_or_null(NodePath(NameTag.LOOK_NAME)) as BodyLook
	var tag := body.get_node_or_null(NodePath(BodyMarks.TAG_NAME)) as NameTag
	var foot: float = NameTag.label_top_over(body) if tag != null and tag.visible else (look.head_anchor_y() if look != null else MARK_OFFSET.y)
	return (Vector2(0.0, foot - TILE_GAP_PX) - tuning.table_mark.get_size() * Vector2(0.5, 1.0)).ceil()


## Whether the tile of the dominoes table is over `body`.
static func shows_tile(body: PlayerBody) -> bool:
	var tile := body.get_node_or_null(NodePath("%s/%s" % [MARK_NAME, TILE_NAME])) as Sprite2D if body != null else null
	return tile != null and tile.visible


# This peer's own player: closed eyes while it rests, the lines over them, and the hint.
func _draw_local(delta: float) -> void:
	_lift_overlay()
	var state: State = local_state()
	var locale: String = CoopSession.locale_of(_session)
	_count_bedless(delta, state)
	if state == State.DOMINO:
		# el-domino: awake at the table, the island not darkened: what they do, the count and how to get up.
		if overlay != null:
			overlay.show_resting(_texts().line(&"rest_table", locale), table_count_text(), _texts().line(&"rest_table_get_up", locale), "", true)
			overlay.hint("")
	elif waits_for_friends():
		# con-un-ojo-abierto: a friend is still up, so the hours go by at everybody's pace: this player lies there
		# and sees the island and the friends at work.
		_clear_cover()
		if overlay != null:
			_watch_rest(delta)
			overlay.show_resting(_texts().line(&"rest_one_eye", locale), _sleep_count_text(state, locale), _texts().line(&"rest_get_up", locale), "", true)
			overlay.hint("")
	elif state != State.AWAKE:
		var screen := _fade()
		# las-letras-en-su-sitio: what darkens is the last picture drawn, so the prompt and the hint get one frame to go.
		# primero-lo-que-pasa: and what is being said, also when it was one eye open until now.
		if screen != null and (_shut_before or screen.is_busy()):
			# Asked again every frame: the fade's safety time never opens a sleeper's eyes.
			screen.fade_out(tuning.siesta_color if state == State.SIESTA or state == State.WAIT else tuning.sleep_color, tuning.close_eyes_s)
			_holding_fade = true
		if overlay != null:
			var clock: String = _clock_now()
			if state == State.BED:
				overlay.show_resting(_texts().line(&"rest_bed", locale), bed_text(locale), _texts().line(&"rest_get_up", locale), clock)
			else:
				var title: StringName = &"rest_storm" if state == State.WAIT and _blowing() else TITLE_KEYS[state]
				overlay.show_resting(_texts().line(title, locale), _sleep_count_text(state, locale), _texts().line(&"rest_get_up", locale), clock)
			_draw_sleepers(state)
			_draw_bars(delta)
			overlay.hint("")
	elif _shown_state != State.AWAKE:
		_open_eyes()
	_shown_state = state
	_shut_before = state != State.AWAKE and shuts_eyes()
	if state != State.AWAKE or overlay == null:
		return
	_hint_left_s -= delta
	if _hint_left_s > 0.0:
		return
	_hint_left_s = HINT_EVERY_S
	var local := _local_body()
	# la-cama-de-verdad: the hurricane's own bar lies on the strip for as long as there is something to wait out.
	overlay.hint(hint_text(), local != null and (_tip_due(local) or _blowing()))


## el-sueno-claro: the hour on this peer's clock ("02:40"), shown over closed eyes so the night is seen
## going by; "" with no body to read it from.
func _clock_now() -> String:
	var body := _local_body()
	if body == null or body.climate == null:
		return ""
	return clock_text(body.climate.time_of_day_s)


## The standing hint for this peer's player ("[R] Echar una siesta"), or "" when they cannot rest
## here now. te-esperan: while teammates lie down, how many do and how to join them.
func hint_text() -> String:
	var body := _local_body()
	if UsePlan.may_let_go(body, _session):
		# hasta-aqui: down with nobody to come and nothing to drink.
		# hasta-aqui: with a promise still owed, letting go is what gets them up.
		var let_go: StringName = &"let_go_promise" if body.meters.promise == SurvivalMeters.Promise.OWED else &"let_go"
		return _texts().line(let_go, CoopSession.locale_of(_session)) % InputLabels.label_for(&"interact", _device, _texts(), CoopSession.locale_of(_session))
	if body == null or not InputMap.has_action(ACTION) or not _can_act(_local_id(), body):
		return ""
	var why: Note = refusal_for(body)
	if why == Note.NONE and _blowing() and Objective.cover_goes(_session, body.cell()):
		# aunque-entre-el-mar: the goal is sending them on to a cover that lasts.
		return ""
	var key: StringName = &""
	if party_waits(why == Note.NONE):
		# te-esperan: friends lie down already, and time only runs faster once everyone does.
		# la-misma-noche: and it is promised only to the last one up.
		var party_key: StringName = &"rest_party_more" if why == Note.NONE and asleep < needed - 1 else PARTY_KEYS.get(why, &"rest_party")
		if why == Note.NO_SHADE or why == Note.WAIT_SUN:
			party_key = _where_shade_is(party_key, body)
			if party_key.is_empty():
				party_key = &"rest_party"
		var line: String = _texts().line(party_key, CoopSession.locale_of(_session))
		var words: Array = [asleep, needed]
		var friend: int = _friend_resting()
		if friend != 0:
			# quien-fue: with two there is nobody to count: it is the friend, by name.
			line = line.replace(_texts().line(&"rest_party", CoopSession.locale_of(_session)), _texts().line(&"rest_party_one", CoopSession.locale_of(_session)))
			words = [_session.player_name(friend)]
		if PARTY_KEYS.has(why) and party_key != &"rest_party":
			words.append(InputLabels.label_for(ACTION, _device, _texts(), CoopSession.locale_of(_session)))
		return line % words
	if why == Note.NONE:
		var kind: State = kind_for(body)
		key = &"rest_hint_storm" if kind == State.WAIT and _blowing() else HINT_KEYS[kind]
	elif why == Note.WAIT_SUN and body.global_position.distance_to(Objective.leave_point(_session)) <= tuning.wait_hint_tiles * PlayerBody.TILE_SIZE:
		# la-espera: beside what they leave on, out in the sun: where to wait.
		key = _where_shade_is(&"rest_hint_wait_shade", body)
	elif why == Note.NO_FIRE and _tip_due(body):
		key = &"rest_night_tip" if needed <= 1 else &"rest_night_tip_party"
	elif why == Note.NO_SHADE and body.meters.energy < body.meters.tuning.breather_energy_cap:
		# lo-que-cuesta: worn out at siesta time, out in the sun: where to lie down.
		key = _where_shade_is(&"rest_hint_roof", body)
	if key.is_empty():
		return ""
	var locale: String = CoopSession.locale_of(_session)
	var line: String = _texts().line(key, locale) % InputLabels.label_for(ACTION, _device, _texts(), locale)
	if key == &"rest_hint_wait" and _forecast(body, true, 0.0).after(maxf(DayClock.NIGHT_START_S - body.climate.time_of_day_s, 1.0)).energy > 0.0:
		# lo-que-cuesta: nobody knows how long the wait is, so it says that it gives energy and not how much; and
		# not to a stomach that would be empty by nightfall, which gets up with less.
		return "%s %s" % [line, _texts().line(&"rest_wait_pays", locale)]
	return line + _offer_here(body, locale)


# el-sueno-cunde: what lying down here would still give this peer's player: what is missing, or what the
# hours left of the night or the siesta, or the only fire's wood, or the Sed, have time for. The wait ends when nobody can
# say, so it promises nothing. al-despertar: the Salud too, given or eaten by hunger, and the Ánimo that a night
# with no light takes.
func _offer_here(body: PlayerBody, locale: String) -> String:
	var out: RestForecast.Outcome = _what_comes(body)
	return SleepLines.offer(out.energy, _texts(), locale, out.said_health(), minf(out.dark, body.meters.morale), out.by_hunger()) if out != null else ""


# al-despertar: what lying down here now would leave `body` with; null where they cannot, for the wait, and on a client
# for whoever goes down by what is already on them, since only the host knows when.
func _what_comes(body: PlayerBody) -> RestForecast.Outcome:
	var kind: State = kind_for(body) if refusal_for(body) == Note.NONE else State.AWAKE
	if kind != State.SLEEP and kind != State.SIESTA:
		return null
	var plan: RestForecast = _forecast(body, kind == State.SIESTA)
	if plan.goes_down:
		return null
	var hours_s: float = minf(_hours_left_s(kind), _ground_left_s(body))
	var out: RestForecast.Outcome = plan.after(hours_s if kind == State.SIESTA else minf(hours_s, _bed_left_s(body)))
	if kind == State.SLEEP and not _is_host():
		# A client knows a fire's wood to the ten seconds below, and a stomach may empty in them.
		out = out.or_worse(plan.after(minf(hours_s, _bed_left_s(body, true))))
	return out


# al-despertar: how long the clock and the sky let a siesta, or the night's sleep, go on: the storm that a siesta
# waits out gets everybody up when it passes.
func _hours_left_s(kind: State) -> float:
	var now_s: float = _session.climate.time_of_day_s
	if kind != State.SIESTA:
		return SleepLines.night_left_s(now_s)
	var left_s: float = tuning.siesta_end_s - now_s
	var storm := HurricaneKeeper.of(_session)
	return minf(left_s, storm.left_s()) if storm != null and storm.is_blowing() else left_s


# al-despertar: how long the ground under `body` stays dry: the tide comes in over whoever sleeps on its sand.
func _ground_left_s(body: PlayerBody) -> float:
	var tide := TideKeeper.of(_session)
	return tide.dry_left_s(body.cell()) if tide != null else INF


# al-despertar: a siesta, or the wait for the dark (`by_day`), or the night's sleep of `body` where it stands.
func _forecast(body: PlayerBody, by_day: bool, thirst_per_s: float = tuning.siesta_thirst_per_s) -> RestForecast:
	var plan := RestForecast.of(body, _is_host(), Recuerdos.holder_factor(body, ModifierData.Stat.MORALE_DRAIN))
	plan.energy_per_s = tuning.siesta_energy_per_s if by_day else tuning.sleep_energy_per_s
	plan.thirst_per_s = thirst_per_s if by_day else 0.0
	plan.heal_per_s = tuning.heal_health_per_s
	plan.heal_hunger_min = tuning.heal_hunger_min
	# Under a roof nobody is woken when the fire dies: they go on without it.
	if plan.dark_now:
		plan.dark_from_s = 0.0
	elif _has_roof(body):
		plan.dark_from_s = _fires_last_s(body)
	# The flood that gets them up in a cave's low chamber takes its own.
	var tide := TideKeeper.of(_session)
	if tide != null:
		var takes: Dictionary[DataEnums.Meter, float] = tide.catch_takes(body.cell())
		for meter: DataEnums.Meter in takes:
			plan.add_due(tide.dry_left_s(body.cell()), meter, takes[meter])
	return plan


# el-sueno-cunde: how long `body` could sleep where it stands before the last fire in reach dies: no end under
# a roof. `at_most`: the longest it can be, on a client. al-despertar: whoever carries wood for it is woken once as it
# burns low, to feed it, and what that sleep gave until then is what is said.
func _bed_left_s(body: PlayerBody, at_most: bool = false) -> float:
	if _has_roof(body):
		return INF
	var crafting: CraftingTuning = body.inventory.tuning
	var feeds: bool = not _fires_low(body) and body.inventory.count_id(crafting.fire_feed_item_id) > 0
	return _fires_last_s(body, at_most, crafting.fire_low_s if feeds else 0.0)


# How long the last of the fires in reach of `body` burns yet. Only the host counts a fire's seconds; a client
# knows them to the ten below (`Fire.tens_left`), or with `at_most` to the ten above. `kept_s`: the last of the wood,
# which is not slept through; the rain, and on the last sandbar the flood, put a fire out whatever wood it has.
func _fires_last_s(body: PlayerBody, at_most: bool = false, kept_s: float = 0.0) -> float:
	var left_s: float = 0.0
	var tide := TideKeeper.of(_session)
	for node: Node2D in _fires_near(body):
		var fire := node as Fire
		if fire == null:
			return INF
		var wood_s: float = fire.burn_left_s if _is_host() else (fire.tens_left + int(at_most)) * 10.0
		var flood_s: float = tide.dry_left_s(CreatureNav.cell_of(fire.global_position)) if tide != null and tide.bar_floods else INF
		left_s = maxf(left_s, minf(maxf(wood_s - kept_s, 0.0), minf(_rained_out_in_s(fire), flood_s)))
	return left_s


# al-despertar: seconds until the rain that falls, or that is called, puts `fire` out; INF with none, or with one that
# stops sooner.
func _rained_out_in_s(fire: Fire) -> float:
	var sky: WeatherCycle = _session.sky.weather if _session.sky != null else null
	if sky == null:
		return INF
	if sky.current != null and sky.current.fire_extinguish_s >= 0.0:
		var left_s: float = fire.rain_left_s(sky.current.fire_extinguish_s)
		return INF if sky.current_left_s > 0.0 and sky.current_left_s < left_s else left_s
	if sky.pending != null and sky.pending.fire_extinguish_s >= 0.0:
		return maxf(sky.pending_in_s, 0.0) + sky.pending.fire_extinguish_s
	return INF


# el-sueno-cunde: the energy of this peer's own player, over their closed eyes; al-despertar: beside it their
# Salud, when they lay down hurt or lose some meanwhile. Each with the arrow of what it really does (MeterTrend,
# as on the HUD's own bars): insects can take more than a rest gives.
func _draw_bars(delta: float) -> void:
	var body := _local_body()
	if body == null:
		return
	var meters: SurvivalMeters = body.meters
	overlay.show_energy(meters.energy, _watch(meters, DataEnums.Meter.ENERGY, delta))
	overlay.show_health(meters.health, meters.health < meters.health_max - SleepLines.HURT_SLACK, _watch(meters, DataEnums.Meter.HEALTH, delta))


# The arrow of `meter` after one more drawn frame of it.
func _watch(meters: SurvivalMeters, meter: DataEnums.Meter, delta: float) -> MeterTrend.Mark:
	if not _rest_trends.has(meter):
		_rest_trends[meter] = MeterTrend.for_meter(meter, meters.tuning)
	_rest_trends[meter].observe(meters.value(meter), delta)
	return _rest_trends[meter].mark()


# With an eye open the HUD's own bars show their arrows; what is told under the title still goes by them.
func _watch_rest(delta: float) -> void:
	var body := _local_body()
	if body != null:
		_watch(body.meters, DataEnums.Meter.ENERGY, delta)
		_watch(body.meters, DataEnums.Meter.HEALTH, delta)


# Which way the Salud of this peer's own player has gone lately, while they lie there.
func _health_mark() -> MeterTrend.Mark:
	var trend: MeterTrend = _rest_trends.get(DataEnums.Meter.HEALTH)
	return trend.mark() if trend != null else MeterTrend.Mark.NONE


# te-esperan: the party's count, and once a sleeper's energy has nothing left to gain, that it has.
# al-despertar: before that, what takes from them while they lie there. A bed cares for whoever is in it: no
# hunger nor thirst takes anything there, and nothing mends before its day is over.
func _sleep_count_text(state: State, locale: String) -> String:
	var count: String = waiting_text()
	var body := _local_body()
	if body == null or state == State.BED:
		return count
	var more: String = SleepLines.trouble(body.meters, not MeterWhy.bites_on(body).is_empty(), _texts(), locale)
	if more.is_empty() and (state == State.SLEEP or state == State.SIESTA):
		more = SleepLines.full(body.meters, _texts(), locale, tuning.heal_hunger_min, _health_mark())
	if more.is_empty():
		return count
	return more if count.is_empty() else "%s. %s" % [count, more]


# el-sueno-que-paga: this peer's time awake this night with nowhere to sleep; a new night starts it, and
# the count of what was slept, again.
func _count_bedless(delta: float, state: State) -> void:
	var body := _local_body()
	var night: bool = body != null and body.climate != null and body.climate.phase == DataEnums.DayPhase.NIGHT
	if night != _was_night:
		_was_night = night
		_bedless_s = 0.0
		if night:
			_told_slept_s = 0.0
	if night and state == State.AWAKE and not body.menu_holds_input and refusal_for(body) == Note.NO_FIRE:
		_bedless_s += delta


# el-sueno-que-paga: whether to tell this player now how the night goes by: once a night, a moment into
# it, while there is night left worth the fire, there is nothing to leave on (they should leave instead) and
# nothing is coming that they know of. la-misma-noche: nor while a friend is at sea, for time does not race then.
func _tip_due(body: PlayerBody) -> bool:
	if _friend_at_sea():
		return false
	if _bedless_s < tuning.night_tip_after_s or _bedless_s >= tuning.night_tip_after_s + tuning.night_tip_s:
		return false
	# dicho-como-es: with a hurricane warned the goal says to tie the raft and find a roof, so nobody is
	# told to sit by a fire and let the clock fly.
	if _storm() or _threat():
		return false
	return SleepLines.night_left_s(body.climate.time_of_day_s) >= tuning.night_tip_left_s and not Objective.can_leave(_session)


func _open_eyes() -> void:
	_clear_cover()
	_rest_trends.clear()
	if is_instance_valid(overlay):
		overlay.open_eyes()


func _clear_cover() -> void:
	if _holding_fade and is_instance_valid(fade):
		fade.fade_in(tuning.open_eyes_s)
	_holding_fade = false


# el-sueno-claro: the island (and this keeper with it) lives in the shell's world SubViewport, and a
# CanvasLayer draws into the viewport it sits in: the overlay's lines were painted into the world's
# picture, which the fade covers whole, so a sleeper saw a blank screen. The overlay moves beside the
# fade (the window's viewport), on the layer above it, and goes when this keeper goes. (A
# `custom_viewport` across the two trees trips engine errors when the island is freed.)
func _lift_overlay() -> void:
	if not is_instance_valid(overlay):
		return
	var screen := _fade()
	if screen == null or not screen.is_inside_tree():
		return
	var beside: Node = screen.get_parent()
	if overlay.get_parent() != beside and beside != null:
		overlay.session = _session
		overlay.reparent(beside, false)
	# Above the fade, the hint and the short lines would show through a cover that is not ours (travel,
	# the run's end): only our own closed eyes have lines over them.
	# las-letras-en-su-sitio: and our own opening ones, whose lines go down with the dark.
	overlay.visible = _holding_fade or local_state() != State.AWAKE or not screen.is_busy() or (overlay.is_leaving() and screen.phase == ScreenFade.Phase.IN)


# The shell's fade: the first ScreenFade that is a child of one of our ancestors.
func _fade() -> ScreenFade:
	if not is_instance_valid(fade):
		fade = ScreenFade.over(get_parent())
	return fade


func _local_body() -> PlayerBody:
	return _body(_local_id())


# This peer's id, or 0 with no live connection (outside the tree, or the host was lost): asking a
# closed peer for its id is an engine error.
func _local_id() -> int:
	if not is_inside_tree():
		return 0
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return 0
	return multiplayer.get_unique_id()


func _is_host() -> bool:
	return _local_id() == HOST_ID


func _body(peer: int) -> PlayerBody:
	return _session.body(peer) if is_instance_valid(_session) else null


func _texts() -> HudText:
	if _text == null:
		_text = HudText.load_default()
	return _text
