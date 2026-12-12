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
## thirst, a dead fire or any press of their own wakes one. Dawn wakes them all, and whoever slept
## long enough gets the full night's energy (`SurvivalMeters.sleep_night`).
##
## Each peer draws its own player's closed eyes with the ScreenFade and the RestOverlay, and a mark
## over every resting body. Drawing never changes what the host does.

## Every peer: who rests changed (the party count with it).
signal rest_changed
## Host: `peer`'s player woke, and why (a Note).
signal woke(peer: int, why: int)

enum State {
	AWAKE,
	SIESTA,
	SLEEP,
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
}

const NODE_NAME: StringName = &"Rest"
const ACTION: StringName = &"rest"
const HOST_ID: int = CoopSession.HOST_ID
const MARK_NAME: StringName = &"RestMark"
const MARK_OFFSET: Vector2 = Vector2(-2.0, -44.0)
const CREATURES_NAME: String = "Creatures"
## Seconds between two looks at whether this peer's player could rest here (the hint).
const HINT_EVERY_S: float = 0.25
## Steps of sleep do not add up exactly: this close to the full night counts as the full night.
const SLEPT_EPSILON_S: float = 0.001
## The lines in hud_text.tres (`lines`): one per Note, then the eyes-closed lines and the hints.
const NOTE_KEYS: Dictionary[int, StringName] = {
	Note.NOT_TIME: &"rest_not_time",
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
	Note.WOKE_RESTED: &"rest_woke_rested",
}
const LINE_KEYS: Array[StringName] = [&"rest_siesta", &"rest_sleep", &"rest_count", &"rest_get_up", &"rest_hint_siesta", &"rest_hint_sleep"]

var tuning: RestTuning = RestTuning.standard()
## This peer's screen fade (the shell's). Found by itself when not given; none in a bare test.
var fade: ScreenFade = null
var overlay: RestOverlay = null
## Host: whether a threat that wakes the party is under way (a raid's warning or march, a squad
## landing). The default asks the island's creature spawner.
var threat_source: Callable = Callable()
## Host: how fast the simulation runs now (1 or `sleep_rate`). The default sets the engine's time
## scale, which every host timer, the clock and the physics steps follow.
var rate_sink: Callable = _set_engine_rate
## Host: the rate now.
var rate: float = 1.0
## Every peer: how many of the party sleep, and how many must for the night to go faster.
var asleep: int = 0
var needed: int = 0
## Every peer: the last line shown to this peer's player (a Note), for the tests.
var last_note: int = Note.NONE

var _session: CoopSession
## Cells under a roof (the layout's hut): a night there needs no fire.
var _roof: Dictionary[Vector2i, bool] = {}
## Every peer: each resting peer's State.
var _states: Dictionary[int, int] = {}
## Host: seconds of this night each peer has slept, and each resting peer's health a step ago.
var _slept_s: Dictionary[int, float] = {}
var _health: Dictionary[int, float] = {}
var _night: bool = false
var _dirty: bool = false
## This peer: whether its player's eyes are closed by us, and the hint's clock.
var _holding_fade: bool = false
var _shown_state: int = State.AWAKE
var _hint_left_s: float = 0.0
var _device: InputLabels.Device = InputLabels.Device.KEYBOARD
var _text: HudText = null


## Every peer: keeps the rest of `session`'s players; `roof_cells` are the cells under a roof. Call
## once, with this node in `session`.
func setup(session: CoopSession, roof_cells: Array[Vector2i] = []) -> void:
	_session = session
	_roof.clear()
	for cell: Vector2i in roof_cells:
		_roof[cell] = true
	_night = session.climate.phase == DataEnums.DayPhase.NIGHT
	session.join_state_sent.connect(_send_all)
	if overlay == null:
		overlay = RestOverlay.new()
		overlay.name = "RestOverlay"
		add_child(overlay)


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


func _physics_process(delta: float) -> void:
	if _session != null and _is_host():
		step(delta)


func _process(delta: float) -> void:
	if _session == null:
		return
	_draw_local(delta)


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
		if is_button and not event.is_action(&"toggle_fullscreen"):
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


## What `body` would do if it lay down now: a siesta at siesta time, sleep at night, else nothing.
func kind_for(body: PlayerBody) -> State:
	if body.climate.phase == DataEnums.DayPhase.NIGHT:
		return State.SLEEP
	if body.climate.phase == DataEnums.DayPhase.DAY and tuning.is_siesta_time(body.climate.time_of_day_s):
		return State.SIESTA
	return State.AWAKE


## Why `body` cannot lie down where it stands now, or Note.NONE. The threat is the host's to add
## (`rest_for`): a client does not know the raid's state.
func refusal_for(body: PlayerBody) -> Note:
	var kind: State = kind_for(body)
	if kind == State.AWAKE:
		return Note.NOT_TIME
	var cell: Vector2i = body.cell()
	if TerrainQuery.is_water(body.terrain.terrain_at(cell)):
		return Note.WET
	if body.meters.thirst <= 0.0:
		return Note.THIRST
	if kind == State.SIESTA:
		return Note.NONE if body.terrain.is_shaded(cell) else Note.NO_SHADE
	return Note.NONE if _has_bed(body) else Note.NO_FIRE


## The line of `note` in this session's language.
func note_text(note: int) -> String:
	var key: StringName = NOTE_KEYS.get(note, &"")
	return _texts().line(key, CoopSession.locale_of(_session)) if not key.is_empty() else ""


## "2 de 3 durmiendo", or "" for a party of one.
func count_text() -> String:
	if needed <= 1:
		return ""
	return _texts().line(&"rest_count", CoopSession.locale_of(_session)) % [asleep, needed]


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
		return Note.NOT_TIME
	if _states.has(peer):
		return Note.NONE
	var why: Note = refusal_for(body)
	if why != Note.NONE:
		return why
	var kind: State = kind_for(body)
	if kind == State.SLEEP and _threat():
		return Note.THREAT
	_states[peer] = kind
	_health[peer] = body.meters.health
	_dirty = true
	_share()
	return Note.NONE


## Host: `peer`'s player gets up, and is told `why` when it is not Note.NONE.
func wake_for(peer: int, why: Note) -> void:
	if not _states.has(peer):
		return
	_states.erase(peer)
	_health.erase(peer)
	_dirty = true
	if why != Note.NONE:
		_tell(peer, why)
	woke.emit(peer, why)
	_share()


## One host step: wakes whoever must wake, gives the siesta its energy and thirst, counts the
## night's sleep, ends the night at dawn and sets how fast time runs.
func step(delta: float) -> void:
	var night: bool = _session.climate.phase == DataEnums.DayPhase.NIGHT
	if night and not _night:
		_slept_s.clear()
	elif _night and not night:
		_dawn()
	_night = night
	for peer: int in _states.keys():
		_step_peer(peer, delta)
	if _sleepers() > 0 and _threat():
		for peer: int in _states.keys():
			if _states[peer] == State.SLEEP:
				wake_for(peer, Note.WOKE_THREAT)
	_share()
	_set_rate(tuning.sleep_rate if _all_asleep() else 1.0)


## Host: whether every living player on the island sleeps (a party of one: that one).
func all_asleep() -> bool:
	return _all_asleep()


## Host: seconds of this night `peer` has slept.
func slept_s(peer: int) -> float:
	return _slept_s.get(peer, 0.0)


func _step_peer(peer: int, delta: float) -> void:
	var body := _body(peer)
	if body == null or not _can_act(peer, body):
		wake_for(peer, Note.NONE)
		return
	var before: float = _health.get(peer, body.meters.health)
	_health[peer] = body.meters.health
	if body.meters.health < before - tuning.hit_epsilon:
		wake_for(peer, Note.WOKE_HIT)
		return
	if body.intent.direction != Vector2.ZERO or body.intent.interact_held or body.intent.run:
		wake_for(peer, Note.NONE)
		return
	if body.meters.thirst <= 0.0:
		wake_for(peer, Note.THIRST)
		return
	if _states[peer] == State.SIESTA:
		if kind_for(body) != State.SIESTA:
			wake_for(peer, Note.WOKE_SIESTA)
			return
		body.meters.rest(delta, tuning.siesta_energy_per_s, tuning.siesta_thirst_per_s)
		_heal(body, delta)
		return
	if kind_for(body) != State.SLEEP:
		# Dawn is `_dawn`'s to announce; this is a sleeper the clock left behind (a host sync).
		wake_for(peer, Note.NONE)
		return
	if not _has_bed(body):
		wake_for(peer, Note.WOKE_FIRE)
		return
	_slept_s[peer] = _slept_s.get(peer, 0.0) + delta
	_heal(body, delta)


# dayana: a companion who heals (Dayana, HEAL_PER_NIGHT) tends a resting player within her range:
# a full night's sleep beside her gives her whole amount, a siesta its share of the same rate.
func _heal(body: PlayerBody, delta: float) -> void:
	if tuning.full_night_s <= 0.0:
		return
	var per_night: float = CompanionSkill.heal_per_night_at(body)
	if per_night > 0.0:
		body.meters.add(DataEnums.Meter.HEALTH, per_night / tuning.full_night_s * delta)


# The night is over: whoever slept enough of it gets the full night's energy, and every sleeper
# gets up.
func _dawn() -> void:
	for peer: int in _slept_s.keys():
		var body := _body(peer)
		var rested: bool = body != null and not body.meters.dead and _slept_s[peer] >= tuning.full_night_s - SLEPT_EPSILON_S
		if rested:
			body.meters.sleep_night()
		if _states.get(peer, State.AWAKE) == State.SLEEP:
			wake_for(peer, Note.WOKE_RESTED if rested else Note.WOKE_DAWN)
		elif rested:
			_tell(peer, Note.WOKE_RESTED)
	_slept_s.clear()
	for peer: int in _states.keys():
		if _states[peer] == State.SLEEP:
			wake_for(peer, Note.WOKE_DAWN)


# Whether `body` may rest at all: alive, on its feet, free and on the island.
func _can_act(peer: int, body: PlayerBody) -> bool:
	if body.meters.dead or body.meters.downed or body.meters.last_stand or body.captive:
		return false
	return not body.left_island and not body.taken and not _session.has_left(peer)


# A lit fire near enough, or a roof overhead.
func _has_bed(body: PlayerBody) -> bool:
	if _roof.has(body.cell()):
		return true
	var reach_px: float = tuning.sleep_fire_radius_tiles * PlayerBody.TILE_SIZE
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and body.global_position.distance_to(fire.global_position) <= reach_px:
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
		if _states.get(peer, State.AWAKE) == State.SLEEP:
			count += 1
	return count


func _all_asleep() -> bool:
	var party: Array[int] = _party()
	return not party.is_empty() and _sleepers() == party.size()


func _threat() -> bool:
	if threat_source.is_valid():
		return bool(threat_source.call())
	return island_threat(_session)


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


static func _set_engine_rate(next: float) -> void:
	Engine.time_scale = next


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
		receive_note.rpc_id(peer, note)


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


## Who rests, as the host says: `peers` and their `states` side by side, and the party count. A list
## that does not pair up, or a state that is none, is dropped.
func apply_rest(peers: PackedInt32Array, states: PackedByteArray, sleeping: int, party: int) -> void:
	if peers.size() != states.size() or peers.size() > NetPeers.MAX_PLAYERS:
		return
	var next: Dictionary[int, int] = {}
	for index: int in peers.size():
		if states[index] == State.SIESTA or states[index] == State.SLEEP:
			next[peers[index]] = states[index]
	_states = next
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


## Shows this peer's player the line of `note`.
func show_note(note: int) -> void:
	if not NOTE_KEYS.has(note):
		return
	last_note = note
	if overlay != null:
		overlay.note(note_text(note), tuning.note_s)


# The mark over a resting body, on every peer.
func _mark(body: PlayerBody, on: bool) -> void:
	var mark := body.get_node_or_null(NodePath(MARK_NAME)) as Label
	if on and mark == null:
		mark = Label.new()
		mark.name = MARK_NAME
		mark.text = tuning.mark_text
		mark.position = MARK_OFFSET
		mark.z_index = 20
		mark.add_theme_color_override(&"font_color", tuning.mark_color)
		body.add_child(mark)
	elif not on and mark != null:
		body.remove_child(mark)
		mark.free()


# This peer's own player: closed eyes while it rests, the lines over them, and the hint.
func _draw_local(delta: float) -> void:
	var state: State = local_state()
	var locale: String = CoopSession.locale_of(_session)
	if state != State.AWAKE:
		var screen := _fade()
		if screen != null:
			# Asked again every frame: the fade's safety time never opens a sleeper's eyes.
			screen.fade_out(tuning.sleep_color if state == State.SLEEP else tuning.siesta_color, tuning.close_eyes_s)
			_holding_fade = true
		if overlay != null:
			var title: StringName = &"rest_sleep" if state == State.SLEEP else &"rest_siesta"
			overlay.show_resting(_texts().line(title, locale), count_text() if state == State.SLEEP else "", _texts().line(&"rest_get_up", locale))
			overlay.hint("")
	elif _shown_state != State.AWAKE:
		_open_eyes()
	_shown_state = state
	if state != State.AWAKE or overlay == null:
		return
	_hint_left_s -= delta
	if _hint_left_s > 0.0:
		return
	_hint_left_s = HINT_EVERY_S
	overlay.hint(hint_text())


## The standing hint for this peer's player ("[R] Echar una siesta"), or "" when they cannot rest
## here now.
func hint_text() -> String:
	var body := _local_body()
	if body == null or not InputMap.has_action(ACTION) or not _can_act(_local_id(), body):
		return ""
	if refusal_for(body) != Note.NONE:
		return ""
	var key: StringName = &"rest_hint_sleep" if kind_for(body) == State.SLEEP else &"rest_hint_siesta"
	var locale: String = CoopSession.locale_of(_session)
	return _texts().line(key, locale) % InputLabels.label_for(ACTION, _device, _texts(), locale)


func _open_eyes() -> void:
	if _holding_fade and is_instance_valid(fade):
		fade.fade_in(tuning.open_eyes_s)
	_holding_fade = false
	if is_instance_valid(overlay):
		overlay.show_awake()


# The shell's fade: the first ScreenFade that is a child of one of our ancestors.
func _fade() -> ScreenFade:
	if is_instance_valid(fade):
		return fade
	fade = null
	var at: Node = get_parent()
	while at != null and fade == null:
		for child: Node in at.get_children():
			if child is ScreenFade:
				fade = child as ScreenFade
				break
		at = at.get_parent()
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
