class_name RadioSet
extends Interactable
## la-onda-corta (island-generation "El Loco's radio"; coop-networking "El Loco's radio on every peer"):
## the radio a POI names (PoiData.radio, a RadioData), stood by PoiFittings on its POI's cell (the radio
## cave's mouth) on every peer, under the same name. It is powered while a battery (its data's heavy find,
## laid near it by HeavyLoads.poi_finds) lies within the data's reach, read on each peer from its own copy
## of the island's heavy finds. Holding interact tunes it, and the host decides: no power, only static (a
## broadcast less than `between_s` ago), nothing left, or the next broadcast, which every listener (a
## player on the island within `hear_tiles`) reads on the note label and hears; a listener's first
## hearing in the stay gives the data's Ánimo. The first moment a battery powers it in the stay, the
## listeners read El Loco's quip. While the Miami contest is on the air (ConcursoKeeper) it is the
## contest's radio, and tuning is not offered. It draws its dial while powered and a few rising waves
## after a broadcast this peer heard; drawing never changes the simulation. Solo: the peer is the host
## and nothing is sent.

## This peer showed broadcast `id` (its player heard it).
signal broadcast_shown(id: StringName)
## This peer showed the line `key` (a refusal, or El Loco's quip).
signal line_shown(key: StringName)

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Radio_"
const HOST_ID: int = CoopSession.HOST_ID
const PROMPT: StringName = &"tune_radio"
## Its lines (HudText.lines): no power, only static, nothing left, El Loco's quip.
const DEAD_LINE: StringName = &"onda_corta_muerto"
const HISS_LINE: StringName = &"onda_corta_ruido"
const DONE_LINE: StringName = &"onda_corta_nada"
const ALIVE_LINE: StringName = &"onda_corta_viva"
const MORALE_CAUSE: StringName = &"onda_corta"
const TILE: float = float(IslandLayout.TILE)
## lo-que-se-prende: the window of the dial on the set in the cave mouth, from the radio's point (the cave's
## picture has it dark; ConcursoView lights the same one for the contest): pale green while powered, with
## its needle at the middle.
const DIAL_AT := Rect2(7.0, -15.0, 5.0, 3.0)
const DIAL_NEEDLE := Rect2(9.0, -15.0, 1.0, 3.0)
const DIAL := Color(0.62, 0.95, 0.62, 1.0)
const NEEDLE := Color(0.67, 0.2, 0.2, 1.0)
## The tip of the set's aerial, where what it says leaves it.
const AERIAL := Vector2(14.0, -24.0)
## The waves rising from the radio after a broadcast this peer heard, for WAVE_S seconds.
const WAVE := Color(1.0, 0.94, 0.78, 1.0)
const WAVE_S: float = 4.0
## What it draws (look_state): the dial while powered, the waves after a broadcast this peer heard.
const DIAL_SHOWN: int = 1
const WAVES_SHOWN: int = 2
## The host's answer to a tune.
enum Tune { NONE, DEAD, HISS, DONE, PLAYED }

var words: HudText = HudText.load_default()
var poi: PoiData = null
var data: RadioData = null
## The run seed: where the order of the broadcasts starts (RadioData.start_index).
var run_seed: int = 0
## Host: the broadcasts played this stay, in order.
var played: Array[StringName] = []
## Host: seconds until it can catch the next broadcast.
var hiss_left_s: float = 0.0
## Host: the peers whose first hearing this stay gave its Ánimo.
var heard_by: Array[int] = []
## Host: El Loco said his quip this stay.
var quipped: bool = false
## Host: tunes it decided, and the messages it sent (tests).
var tunes: int = 0
var sent_count: int = 0
## This peer: the broadcasts and lines it showed (tests).
var shown: Array[StringName] = []
var said: Array[StringName] = []
## This peer: seconds of waves left after a broadcast it heard (drawing).
var wave_left_s: float = 0.0
## The heavy finds' keeper to read the battery from: the session's unless a test hands its own.
var heavy: HeavyLoads = null
## Where the tuning sound goes: the AudioManager service unless a test hands its own.
var audio: Node = null

var _session: CoopSession = null
var _clock_s: float = 0.0
var _drawn: int = -1


func _init() -> void:
	# lo-que-se-prende: all it draws is light and sound, which the night's tint does not darken.
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = bright


## Every peer: follows `of_poi`'s radio in `session` (null in unit tests: then it is the host and sends
## nothing). Call once, with this node in the session.
func setup(session: CoopSession, of_poi: PoiData) -> void:
	_session = session
	poi = of_poi
	data = of_poi.radio if of_poi != null else null
	prompt_id = PROMPT
	hold_time_s = data.hold_s if data != null else 0.0
	priority = 0
	z_index = 1
	var seed_value: Variant = session.world_state.get("run_seed", 0) if session != null else 0
	run_seed = seed_value if seed_value is int else 0
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if session != null and not session.player_rebound.is_connected(_on_player_rebound):
		session.player_rebound.connect(_on_player_rebound)


# lo-que-ya-llevaba: a player who rejoins has heard what they had heard.
func _on_player_rebound(old_peer: int, new_peer: int, _rebound: PlayerBody) -> void:
	PeerBook.rename(heard_by, old_peer, new_peer)


func _physics_process(delta: float) -> void:
	advance(delta)


func _process(delta: float) -> void:
	step_look(delta)


## This peer's drawing, `delta` seconds on: the waves fade, and it redraws when its look changes or
## while the waves rise.
func step_look(delta: float) -> void:
	_clock_s += delta
	wave_left_s = maxf(wave_left_s - delta, 0.0)
	var look: int = look_state()
	if look != _drawn or (look & WAVES_SHOWN) != 0:
		_drawn = look
		queue_redraw()


## What it draws now on this peer: DIAL_SHOWN while powered, WAVES_SHOWN after a broadcast this peer
## heard; nothing while the contest is on the air (the contest draws its own glow there).
func look_state() -> int:
	if data == null or contest_on_air():
		return 0
	return (DIAL_SHOWN if powered() else 0) | (WAVES_SHOWN if wave_left_s > 0.0 else 0)


## Host: `delta` seconds: the static runs out, and the first moment a battery powers it in the stay the
## listeners read El Loco's quip.
func advance(delta: float) -> void:
	if not is_host() or data == null:
		return
	hiss_left_s = maxf(hiss_left_s - delta, 0.0)
	if not quipped and powered():
		quipped = true
		for peer: int in listeners():
			_tell_line(peer, ALIVE_LINE)


## Whether a battery lies within the data's reach of the radio, on this peer's copy of the finds.
func powered() -> bool:
	var keeper: HeavyLoads = _heavy()
	if data == null or keeper == null or data.battery_id.is_empty():
		return false
	return not keeper.loads_near(global_position, data.battery_id, data.power_tiles * TILE).is_empty()


## Whether the Miami contest is on the air on this island now (then the radio is the contest's).
func contest_on_air() -> bool:
	var contest: ConcursoKeeper = ConcursoKeeper.of(_session) if _session != null else null
	return contest != null and contest.on_air()


## Offered to a player who can act (alive, on their feet, nobody's captive, on the island), except while
## the contest is on the air. Why the host may still say no (no power, static, nothing left) is told on
## the hold.
func usable_by(by: Node) -> bool:
	var player := by as PlayerBody
	if data == null or player == null or not NpcRole.can_act(player) or player.captive:
		return false
	return DroneKeeper.on_the_island(player) and not contest_on_air()


## The next broadcast for `tuner`: the first not played this stay, counting on from where the run seed
## starts the order, whose conditions hold for `tuner`; null when none is left.
func next_broadcast(tuner: PlayerBody = null) -> TextEntryData:
	if data == null or data.broadcasts.is_empty():
		return null
	var count: int = data.broadcasts.size()
	var start: int = data.start_index(run_seed)
	for step: int in count:
		var entry: TextEntryData = data.broadcasts[(start + step) % count]
		if entry == null or played.has(entry.id):
			continue
		if not entry.conditions.is_empty() and not ConditionCheck.all_hold(entry.conditions, tuner):
			continue
		return entry
	return null


## Host: `by` tuned the radio (their hold reached its end): no power, only static, nothing left, or the
## next broadcast for every listener. Returns what it decided; NONE when `by` may not tune it now.
func tune(by: PlayerBody) -> Tune:
	if not is_host() or not usable_by(by):
		return Tune.NONE
	tunes += 1
	var tuner: int = _peer_of(by)
	if not powered():
		_tell_line(tuner, DEAD_LINE)
		return Tune.DEAD
	if hiss_left_s > 0.0:
		_tell_line(tuner, HISS_LINE)
		return Tune.HISS
	var entry: TextEntryData = next_broadcast(by)
	if entry == null:
		_tell_line(tuner, DONE_LINE)
		return Tune.DONE
	played.append(entry.id)
	hiss_left_s = maxf(data.between_s, 0.0)
	for peer: int in listeners():
		_give_first_hearing(peer)
		_tell_broadcast(peer, entry.id)
	return Tune.PLAYED


## Host: the peers whose players hear the radio now: on the island and within `hear_tiles` of it.
func listeners() -> Array[int]:
	var out: Array[int] = []
	if data == null or _session == null:
		return out
	var reach_px: float = data.hear_tiles * TILE
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if body != null and DroneKeeper.on_the_island(body) and body.global_position.distance_to(global_position) <= reach_px:
			out.append(peer)
	return out


## The words of broadcast `entry` as the note label shows them: its station, then its words, in Spanish
## and English, and the soft versions (empty where the words are already clean).
static func text_of(entry: TextEntryData) -> PackedStringArray:
	if entry == null:
		return PackedStringArray(["", "", "", ""])
	var es: String = "%s: %s" % [entry.heading_es, entry.body_es]
	var en: String = "%s: %s" % [entry.heading_en, entry.body_en]
	var es_soft: String = "%s: %s" % [entry.heading_es, entry.body_es_soft] if not entry.body_es_soft.is_empty() else ""
	var en_soft: String = "%s: %s" % [entry.heading_en, entry.body_en_soft] if not entry.body_en_soft.is_empty() else ""
	return PackedStringArray([es, en, es_soft, en_soft])


## This peer's player hears broadcast `id`: its words on the note label, the tuning sound and the waves.
func show_broadcast(id: StringName) -> void:
	var entry: TextEntryData = data.broadcast(id) if data != null else null
	if entry == null:
		return
	shown.append(id)
	wave_left_s = WAVE_S
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		var text: PackedStringArray = text_of(entry)
		NoteLabel.show_in(_session, text[0], text[1], text[2], text[3])
	var out: Node = audio if is_instance_valid(audio) else AudioManager
	if out != null and not data.sound_id.is_empty() and out.has_method(&"play_sfx"):
		out.call(&"play_sfx", data.sound_id)
	queue_redraw()
	broadcast_shown.emit(id)


## This peer's player reads the line `key` (a refusal, or El Loco's quip).
func show_line(key: StringName) -> void:
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))
	line_shown.emit(key)


## Clients: the host played broadcast `id`, and this peer's player hears it.
@rpc("authority", "call_remote", "reliable")
func receive_broadcast(id: StringName) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	show_broadcast(id)


## Clients: the host tells this peer's player the line `key`.
@rpc("authority", "call_remote", "reliable")
func receive_line(key: StringName) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not _is_line(key):
		return
	show_line(key)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or multiplayer.is_server()


func _draw() -> void:
	var look: int = look_state()
	if (look & DIAL_SHOWN) != 0:
		draw_rect(DIAL_AT, DIAL)
		draw_rect(DIAL_NEEDLE, NEEDLE)
	if (look & WAVES_SHOWN) == 0:
		return
	# Three short arcs rising from the radio and fading, each a little later than the last.
	for k: int in 3:
		var age: float = fposmod(_clock_s * 1.5 + float(k) / 3.0, 1.0)
		var color := WAVE
		color.a = (1.0 - age) * minf(wave_left_s, 1.0)
		var at: Vector2 = (AERIAL + Vector2(0.0, -10.0 * age)).floor()
		# lo-que-se-prende: an arc wider the higher it is.
		var half: float = 1.0 + floorf(age * 3.0)
		draw_rect(Rect2(at + Vector2(-half - 1.0, 0.0), Vector2(1.0, 1.0)), color)
		draw_rect(Rect2(at + Vector2(-half, -1.0), Vector2(half * 2.0 + 1.0, 1.0)), color)
		draw_rect(Rect2(at + Vector2(half + 1.0, 0.0), Vector2(1.0, 1.0)), color)


# Host: a player's hold reached its end.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player != null and is_host():
		tune(player)


# Host: `peer` gains the first hearing's Ánimo, once a stay.
func _give_first_hearing(peer: int) -> void:
	if heard_by.has(peer) or data == null or _session == null:
		return
	heard_by.append(peer)
	var body: PlayerBody = _session.body(peer)
	if body != null and body.meters != null and data.morale_first_hear != 0:
		body.meters.add(DataEnums.Meter.MORALE, float(data.morale_first_hear), MORALE_CAUSE)


# Host: `peer`'s player hears broadcast `id`: on this peer at once, on a client by message.
func _tell_broadcast(peer: int, id: StringName) -> void:
	if peer == _local_id():
		show_broadcast(id)
	elif is_inside_tree() and multiplayer.get_peers().has(peer):
		receive_broadcast.rpc_id(peer, id)
		sent_count += 1


# Host: `peer`'s player reads the line `key`.
func _tell_line(peer: int, key: StringName) -> void:
	if peer == _local_id():
		show_line(key)
	elif is_inside_tree() and multiplayer.get_peers().has(peer):
		receive_line.rpc_id(peer, key)
		sent_count += 1


func _heavy() -> HeavyLoads:
	if is_instance_valid(heavy):
		return heavy
	return HeavyLoads.of(_session) if _session != null else null


func _peer_of(body: PlayerBody) -> int:
	return _session.peer_of(body) if _session != null else HOST_ID


func _local_id() -> int:
	return multiplayer.get_unique_id() if is_inside_tree() and multiplayer.has_multiplayer_peer() else HOST_ID


static func _is_line(key: StringName) -> bool:
	return key == DEAD_LINE or key == HISS_LINE or key == DONE_LINE or key == ALIVE_LINE
