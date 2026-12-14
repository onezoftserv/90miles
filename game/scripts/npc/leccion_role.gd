class_name LeccionRole
extends NpcRole
## la-leccion (npcs-dialogue "Caridad asks at night", "Three finds of Polaris", "Caridad's charts",
## "The lesson is the host's"): Caridad's *La lección*. At night under a clear sky she asks a player
## she has met to point at Polaris; three finds two in-game hours apart lift their Navegación two
## levels, made one of their own skills for the run. Her charts, given at the run's first find in
## front of her, open the same sky anywhere at night ("Mirar el cielo") for whoever holds them.
## - Host: each player's finds, the time of their last, the hold after a wrong pick and the sky last
##   opened for them, keyed by their body (a rejoin keeps them); whether her charts were given. `talk`
##   notes whether the talker had met her before; `reword` ends her talk with her lesson line for the
##   moment (the ask, which opens a sky for that player, the wait, the clouds, or once by day the
##   come-back-tonight line), unless the talk's last line opens a choice or the talk asked or paid
##   one of her favours (that talk is the favour's; the lesson waits for the next). A pick is taken only as
##   `decide` says; her answers go through her talk, the charts' answers as the player's own bubble.
##   The charts' use reaches this role through the session (`CoopSession.looked_up`).
## - The peer that talked: holds the sky offered (`offer_sky`) and opens the panel when her talk runs
##   to its end (`talk_finished`); a sky from the charts opens at once.
## Works the same with exactly one player offline: every call is local.

## Host: `player` counted a find; `finds` is their count now.
signal found(player: PlayerBody, finds: int)
## Host: `player` pointed at `star_id`, which is not the pole star.
signal missed(player: PlayerBody, star_id: StringName)
## This peer: a sky it may answer arrived.
signal sky_offered(mode: LeccionTuning.SkyMode)
## This peer: its player said the bubble line of `moment` (LeccionTuning.player_lines).
signal line_said(moment: StringName)

const NODE_NAME: StringName = &"Leccion"
## A sanity bound on a client's message (a star id; a moment's name from the host).
const MAX_ID_LENGTH: int = 32
## One player's openings are numbered from a base under this, from the run seed and their body.
const VIEW_BASE: int = 100000
## Her answer to a find, and the player's line with her charts, by the count reached.
const FOUND_MOMENTS: Array[StringName] = [&"found_1", &"found_2", &"found_3"]
const ASK: StringName = &"ask"
const AGAIN: StringName = &"again"
const TONIGHT: StringName = &"tonight"
const CLOUDY: StringName = &"cloudy"
const WAIT: StringName = &"wait"
const WRONG: StringName = &"wrong"
const FOUND_SHARED: StringName = &"found_1_shared"
const FOUND_KNOWN: StringName = &"found_known"

var tuning: LeccionTuning = LeccionTuning.standard()
## This peer's sky panel, or null before `open` and after the HUD goes.
var panel: SkyPanel
## This peer: the sky it may answer, {field, view, turn, mode, at_ms}, or {}.
var offered: Dictionary = {}
# Host: body instance id -> {finds: int, last_s: float, held_until_s: float, told: bool,
# hinted: bool, opened: int, sky: {mode, night, view} or {}}.
var _progress: Dictionary[int, Dictionary] = {}
var _charts_given: bool = false
# Host: the talker of the talk being worded, whether they had met her before it, and whether it
# asked or paid one of her favours.
var _talker: int = 0
var _was_met: bool = false
var _favour_talk: bool = false


func node_name() -> StringName:
	return NODE_NAME


func _ready() -> void:
	if keeper != null and is_instance_valid(keeper.session):
		keeper.session.looked_up.connect(_on_looked_up)


func open(hud: RunHud) -> void:
	panel = SkyPanel.new()
	hud.add_child(panel)
	panel.bind(session(), hud)
	panel.opened.connect(func() -> void: hud.list_open = true)
	panel.closed.connect(func() -> void: hud.list_open = false)
	panel.pointed.connect(send_pick)


# --- the host's state -------------------------------------------------------------------------------

## Host: the lesson's state of `player` (made on first use; see the class comment).
func progress_of(player: PlayerBody) -> Dictionary:
	var key: int = player.get_instance_id()
	if not _progress.has(key):
		_progress[key] = {"finds": 0, "last_s": -INF, "held_until_s": -INF, "told": false, "hinted": false, "opened": 0, "sky": {}}
	return _progress[key]


## Host: how many finds `player` has counted (0 for none).
func finds_of(player: PlayerBody) -> int:
	if player == null or not _progress.has(player.get_instance_id()):
		return 0
	return int(_progress[player.get_instance_id()]["finds"])


## Host: whether her charts were given this run.
func charts_given() -> bool:
	return _charts_given


## Host: whether the sky over `player` is clear: a clear weather and the norte not yet greyed.
func sky_clear(player: PlayerBody) -> bool:
	var world: WorldSky = sky()
	if world == null or NorteTuning.standard().clouds(world.norte):
		return false
	var weather_id: StringName = player.climate.weather_id if player != null and player.climate != null else world.weather.current.id
	return ConditionCheck.weather_is_clear(weather_id)


## Host: whether `player` must wait before a find counts (too soon after their last, or held).
func waits(player: PlayerBody) -> bool:
	var progress: Dictionary = progress_of(player)
	var now: float = _now_s()
	if now < float(progress["held_until_s"]):
		return true
	return int(progress["finds"]) > 0 and now - float(progress["last_s"]) < tuning.gap_s()


# --- her talk (host) ----------------------------------------------------------------------------------

func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	_talker = player.get_instance_id() if player != null else 0
	_was_met = id == tuning.teacher and player != null and npc_talk != null and npc_talk.has_met(_talker)
	_favour_talk = false
	return {}


# Host: this talk paid one of her favours (its thanks) or asked one (its offer): it is the favour's.
func favour_done(id: StringName) -> void:
	if id == tuning.teacher:
		_favour_talk = true


func favour_asked(id: StringName, _quest_id: StringName) -> void:
	if id == tuning.teacher:
		_favour_talk = true


func reword(id: StringName, lines: Array[StringName], player: PlayerBody, npc_talk: NpcTalk) -> Array[StringName]:
	var was_met: bool = _was_met and not _favour_talk and player != null and _talker == player.get_instance_id()
	_was_met = false
	_favour_talk = false
	if id != tuning.teacher or not was_met or not is_host():
		return lines
	if not lines.is_empty() and not NpcChoices.offered(npc_talk, lines[lines.size() - 1], player).is_empty():
		return lines
	var moment: StringName = _moment_for(player)
	if moment.is_empty():
		return lines
	var said: Array[StringName] = lines.duplicate()
	said.append_array(tuning.lines_for(moment))
	if moment == ASK or moment == AGAIN:
		_open_sky(player, LeccionTuning.SkyMode.GUIDED if moment == ASK else LeccionTuning.SkyMode.TEACHER)
	return said


# Host: what her talk with `player` ends with now, or "" for nothing.
func _moment_for(player: PlayerBody) -> StringName:
	var progress: Dictionary = progress_of(player)
	if int(progress["finds"]) >= tuning.finds:
		return &""
	if _night_id() < 0:
		if int(progress["finds"]) == 0 and not bool(progress["told"]):
			progress["told"] = true
			return TONIGHT
		return &""
	if not sky_clear(player):
		return CLOUDY
	if waits(player):
		return WAIT
	return AGAIN if bool(progress["hinted"]) else ASK


# --- her charts (host) ----------------------------------------------------------------------------------

# Host: `player` held her charts up to the night sky (ItemUser, through the session). The use's own
# conditions already refused day and rain; the norte's clouds, the wait and the hold say so in a
# bubble; else a sky opens for them.
func _on_looked_up(player: PlayerBody) -> void:
	if not is_host() or not NpcRole.can_act(player) or _night_id() < 0:
		return
	if not sky_clear(player):
		_say_line(player, CLOUDY)
		return
	if int(progress_of(player)["finds"]) < tuning.finds and waits(player):
		_say_line(player, WAIT)
		return
	_open_sky(player, LeccionTuning.SkyMode.CHARTS)


# --- the sky -------------------------------------------------------------------------------------------

# Host: a sky opens for `player`: noted as the one they may answer tonight and sent to their peer.
func _open_sky(player: PlayerBody, mode: LeccionTuning.SkyMode) -> void:
	var progress: Dictionary = progress_of(player)
	progress["opened"] = int(progress["opened"]) + 1
	var view: int = absi(hash([_field_seed(), player.get_instance_id()])) % VIEW_BASE + int(progress["opened"])
	var world: WorldSky = sky()
	var turn: float = PolarisSky.turn_at(tuning, _field_seed(), world.clock.day, world.clock.time_of_day_s)
	progress["sky"] = {"mode": mode, "night": _night_id(), "view": view}
	var peer: int = session().peer_of(player)
	if _reaches(peer):
		offer_sky.rpc_id(peer, _field_seed(), view, turn, mode)


## The peer of the player a sky was opened for, from the host: the sky it may answer. A sky from
## her charts opens at once; one from her ask waits for her talk to run to its end.
@rpc("authority", "call_local", "reliable")
func offer_sky(field: int, view: int, turn: float, mode: int) -> void:
	if not _is_from_host() or mode < 0 or mode >= LeccionTuning.SkyMode.size():
		return
	offered = {"field": field, "view": view, "turn": turn, "mode": mode, "at_ms": Time.get_ticks_msec()}
	sky_offered.emit(mode as LeccionTuning.SkyMode)
	if mode == LeccionTuning.SkyMode.CHARTS:
		open_offered()


# This peer: its talk with her ran to the end. Her ask in it opens the sky she offered.
func talk_finished(id: StringName) -> void:
	if id != tuning.teacher or offered.is_empty() or int(offered["mode"]) == LeccionTuning.SkyMode.CHARTS:
		return
	var asks: Array[StringName] = tuning.lines_for(ASK)
	asks.append_array(tuning.lines_for(AGAIN))
	for line_id: StringName in keeper.last_heard:
		if asks.has(line_id):
			open_offered()
			return


## This peer: opens the panel on the sky offered, turned on by the time since it arrived. Returns
## whether it opened.
func open_offered() -> bool:
	if panel == null or not is_instance_valid(panel) or offered.is_empty():
		return false
	var mode: LeccionTuning.SkyMode = int(offered["mode"]) as LeccionTuning.SkyMode
	var shown := PolarisSky.make(tuning, int(offered["field"]), int(offered["view"]))
	var waited_s: float = maxf(float(Time.get_ticks_msec() - int(offered["at_ms"])) / 1000.0, 0.0)
	var turn: float = float(offered["turn"]) + waited_s * tuning.turn_deg_per_hour / DayClock.HOUR_S
	var anchor: Node2D = session().body(session().multiplayer.get_unique_id())
	var reach: float = IslandLayout.TILE
	var teacher_name: String = ""
	if mode != LeccionTuning.SkyMode.CHARTS:
		anchor = keeper.body_of(tuning.teacher)
		reach = tuning.reach_tiles * IslandLayout.TILE
		var npc_talk: NpcTalk = keeper.talk_of(tuning.teacher)
		teacher_name = npc_talk.npc.get_display_name(panel.locale) if npc_talk != null else ""
	if anchor == null:
		return false
	if not panel.show_sky(shown, turn, mode, anchor, reach, teacher_name):
		return false
	offered = {}
	return true


# --- the pick ------------------------------------------------------------------------------------------

## This peer's player points at `star_id` in the sky panel.
func send_pick(star_id: StringName) -> void:
	pick.rpc_id(CoopSession.HOST_ID, String(star_id))


## Host, from any peer: its player points at star `star`.
@rpc("any_peer", "call_local", "reliable")
func pick(star: String) -> void:
	if not multiplayer.is_server() or star.length() > MAX_ID_LENGTH:
		return
	decide(_sender(), StringName(star))


## Host: the pick of `star_id` by the player of `peer`. Taken only from a player who can act, for the
## sky last opened for them, tonight, of a star that sky holds and, for a sky from her ask, within
## her reach; it spends the sky. Polaris counts a find (after the wait, which the opening already
## checked), any other star holds them an hour. Returns whether it was taken.
func decide(peer: int, star_id: StringName) -> bool:
	var player: PlayerBody = session().body(peer)
	if not NpcRole.can_act(player) or not _progress.has(player.get_instance_id()):
		return false
	var progress: Dictionary = progress_of(player)
	var opened: Dictionary = progress["sky"]
	if opened.is_empty() or _night_id() < 0 or int(opened["night"]) != _night_id():
		return false
	if not PolarisSky.make(tuning, _field_seed(), int(opened["view"])).has_star(star_id):
		return false
	var mode: LeccionTuning.SkyMode = int(opened["mode"]) as LeccionTuning.SkyMode
	if mode != LeccionTuning.SkyMode.CHARTS:
		var teacher_body: NpcBody = keeper.body_of(tuning.teacher)
		if teacher_body == null or player.global_position.distance_to(teacher_body.global_position) > tuning.reach_tiles * IslandLayout.TILE:
			return false
	progress["sky"] = {}
	if mode == LeccionTuning.SkyMode.GUIDED:
		progress["hinted"] = true
	if star_id == tuning.pole_star:
		_find(player, progress, mode)
	else:
		_miss(player, progress, mode, star_id)
	return true


func _find(player: PlayerBody, progress: Dictionary, mode: LeccionTuning.SkyMode) -> void:
	if int(progress["finds"]) >= tuning.finds:
		_say_line(player, FOUND_KNOWN)
		return
	var count: int = int(progress["finds"]) + 1
	progress["finds"] = count
	progress["last_s"] = _now_s()
	found.emit(player, count)
	if count >= tuning.finds:
		for effect: EffectData in tuning.rewards:
			EffectApplier.apply(effect, player, player)
	var moment: StringName = FOUND_MOMENTS[clampi(count, 1, FOUND_MOMENTS.size()) - 1]
	if mode == LeccionTuning.SkyMode.CHARTS:
		_say_line(player, moment)
		return
	if count == 1 and not _give_charts(player):
		moment = FOUND_SHARED
	_answer(player, moment)


func _miss(player: PlayerBody, progress: Dictionary, mode: LeccionTuning.SkyMode, star_id: StringName) -> void:
	missed.emit(player, star_id)
	if int(progress["finds"]) < tuning.finds:
		progress["held_until_s"] = _now_s() + tuning.hold_s()
	if mode == LeccionTuning.SkyMode.CHARTS:
		_say_line(player, WRONG)
	else:
		_answer(player, tuning.wrong_moment(star_id))


# Host: her charts go to `player` (at her feet when they do not fit), once a run. Returns whether
# they were given now.
func _give_charts(player: PlayerBody) -> bool:
	if _charts_given:
		return false
	_charts_given = true
	var left: int = 1 - player.inventory.add(tuning.charts_item, 1)
	if left > 0:
		var teacher_body: NpcBody = keeper.body_of(tuning.teacher)
		session().spawn_pickup(tuning.charts_item, left, teacher_body.position if teacher_body != null else player.position)
	return true


# Host: she says her lines for `moment` to `player` alone.
func _answer(player: PlayerBody, moment: StringName) -> void:
	var lines: Array[StringName] = tuning.lines_for(moment)
	if lines.is_empty():
		return
	if keeper.choices != null:
		keeper.choices.note_said(player, tuning.teacher, lines)
	keeper.say_to(player, tuning.teacher, lines, false)


# Host: `player` says the bubble line of `moment` on their own peer.
func _say_line(player: PlayerBody, moment: StringName) -> void:
	var peer: int = session().peer_of(player)
	if _reaches(peer):
		say_line.rpc_id(peer, String(moment))


## The peer of the player who looked, from the host: its player says the line of `moment`.
@rpc("authority", "call_local", "reliable")
func say_line(moment: String) -> void:
	if not _is_from_host() or moment.length() > MAX_ID_LENGTH or not tuning.player_lines.has(StringName(moment)):
		return
	line_said.emit(StringName(moment))
	var own: PlayerBody = session().body(session().multiplayer.get_unique_id())
	if own != null and ConditionCheck.can_speak(own):
		session().show_bubble(own, tuning.player_line(StringName(moment), CoopSession.locale_of(session())), null, tuning.bubble_s)


# --- helpers -------------------------------------------------------------------------------------------

# Host: whether a message to `peer` would reach it (the host itself, or a connected peer).
func _reaches(peer: int) -> bool:
	var run_session: CoopSession = session()
	return peer == run_session.multiplayer.get_unique_id() or (run_session.peer_ids().has(peer) and not run_session.is_dropped(peer))


func _field_seed() -> int:
	return keeper.travel.run_seed() if keeper != null and is_instance_valid(keeper.travel) else 0


# The run's clock as one number of seconds (days included).
func _now_s() -> float:
	var world: WorldSky = sky()
	return float(world.clock.day) * DayClock.DAY_S + world.clock.time_of_day_s if world != null else 0.0


# The day number of the night now, or -1 when it is not night.
func _night_id() -> int:
	var world: WorldSky = sky()
	if world == null or world.clock.phase() != DataEnums.DayPhase.NIGHT:
		return -1
	return world.clock.day
