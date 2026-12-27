class_name Sabor
extends Node
## sabor: the Músico's Sabor meter and his songs. A child of every player's Oficio, made on every
## peer so the state has the same home everywhere; it does something only for a player whose
## background has the tuning's skill (the Músico).
## - Host: the meter fills while teammates within the tuning's radius work hard (the bench, a build
##   site, a mend, a paddle on a crossing) and, slower, while the Músico works himself: that slower
##   rate is all a lone Músico has, so with exactly one player offline the meter still fills. After
##   a while with nobody working it falls.
## - Playing: the Músico uses an instrument (the maracas; a NOISE effect whose source the tuning
##   lists, heard on the session's world event bus, which acts only on the host). The best song the
##   meter opens starts and its threshold is spent; while one plays, playing again starts nothing.
##   Below the first threshold the maracas are only maracas.
## - A song, while it lasts: every living player within its radius of the Músico (riders of his
##   crossing always) gains its Ánimo and energy each second and works its factor faster
##   (`work_boost`, read by `Oficio.work_factor`).
## - los-recuerdos-que-faltan: a tape (the casete, a noise in the tuning's `tape_songs`) plays its song
##   whoever holds it, spending no Sabor, once a day; the meter stays the Músico's alone.
## - Other peers hear the meter and the song from the host through the session
##   (`CoopSession.tell_sabor`); what they hold is for drawing only: the call over the Músico as a
##   song starts, on every peer, and the pips under his own feet, on his peer alone (SaborMark).
## Nothing is kept between runs.

## This peer's copy changed.
signal changed
## A song started (every peer).
signal song_started(song: SaborSong)

const NODE_NAME: StringName = &"Sabor"
const TILE_PX: float = 16.0
const MARK_NAME: StringName = &"SaborMark"
const BACKGROUNDS: StringName = &"backgrounds"
## How near a noise must be to the Músico to be his own instrument, in pixels.
const OWN_NOISE_PX: float = 2.0
## A song's state is sent again this many sync periods apart while anything is held (a late joiner).
const RESEND_PERIODS: float = 5.0
const BUS_PATH: NodePath = ^"WorldEvents"
const NOISE_SIGNAL: StringName = &"noise_made"
const PADDLERS: StringName = &"paddlers"

var body: PlayerBody
var tuning: SaborTuning = null
## Host state, mirrored to every peer: the meter, the song that plays (empty: none) and its seconds left.
var value: float = 0.0
var song_id: StringName = &""
var song_left_s: float = 0.0
## False in a test that steps it by hand.
var auto: bool = true

var _idle_s: float = 0.0
var _sent_value: float = 0.0
var _sent_song: StringName = &""
var _since_sent_s: float = 0.0
# The session's WorldEvents, held untyped: its script loads the creatures', which load the player's.
var _bus: Node = null


## The Sabor of `player`, or null (a body with no crafter).
static func of(player: PlayerBody) -> Sabor:
	var oficio := Oficio.of(player)
	return oficio.sabor if oficio != null else null


## How many times as fast `worker` works now: the best work factor of the songs they hear, 1 with none.
static func work_boost(worker: PlayerBody) -> float:
	if worker == null or not is_instance_valid(worker):
		return 1.0
	var best: float = 1.0
	for player: PlayerBody in _party_of(worker):
		var sabor := of(player)
		var song: SaborSong = sabor.song() if sabor != null else null
		if song != null and song.work_factor > best and sabor.hears(worker, song.radius_tiles):
			best = song.work_factor
	return best


## por-que-se-mueve: the song that lifts the Ánimo of `listener` the most of those they hear now, or null. Every
## peer: the song and who plays it are synced.
static func heard_by(listener: PlayerBody) -> SaborSong:
	if listener == null or not is_instance_valid(listener):
		return null
	var best: SaborSong = null
	for player: PlayerBody in _party_of(listener):
		var sabor := of(player)
		var song: SaborSong = sabor.song() if sabor != null else null
		if song != null and (best == null or song.morale_per_s > best.morale_per_s) and sabor.hears(listener, song.radius_tiles):
			best = song
	return best


## al-despertar: what the songs that `listener` hears now still give them, each for as long as it goes on. Every peer.
static func courses_on(listener: PlayerBody) -> Array[MeterOverTime]:
	var running: Array[MeterOverTime] = []
	if listener == null or not is_instance_valid(listener):
		return running
	for player: PlayerBody in _party_of(listener):
		var sabor := of(player)
		var song: SaborSong = sabor.song() if sabor != null else null
		if song == null or sabor.song_left_s <= 0.0 or not sabor.hears(listener, song.radius_tiles):
			continue
		for gives: Array in [[DataEnums.Meter.MORALE, song.morale_per_s], [DataEnums.Meter.ENERGY, song.energy_per_s]]:
			if float(gives[1]) != 0.0:
				running.append(MeterOverTime.new(gives[0], float(gives[1]) * sabor.song_left_s, sabor.song_left_s))
	return running


func _ready() -> void:
	if tuning == null:
		tuning = SaborTuning.standard()


func _physics_process(delta: float) -> void:
	if auto:
		step(delta)


## Whether this player carries the meter: their background has the tuning's skill.
func is_musician() -> bool:
	if body == null or tuning == null or body.background_id.is_empty() or GameState.content == null:
		return false
	var data := GameState.content.get_entry(BACKGROUNDS, body.background_id) as BackgroundData
	return data != null and data.skills.has(tuning.skill)


## The song that plays now, or null.
func song() -> SaborSong:
	return tuning.song(song_id) if tuning != null and not song_id.is_empty() else null


## How many songs the meter opens now.
func tier() -> int:
	return tuning.tier(value) if tuning != null else 0


## One host step of `delta` seconds: the meter, the song, and the word to the other peers.
func step(delta: float) -> void:
	_show_mark()
	if delta <= 0.0 or body == null or tuning == null or not _is_host():
		return
	_listen()
	if body.meters.dead:
		return
	if not is_musician():
		if not song_id.is_empty():
			_play_on(delta)
			_share(delta)
		return
	var rate: float = work_rate()
	if rate > 0.0:
		_idle_s = 0.0
		_set_value(value + rate * delta)
	else:
		_idle_s += delta
		if _idle_s > tuning.idle_grace_s and value > 0.0:
			_set_value(value - tuning.decay_per_s * delta)
	_play_on(delta)
	_share(delta)


## Sabor a second the work in reach gives now: each working teammate's share plus the Músico's own.
func work_rate() -> float:
	if body.downed or body.captive or body.taken:
		return 0.0
	var rate: float = 0.0
	for player: PlayerBody in _party_of(body):
		if not hears(player, tuning.work_radius_tiles) or not is_working(player):
			continue
		rate += tuning.own_fill_per_s if player == body else tuning.fill_per_s
	return rate


## Whether `player` works hard now: a bench craft, a build site or a mend under way, or a paddle held.
static func is_working(player: PlayerBody) -> bool:
	if player == null or not is_instance_valid(player) or player.downed or player.captive or player.meters.dead:
		return false
	if player.crafter != null and player.crafter.is_crafting():
		return true
	var crossing: Node = _crossing_of(player)
	if crossing == null or not player.intent.interact_held:
		return false
	var steer: Variant = crossing.get(&"steer")
	var session := CoopSession.of(player)
	if not steer is Object or session == null:
		return false
	var paddlers: Variant = (steer as Object).get(PADDLERS)
	return paddlers is Dictionary and (paddlers as Dictionary).has(session.peer_of(player))


## Whether `player` is alive and within `radius_tiles` of the Músico, or rides his crossing.
func hears(player: PlayerBody, radius_tiles: float) -> bool:
	if player == null or not is_instance_valid(player) or body == null or player.meters.dead or body.meters.dead:
		return false
	if player == body:
		return true
	var mine: Node = _crossing_of(body)
	if mine != null or _crossing_of(player) != null:
		return mine != null and mine == _crossing_of(player)
	if player.left_island or body.left_island:
		return false
	return player.global_position.distance_to(body.global_position) <= radius_tiles * TILE_PX


## la-orilla-del-cangrejo: whether a song played ashore is heard at `at` (global pixels), as a crab hears it.
func reaches(at: Vector2, radius_tiles: float) -> bool:
	return body != null and not body.meters.dead and not body.left_island and _crossing_of(body) == null \
			and body.global_position.distance_to(at) <= radius_tiles * TILE_PX


## Host: the Músico plays. The best song the meter opens starts and its threshold is spent. False,
## changing nothing, while a song plays, below the first threshold or for anyone but a Músico.
func play() -> bool:
	if not _is_host() or not is_musician() or body.meters.dead or not song_id.is_empty():
		return false
	var picked: SaborSong = tuning.song_for(value)
	if picked == null:
		return false
	value = maxf(value - picked.threshold, 0.0)
	_start(picked)
	return true


## los-recuerdos-que-faltan, host: a tape of `source` starts in this player's hands and plays its
## song, whoever they are and for no Sabor. Its batteries hold one song a day. False, changing
## nothing, while they have a song playing, when they are dead or when today's was played.
func play_tape(source: StringName) -> bool:
	if not _is_host() or body == null or tuning == null or body.meters.dead or not song_id.is_empty():
		return false
	var picked: SaborSong = tuning.song(tuning.tape_songs.get(source, &""))
	if picked == null:
		return false
	var session := CoopSession.of(body)
	if session != null and not session.run_record.claim("tape_%s@%d" % [source, body.get_instance_id()], EffectData.Limit.ONCE_PER_DAY, WeatherManager.sky.clock.day):
		return false
	_start(picked)
	return true


func _start(picked: SaborSong) -> void:
	song_id = picked.id
	song_left_s = picked.duration_s
	changed.emit()
	_announce(picked)
	_share(0.0, true)


## A peer that is not the host, from the host (the session checked the sender): the meter and the
## song. Anything malformed is dropped.
func take_state(new_value: float, new_song: String, left_s: float) -> void:
	if tuning == null or not is_finite(new_value) or not is_finite(left_s) or new_song.length() > 32:
		return
	var named := StringName(new_song)
	if not named.is_empty() and tuning.song(named) == null:
		return
	var started: bool = not named.is_empty() and named != song_id
	value = clampf(new_value, 0.0, tuning.max_value)
	song_id = named
	song_left_s = maxf(left_s, 0.0)
	changed.emit()
	if started:
		_announce(tuning.song(named))


func _set_value(to: float) -> void:
	var clamped: float = clampf(to, 0.0, tuning.max_value)
	if clamped != value:
		value = clamped
		changed.emit()


# Host: the song that plays gives its listeners what it gives, and ends.
func _play_on(delta: float) -> void:
	var playing: SaborSong = song()
	if playing == null:
		return
	for player: PlayerBody in _party_of(body):
		if not hears(player, playing.radius_tiles):
			continue
		if playing.morale_per_s != 0.0:
			player.meters.add(DataEnums.Meter.MORALE, playing.morale_per_s * delta)
		if playing.energy_per_s != 0.0:
			player.meters.add(DataEnums.Meter.ENERGY, playing.energy_per_s * delta)
	song_left_s -= delta
	if song_left_s <= 0.0:
		song_id = &""
		song_left_s = 0.0
		changed.emit()


# Every peer: the Músico calls the song out.
func _announce(started: SaborSong) -> void:
	song_started.emit(started)
	var session := CoopSession.of(body) if body != null and body.is_inside_tree() else null
	if session == null or started == null or not body.is_visible_in_tree():
		return
	var bubble := session.show_bubble(body, started.call_for(CoopSession.locale_of(session), body.is_woman()), null, tuning.call_show_s)
	if bubble != null and bubble.label != null and tuning.call_wrap_px > 0.0:
		bubble.fit(tuning.call_wrap_px)


# Host: the other peers hear the meter when it moved enough, when the song changed, and now and
# then while anything is held (a peer that joined late).
func _share(delta: float, now: bool = false) -> void:
	_since_sent_s += delta
	var moved: bool = absf(value - _sent_value) >= tuning.sync_step or (value != _sent_value and (value <= 0.0 or value >= tuning.max_value))
	var due: bool = now or song_id != _sent_song or (moved and _since_sent_s >= tuning.sync_s) \
		or ((value > 0.0 or not song_id.is_empty()) and _since_sent_s >= tuning.sync_s * RESEND_PERIODS)
	if not due:
		return
	_sent_value = value
	_sent_song = song_id
	_since_sent_s = 0.0
	var session := CoopSession.of(body)
	if session != null:
		session.tell_sabor(session.peer_of(body), value, String(song_id), song_left_s)


# Host: the Músico's instrument is heard on the session's world event bus.
func _listen() -> void:
	if _bus != null and is_instance_valid(_bus):
		return
	var session := CoopSession.of(body)
	_bus = session.get_node_or_null(BUS_PATH) if session != null else null
	if _bus != null and _bus.has_signal(NOISE_SIGNAL) and not _bus.is_connected(NOISE_SIGNAL, _on_noise):
		_bus.connect(NOISE_SIGNAL, _on_noise)


func _on_noise(at: Vector2, _radius_tiles: float, source: StringName) -> void:
	if body == null or tuning == null or at.distance_to(body.global_position) > OWN_NOISE_PX:
		return
	if tuning.tape_songs.has(source):
		if body.inventory != null and body.inventory.count_id(source) > 0:
			play_tape(source)
	elif tuning.instrument_sources.has(source):
		play()


# The Músico's own peer: the pips under his feet, made once he is known to be one.
func _show_mark() -> void:
	if body == null or not body.local_player or body.has_node(NodePath(MARK_NAME)) or not is_inside_tree():
		return
	if not body.is_multiplayer_authority() or not is_musician():
		return
	var mark := SaborMark.new()
	mark.name = MARK_NAME
	mark.sabor = self
	body.add_child(mark)


func _is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


# The players of `player`'s session, or `player` alone outside one.
static func _party_of(player: PlayerBody) -> Array[PlayerBody]:
	var party: Array[PlayerBody] = []
	var session := CoopSession.of(player) if player.is_inside_tree() else null
	if session == null:
		party.append(player)
		return party
	for peer_id: int in session.peer_ids():
		var other := session.body(peer_id)
		if other != null and is_instance_valid(other):
			party.append(other)
	return party


# The crossing under way that `player` rides (its sea is the terrain they stand on), or null. Found
# by what it holds, not by its class: the crossing's script loads the player's.
static func _crossing_of(player: PlayerBody) -> Node:
	var session := CoopSession.of(player) if player.is_inside_tree() else null
	if session == null:
		return null
	for child: Node in session.get_children():
		if child.has_method(&"rider_state") and child.get(&"sea") == player.terrain and not child.get(&"finished"):
			return child
	return null
