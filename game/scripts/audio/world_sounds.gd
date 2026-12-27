class_name WorldSounds
extends Node
## el-griterio: one per peer, under the run's HUD beside CreatureSounds. Each frame it reads state
## this peer already holds and plays what was silent, placed as CreatureSounds places (louder near
## the local player, from the side they are on, nothing beyond CreatureSoundTuning.hear_tiles):
## - A swell on the crossing this peer's player rides: its call as CrossingSwell.coming turns to a
##   beat, its crash as the beat lands (CrossingSwell.landed gains it), both from the side it comes
##   from, and a splash when it sweeps this peer's own player off: cuando-toca-el-agua: as they are seen to reach the
##   water (PlungeWatch).
## - el-palo-arde: on that crossing too, its sail set, furled or torn off its yard (CrossingSail.state) and
##   crackling while it burns (SeaLightning.mast_burns), and a bolt falling in the sea.
## - la-habladera: whoever calls out over their head (CoopSession.call_shown: a person, a companion, a soldier,
##   the patrol boat) or in a bubble (CoopSession.bubble_shown: a player's own line, a quick call) is heard saying
##   the start of it and how it ends, on their own instrument (HablaVoice), from where they stand by then.
##   con-el-oido-puesto: a call said while the shell's fade is over this peer's picture waits for it, as its window
##   does (CallWindows).
## - A boatman's motor catching as it is fixed (BoatmanKeeper.fixed_of turning true); lo-callado: and his going
##   (BoatmanKeeper.left), on that motor or at the oars, from where he was last seen.
## - A rite held at a rite point (its flowers or its planted cross growing).
## - The midday smouldering scrub as it starts and as it flares (LightKeeper.smoke).
## - This peer's own trade: coins for a deal or a gift taken, the refusal for anything else
##   (TradeKeeper.answered, which only the asking peer hears). Its panel, so not placed.
## - el-repunte: the island's tide (TideKeeper.of the session, which every peer runs from the same
##   clock): coming in or going out as it turns, from the tidal ground nearest this peer's player,
##   and a splash if this peer's player stands in the cave's chamber as it floods; the king tide
##   coming in (a surge from its nearest flooded cell) and going out; each step of the last tide on
##   the final bar (the last louder); each rise of the hurricane's surge and its ebb once it is gone.
##   cuando-toca-el-agua: what comes in is heard as its edge is seen to start over the ground
##   (TideKeeper.coming_flood, TideCreep), once, the great tide in place of the day's; the turn itself
##   then says nothing, and speaks only when nobody could foresee it.
## - el-generador-suena: a generator whose data names sounds (the resort's): its hum while it runs,
##   louder the nearer this peer's player stands and from its side (the loudest running one when two
##   share a hum), and its cough each time it starts running or stops (by hand, dry or cut), from
##   the state every peer hears from the host.
## - lo-que-no-suena: the smugglers' go-fast boat coming ashore by night and putting out again
##   (SmugglersKeeper.is_ashore, as the host told every peer), from where their crew stands; and the
##   stern line of the crossing this peer's player rides (Crossing.troll, in the play state every
##   peer holds): a fish taking it, and the line parting or the fish landed as the fight ends.
## - el-casco-por-dentro: the wreck's rotten plates (DeckKeeper): a plate taking somebody's weight, and
##   one giving, each from its own cell; the plate that drops this peer's own player splashes too.
## - el-animo-se-oye: ambient animals bolting before a threat (WildlifeView.scattered); a-su-tiempo: and landing
##   again, or digging themselves in (WildlifeView.settled).
## - cada-cayo-suena: the places with a voice of their own (PlaceSpeaker): a set piece while it is open,
##   a standing POI, and the dominoes table while a game is on. A loop is heard as a generator's hum is;
##   a one-shot comes back after a gap drawn by this peer's own dice, which nothing else reads.
##   cuando-toca-el-agua: a game that is drawn is heard tile by tile, as each is slapped down (DominoTable.slapped).
## The first sight of anything only seeds, so a joiner hears nothing old. It writes nothing to the
## session, adds no synced property or RPC and never draws from the simulation's dice, so it never
## changes the simulation, and it works the same solo and offline.

var session: CoopSession = null
## la-habladera: somebody talking over their head: who (held weakly), on what, the tune, and how far they are in it.
class Talk extends RefCounted:
	var speaker: WeakRef = null
	var voice: HablaVoice = null
	var line: Habladera = null
	var db_offset: float = 0.0
	var chars: float = 0.0
	## con-el-oido-puesto: the longest it may still wait for the picture.
	var wait_s: float = 0.0


## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: CreatureSoundTuning = null
## Where the cues go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## Cues played, in order (tests read it): each the id.
var played: Array[StringName] = []

var _bound: bool = false
# The crossing last read (its instance id, 0 for none), the swell beat it was calling (its index,
# -1 for none) and the swell beats that had landed.
var _crossing_key: int = 0
var _calling: int = -1
var _landed: Dictionary[int, bool] = {}
# cuando-toca-el-agua: this peer's own player, on the way into the water off a swell.
var _swept := PlungeWatch.new()
# el-palo-arde: the sail last read (its crossing's instance id, 0 for none, and its state), the seconds until
# the fire on the yard is heard again, and the lightning whose bolts are heard (held weakly).
var _sail_key: int = 0
var _sail_state: int = 0
var _crackle_s: float = 0.0
var _bolts: WeakRef = null
# la-habladera: who is talking now, the longest talking first.
var _talks: Array[Talk] = []
# Each known boatman body (instance id -> his motor runs).
var _motors: Dictionary[int, bool] = {}
# lo-callado: the keeper whose boatmen are followed (held weakly), where each was last seen, by NPC id (his body is
# gone before anybody hears that he is), and whoever is going: from where, on his motor or not, the pulls he has made
# at the oars and the seconds to the next sound of him (below 0: nobody).
var _boatmen: WeakRef = null
var _moored: Dictionary[StringName, Vector2] = {}
var _going_from: Vector2 = Vector2.ZERO
var _on_motor: bool = false
var _pulls: int = 0
var _pull_s: float = -1.0
# Each known rite point (instance id -> [flowers, cross planted]).
var _rites: Dictionary[int, Array] = {}
# The smouldering patch last read (its instance id, 0 for none) and whether it had flared.
var _smoke_key: int = 0
var _smoke_flared: bool = false
var _smoke_seeded: bool = false
# The trade keeper whose answers are heard (held weakly: the run frees it).
var _trade: WeakRef = null
# The island's tide last read (its instance id, 0 for none) and what it showed: low, the king tide
# in, the last tide's step and the hurricane's surge level.
var _tide_key: int = 0
var _tide_low: bool = false
var _tide_king: bool = false
var _tide_bar: int = 0
var _tide_surge: int = 0
# cuando-toca-el-agua: whether water was on its way over dry ground at the last look, and the seconds for which what was
# told of it still answers for the turn (0: nothing was told).
var _tide_comes: bool = false
var _tide_asked_s: float = 0.0
var _tide_told_s: float = 0.0
# Whether the ears are off the tide's island now, and whether they already were in the frame before.
var _tide_away: bool = false
var _tide_left: bool = false
# Each known generator (instance id -> it ran when last read).
var _generators: Dictionary[int, bool] = {}
## The level each generator hum was last asked for (tests read it; 0 once silenced).
var hum_levels: Dictionary[StringName, float] = {}
# lo-que-no-suena: each known smugglers' figure (instance id -> [ashore, where it stands]), and the stern line last
# read on the crossing ridden (its crossing's instance id, its state and when its last fight ended).
var _gofast: Dictionary[int, Array] = {}
var _line_key: int = 0
var _line_state: int = 0
var _line_end_s: float = -1.0
# The deck keeper whose plates are heard (held weakly: the island takes it along).
var _deck: WeakRef = null
var _dive: WeakRef = null
## cada-cayo-suena: this peer's phase of the day; tests replace it.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
var weather_source: Callable = func() -> StringName: return WeatherManager.weather_id()
## con-el-oido-puesto: whether the shell's fade is over this peer's picture, as CallWindows asks; tests replace it.
var covered: Callable = _covered
var norte_source: Callable = func() -> int: return WeatherManager.sky.norte
# Seconds until each speaking place is heard again (instance id of its PlaceVoice's owner -> seconds).
var _gaps: Dictionary[int, float] = {}
var _dice := RandomNumberGenerator.new()
var _bank: SoundBank = null
var _fade: ScreenFade = null


func _init() -> void:
	name = "WorldSounds"


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	for hum: StringName in hum_levels.keys():
		_ask_hum(hum, 0.0, 0.0)
	if is_instance_valid(session) and session.call_shown.is_connected(_on_call_shown):
		session.call_shown.disconnect(_on_call_shown)
		session.bubble_shown.disconnect(_on_bubble_shown)
		session.island_travel_requested.disconnect(_on_travel)
	var trade := _trade.get_ref() as TradeKeeper if _trade != null else null
	if trade != null and trade.answered.is_connected(_on_answered):
		trade.answered.disconnect(_on_answered)
	_hear_deck(null)
	_hear_dive(null)
	_hear_boatmen(null)
	_hear_bolts(null)


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = CreatureSoundTuning.standard()
	if not session.call_shown.is_connected(_on_call_shown):
		session.call_shown.connect(_on_call_shown)
		session.bubble_shown.connect(_on_bubble_shown)
		session.island_travel_requested.connect(_on_travel)
	_dice.randomize()
	_bound = true
	step()


## One frame of reading, `delta` seconds after the last.
func step(delta: float = 0.0) -> void:
	if not _bound or not is_instance_valid(session) or tuning == null:
		return
	_step_swell(EarClock.s(delta))
	_step_sail(delta)
	_step_talks(delta)
	_step_motors()
	_step_going(EarClock.s(delta))
	_step_rites()
	_step_smoke()
	_step_tide(EarClock.s(delta))
	_step_hums(EarClock.s(delta))
	_step_gofast()
	_step_line()
	_watch_trade()
	_hear_deck(DeckKeeper.of(session))
	_hear_dive(HoleDive.of(session))
	_watch_wildlife()


# --- the swell ------------------------------------------------------------------------------------

func _step_swell(delta: float) -> void:
	var crossing := riding()
	var key: int = crossing.get_instance_id() if crossing != null else 0
	if key != _crossing_key:
		_crossing_key = key
		_calling = _coming_index(crossing) if crossing != null else -1
		_landed.clear()
		_swept.clear()
		if crossing != null and crossing.swell != null:
			for index: int in crossing.swell.landed.keys():
				_landed[index] = true
		return
	if crossing == null or crossing.swell == null or crossing.plan == null:
		return
	var ear_peer: int = EarSpot.peer(session, local_peer)
	var body: PlayerBody = session.body(ear_peer)
	_swept.follow(body)
	var calling: int = _coming_index(crossing)
	if calling >= 0 and calling != _calling:
		_play_side(tuning.swell_call_id, _beat(crossing, calling))
	_calling = calling
	for index: int in crossing.swell.landed.keys():
		if _landed.has(index):
			continue
		_landed[index] = true
		_play_side(tuning.swell_crash_id, _beat(crossing, index))
		var swept: Array = crossing.swell.landed[index]
		if swept.has(ear_peer):
			_swept.expect(body)
	# A vessel that comes apart is everybody's splash (SeaSounds), by the very swell that sweeps them as well.
	if crossing.rider_state(ear_peer) != Crossing.Rider.IN_WATER or crossing.vessel_of(ear_peer).broken:
		_swept.forget(body)
	for _reached: PlayerBody in _swept.landed(delta, tuning.splash_late_s):
		_play(tuning.swell_swept_id)


## The live crossing this peer's player rides, or null (on an island).
func riding() -> Crossing:
	var ear_peer: int = EarSpot.peer(session, local_peer)
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() \
				and crossing.peers().has(ear_peer) and crossing.rider_state(ear_peer) != Crossing.Rider.DEAD:
			return crossing
	return null


func _coming_index(crossing: Crossing) -> int:
	if crossing.swell == null or crossing.plan == null:
		return -1
	var beat: CrossingBeat = crossing.swell.coming(crossing)
	return crossing.plan.index_of(beat) if beat != null else -1


func _beat(crossing: Crossing, index: int) -> CrossingBeat:
	if index < 0 or index >= crossing.plan.events.size():
		return null
	return crossing.plan.events[index] as CrossingBeat


func _play_side(id: StringName, beat: CrossingBeat) -> void:
	var pan: float = 0.0
	if beat != null:
		pan = tuning.swell_pan * (1.0 if beat.side() == CrossingBeat.Side.EAST else -1.0)
	if id.is_empty():
		return
	played.append(id)
	_out().play_sfx_at(id, 0.0, pan)


# --- the sail and the bolts ----------------------------------------------------------------------

func _step_sail(delta: float) -> void:
	var crossing := riding()
	_hear_bolts(crossing.lightning if crossing != null else null)
	var key: int = crossing.get_instance_id() if crossing != null else 0
	var state: int = crossing.sail.code() if crossing != null else 0
	if key != _sail_key or _sail_state == CrossingSail.State.NONE:
		_sail_key = key
		_sail_state = state
		_crackle_s = 0.0
		return
	if crossing == null or not is_instance_valid(crossing.sail.mast):
		return
	if state != _sail_state:
		_sail_state = state
		_place(tuning.sail_rip_id if state == CrossingSail.State.RIPPED else tuning.sail_cloth_id, crossing.sail.mast.global_position)
	if crossing.lightning == null or not crossing.lightning.mast_burns() or not crossing.integrity.intact():
		return
	_crackle_s -= delta
	if _crackle_s <= 0.0:
		_crackle_s = tuning.mast_crackle_s
		_place(tuning.mast_fire_id, crossing.sail.mast.global_position)


func _hear_bolts(lightning: SeaLightning) -> void:
	var held := _bolts.get_ref() as SeaLightning if _bolts != null else null
	if lightning == held:
		return
	if held != null and held.fell.is_connected(_on_bolt):
		held.fell.disconnect(_on_bolt)
	_bolts = weakref(lightning) if lightning != null else null
	if lightning != null:
		lightning.fell.connect(_on_bolt)


func _on_bolt(point: Vector2, _strike: int) -> void:
	var lightning := _bolts.get_ref() as SeaLightning if _bolts != null else null
	if lightning != null and not lightning.is_mast(point):
		_place(tuning.bolt_splash_id, session.to_global(point), tuning.bolt_splash_db)
		_place(tuning.bolt_hiss_id, session.to_global(point))


# --- people ---------------------------------------------------------------------------------------

# con-el-oido-puesto: the window waits for the picture and so does the voice. A bubble does not: it is there as the
# picture comes, and whoever fills it waited already (AlbumKeeper).
func _on_call_shown(speaker: Node2D, text: String) -> void:
	_talk(speaker, text, 0.0, tuning.call_cover_wait_s if covered.call() else 0.0)


func _covered() -> bool:
	if not is_instance_valid(_fade):
		_fade = ScreenFade.over(self)
	return _fade != null and _fade.is_busy()


func _on_bubble_shown(speaker: Node2D, text: String) -> void:
	_talk(speaker, text, HabladeraTuning.standard().bubble_db)


# la-habladera: `speaker` says `text`; what they were saying before is dropped, and so is the oldest talk when too
# many talk at once. `wait_s`: how long it may wait for the picture.
func _talk(speaker: Node2D, text: String, db_offset: float = 0.0, wait_s: float = 0.0) -> void:
	if speaker == null or not session.is_ancestor_of(speaker):
		return
	var voice: HablaVoice = HablaVoice.of(speaker)
	var line: Habladera = Habladera.of(text, DataEnums.Emotion.NEUTRAL, HabladeraTuning.standard().call_notes)
	if not voice.talks() or line.syllables.is_empty():
		return
	for i: int in range(_talks.size() - 1, -1, -1):
		if _talks[i].speaker.get_ref() == speaker:
			_talks.remove_at(i)
	while _talks.size() >= HabladeraTuning.standard().most_at_once:
		_talks.pop_front()
	var talk := Talk.new()
	talk.speaker = weakref(speaker)
	talk.voice = voice
	talk.line = line
	talk.db_offset = db_offset
	talk.wait_s = wait_s
	# It starts at once, whatever letters the line opens with.
	talk.chars = line.syllables[0].at
	_talks.append(talk)


func _step_talks(delta: float) -> void:
	var under_fade: bool = not _talks.is_empty() and covered.call()
	for i: int in range(_talks.size() - 1, -1, -1):
		var talk: Talk = _talks[i]
		var speaker := talk.speaker.get_ref() as Node2D
		if speaker == null or speaker.is_queued_for_deletion() or not speaker.is_inside_tree():
			_talks.remove_at(i)
			continue
		if under_fade and talk.wait_s > 0.0:
			talk.wait_s -= delta
			continue
		# The picture was there: what covers it later does not stop them.
		talk.wait_s = 0.0
		var note: Habladera.Syllable = talk.line.due(talk.chars)
		talk.chars += delta * CaptureScene.REVEAL_CHARS_PER_S
		if note != null:
			_place(talk.voice.id, speaker.global_position, talk.db_offset + note.volume_db, talk.voice.pitch * note.pitch, note.vowel)
		if talk.line.is_over():
			_talks.remove_at(i)


func _step_motors() -> void:
	var keeper := NpcKeeper.of(session)
	var boatmen: BoatmanKeeper = keeper.boatmen if keeper != null else null
	_hear_boatmen(boatmen)
	var seen: Dictionary[int, bool] = {}
	if boatmen != null:
		for node: Node in session.get_children():
			var npc := node as NpcBody
			if npc == null or npc.data == null or npc.is_queued_for_deletion() or boatmen.boatman_of(npc.data.id) == null:
				continue
			var key: int = npc.get_instance_id()
			seen[key] = true
			_moored[npc.data.id] = npc.global_position
			var fixed: bool = boatmen.fixed_of(npc.data.id)
			var was: Variant = _motors.get(key)
			_motors[key] = fixed
			if was != null and fixed and not bool(was):
				_place(tuning.motor_catch_id, npc.global_position)
	for key: int in _motors.keys():
		if not seen.has(key):
			_motors.erase(key)


func _hear_boatmen(keeper: BoatmanKeeper) -> void:
	var held := _boatmen.get_ref() as BoatmanKeeper if _boatmen != null else null
	if keeper == held:
		return
	if held != null and held.left.is_connected(_on_boatman_left):
		held.left.disconnect(_on_boatman_left)
	_moored.clear()
	_boatmen = weakref(keeper) if keeper != null else null
	if keeper != null:
		keeper.left.connect(_on_boatman_left)


func _on_boatman_left(npc_id: StringName, fixed: bool) -> void:
	if not _moored.has(npc_id):
		return
	_going_from = _moored[npc_id]
	_moored.erase(npc_id)
	_on_motor = fixed
	_pulls = 0
	_pull_s = tuning.away_after_s


# On the next island nobody hears who was leaving the last.
func _on_travel(_island_id: StringName, _arrivals: Dictionary, _raft_integrity: float, _index: int, _island_hash: String) -> void:
	_pull_s = -1.0


func _step_going(delta: float) -> void:
	if _pull_s < 0.0:
		return
	_pull_s -= delta
	if _pull_s > 0.0:
		return
	if _on_motor:
		_pull_s = -1.0
		_place(tuning.motor_away_id, _going_from)
		return
	_place(tuning.row_away_id, _going_from, tuning.row_away_step_db * _pulls)
	_pulls += 1
	_pull_s = tuning.row_away_every_s if _pulls < tuning.row_away_pulls else -1.0


func _step_rites() -> void:
	var places := AnimoPlaces.of(session)
	var seen: Dictionary[int, bool] = {}
	if places != null:
		for point: RitePoint in places.points:
			if point == null or not is_instance_valid(point):
				continue
			var key: int = point.get_instance_id()
			seen[key] = true
			var now: Array = [point.flowers, point.cross_planted]
			var was: Array = _rites.get(key, [])
			_rites[key] = now
			if not was.is_empty() and (int(now[0]) > int(was[0]) or (bool(now[1]) and not bool(was[1]))):
				_place(tuning.rite_id, point.global_position)
	for key: int in _rites.keys():
		if not seen.has(key):
			_rites.erase(key)


func _step_smoke() -> void:
	var lights := LightKeeper.of(session)
	var smoke: SmoulderPatch = lights.smoke if lights != null else null
	if smoke != null and (not is_instance_valid(smoke) or smoke.is_queued_for_deletion() or not smoke.is_inside_tree()):
		smoke = null
	var key: int = smoke.get_instance_id() if smoke != null else 0
	var flared: bool = smoke != null and smoke.flared
	if not _smoke_seeded:
		_smoke_seeded = true
	elif smoke != null and key != _smoke_key:
		_place(tuning.smoke_id, smoke.global_position, tuning.smoke_flare_db if flared else 0.0)
	elif smoke != null and flared and not _smoke_flared:
		_place(tuning.smoke_id, smoke.global_position, tuning.smoke_flare_db)
	_smoke_key = key
	_smoke_flared = flared


func _watch_trade() -> void:
	var keeper := NpcKeeper.of(session)
	var trade: TradeKeeper = keeper.trade if keeper != null else null
	var held := _trade.get_ref() as TradeKeeper if _trade != null else null
	if trade == held:
		return
	if held != null and held.answered.is_connected(_on_answered):
		held.answered.disconnect(_on_answered)
	_trade = weakref(trade) if trade != null else null
	if trade != null and not trade.answered.is_connected(_on_answered):
		trade.answered.connect(_on_answered)


func _on_answered(_npc_id: StringName, answer: int) -> void:
	var taken: bool = answer == TradeRules.Answer.OK or answer == TradeRules.Answer.GIFT
	_play(tuning.trade_done_id if taken else tuning.trade_refused_id)


# --- wildlife -------------------------------------------------------------------------------------

# el-animo-se-oye: the flock and the sand crabs of every island and crossing drawn, heard as they bolt.
func _watch_wildlife() -> void:
	for node: Node in get_tree().get_nodes_in_group(WildlifeView.GROUP):
		if node.has_signal(&"scattered") and not node.is_connected(&"scattered", _on_scattered):
			node.connect(&"scattered", _on_scattered)
			node.connect(&"settled", _on_scattered)


func _on_scattered(at: Vector2, sound_id: StringName) -> void:
	if is_instance_valid(session) and tuning != null:
		_place(sound_id, at)


# --- boats and lines ------------------------------------------------------------------------------

func _step_gofast() -> void:
	var keeper := NpcKeeper.of(session)
	var crews: SmugglersKeeper = keeper.smugglers if keeper != null else null
	var seen: Dictionary[int, bool] = {}
	if crews != null:
		for node: Node in session.get_children():
			var npc := node as NpcBody
			if npc == null or npc.data == null or npc.is_queued_for_deletion() or crews.smugglers_of(npc.data.id) == null:
				continue
			var key: int = npc.get_instance_id()
			seen[key] = true
			var ashore: bool = crews.is_ashore(npc.data.id)
			var was: Array = _gofast.get(key, [])
			_gofast[key] = [ashore, npc.global_position]
			if not was.is_empty() and ashore != bool(was[0]):
				_place(tuning.gofast_id, npc.global_position)
	for key: int in _gofast.keys():
		if not seen.has(key):
			# A crew that goes for good while ashore (paid, or done robbing) shoves off in its boat.
			var last: Array = _gofast[key]
			_gofast.erase(key)
			if bool(last[0]):
				_place(tuning.gofast_id, last[1])


func _step_line() -> void:
	var crossing := riding()
	var troll: CrossingTroll = crossing.troll if crossing != null else null
	var key: int = crossing.get_instance_id() if troll != null else 0
	if key != _line_key:
		_line_key = key
		if troll != null:
			_line_state = int(troll.state)
			_line_end_s = troll.outcome_at_s
		return
	if troll == null:
		return
	var state: int = int(troll.state)
	if state != _line_state:
		if state == CrossingTroll.State.BITE:
			_play(tuning.line_bite_id)
		_line_state = state
	if not is_equal_approx(troll.outcome_at_s, _line_end_s):
		_line_end_s = troll.outcome_at_s
		match troll.outcome:
			CrossingTroll.Outcome.SNAPPED:
				_play(tuning.line_snap_id)
			CrossingTroll.Outcome.LANDED:
				_play(tuning.line_landed_id)


# --- the wreck's plates ---------------------------------------------------------------------------

func _hear_deck(keeper: DeckKeeper) -> void:
	var held := _deck.get_ref() as DeckKeeper if _deck != null else null
	if keeper == held:
		return
	if held != null and held.creaked.is_connected(_on_plate_creaked):
		held.creaked.disconnect(_on_plate_creaked)
		held.gave.disconnect(_on_plate_gave)
	_deck = weakref(keeper) if keeper != null else null
	if keeper != null:
		keeper.creaked.connect(_on_plate_creaked)
		keeper.gave.connect(_on_plate_gave)


func _on_plate_creaked(cell: Vector2i) -> void:
	_place(_deck.get_ref().tuning.creak_sound, IslandLayout.cell_center(cell))


# A hole a joiner is told of (nobody's fall) is an old one, and silent.
func _on_plate_gave(cell: Vector2i, peer: int) -> void:
	if peer == 0:
		return
	_place(_deck.get_ref().tuning.break_sound, IslandLayout.cell_center(cell))
	if peer == EarSpot.peer(session, local_peer):
		_play(tuning.swell_swept_id)


# la-sala-de-maquinas: the pulls at the drowned engine, where its POI has a sound for them.
func _hear_dive(keeper: HoleDive) -> void:
	var held := _dive.get_ref() as HoleDive if _dive != null else null
	if keeper == held:
		return
	if held != null and held.dive_counted.is_connected(_on_dive_counted):
		held.dive_counted.disconnect(_on_dive_counted)
	_dive = weakref(keeper) if keeper != null else null
	if keeper != null:
		keeper.dive_counted.connect(_on_dive_counted)


func _on_dive_counted(_count: int, _needed: int) -> void:
	var keeper := _dive.get_ref() as HoleDive
	if keeper != null and not keeper.poi.dive_sound.is_empty():
		_place(keeper.poi.dive_sound, IslandLayout.cell_center(keeper.middle_cell))


# --- the tide -------------------------------------------------------------------------------------

func _step_tide(delta: float) -> void:
	var keeper: TideKeeper = TideKeeper.of(session)
	if keeper != null and (keeper.is_queued_for_deletion() or keeper.tuning == null or keeper.live == null):
		keeper = null
	var key: int = keeper.get_instance_id() if keeper != null else 0
	if key != _tide_key:
		_tide_key = key
		if keeper != null:
			_tide_low = keeper.low
			_tide_king = keeper.king
			_tide_bar = keeper.bar_step
			_tide_surge = keeper.surge_level
			# Whoever comes in the middle of it hears the turn.
			_tide_comes = not keeper.coming_flood(TideCreep.TURN_S).is_empty()
		_tide_told_s = 0.0
		return
	if keeper == null:
		return
	# The bar left behind goes on flooding while its raft is at sea. As FloodWatch has it, the answer is the one of the
	# frame before: the last step takes a loose raft out, and whoever goes with it hears it come.
	_tide_left = _tide_away
	_tide_away = not EarSpot.as_crab(session, local_peer) and session.off_island(EarSpot.peer(session, local_peer))
	_step_coming(keeper, delta)
	var told: bool = _tide_told_s > 0.0
	# Under the king tide the day's own is nothing to hear, nor as the great one comes or goes.
	var great: bool = keeper.king or keeper.king != _tide_king
	if keeper.low != _tide_low:
		_tide_low = keeper.low
		if keeper.low and not great:
			_place_tide(tuning.tide_ebb_id, tidal_cells(keeper))
		elif not keeper.low:
			if not told and not great:
				_place_tide(tuning.tide_flood_id, tidal_cells(keeper))
			_tide_told_s = 0.0
			if _in_chamber(keeper):
				_play(tuning.tide_caught_id)
	if keeper.king != _tide_king:
		_tide_king = keeper.king
		if not keeper.king:
			_place_tide(tuning.tide_ebb_id, keeper.flood)
		elif not told:
			_place_tide(tuning.tide_surge_id, keeper.flood)
		_tide_told_s = 0.0
	if keeper.bar_step > _tide_bar:
		_tide_bar = keeper.bar_step
		if not told:
			_play_step(keeper, keeper.bar_step)
		_tide_told_s = 0.0
	if keeper.surge_level != _tide_surge:
		var rose: bool = keeper.surge_level > _tide_surge
		_tide_surge = keeper.surge_level
		if rose:
			_play_tide(tuning.tide_surge_id)
		elif keeper.surge_level <= 0:
			_play_tide(tuning.tide_ebb_id)


# cuando-toca-el-agua: the sea starts over dry ground: said once, by the greatest that comes. The clock that turns the
# tide and the turn itself may fall in two frames, and what was told answers for both.
func _step_coming(keeper: TideKeeper, delta: float) -> void:
	_tide_asked_s += delta
	if _tide_comes and _tide_asked_s < tuning.tide_ask_s:
		return
	_tide_asked_s = 0.0
	var coming: Dictionary = keeper.coming_flood(TideCreep.TURN_S) if not keeper.king else {}
	var starts: bool = not coming.is_empty() and not _tide_comes and _tide_told_s <= 0.0
	_tide_comes = not coming.is_empty()
	if starts:
		if keeper.bar_floods:
			_play_step(keeper, keeper.bar_step + 1)
		elif coming["king"]:
			_place_tide(tuning.tide_surge_id, keeper.flood)
		else:
			_place_tide(tuning.tide_flood_id, tidal_cells(keeper))
	if starts or (_tide_comes and _tide_told_s > 0.0):
		_tide_told_s = tuning.tide_told_s
	else:
		_tide_told_s = maxf(_tide_told_s - delta, 0.0)


# A step of the last tide on the final bar: the sea all round.
func _play_step(keeper: TideKeeper, step_index: int) -> void:
	_play_tide(tuning.tide_surge_id, tuning.tide_last_db if step_index >= keeper.bar_steps() else 0.0)


func _play_tide(id: StringName, db_offset: float = 0.0) -> void:
	if not _tide_left:
		_play(id, db_offset)


func _place_tide(id: StringName, cells: Array[Vector2i]) -> void:
	if not _tide_left:
		_place_nearest(id, cells)


## The cells of `keeper`'s island that the day's tide covers and uncovers: the band, the cave's
## chamber, the mangrove's rim and the tide pools.
static func tidal_cells(keeper: TideKeeper) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.append_array(keeper.band)
	cells.append_array(keeper.chamber)
	cells.append_array(keeper.rim)
	cells.append_array(keeper.pools)
	return cells


func _in_chamber(keeper: TideKeeper) -> bool:
	var body: PlayerBody = EarSpot.body(session, local_peer)
	return is_instance_valid(body) and (not body.meters.dead or EarSpot.as_crab(session, local_peer)) and keeper.chamber.has(EarSpot.cell(session, local_peer))


# `id` from whichever of `cells` is nearest this peer's player (nothing with no cells or no player).
func _place_nearest(id: StringName, cells: Array[Vector2i]) -> void:
	var from: Variant = ear()
	if from == null or cells.is_empty():
		return
	var best: Vector2 = Vector2.ZERO
	var best_d: float = INF
	for cell: Vector2i in cells:
		var at: Vector2 = IslandLayout.cell_center(cell)
		var d: float = at.distance_squared_to(from)
		if d < best_d:
			best_d = d
			best = at
	_place(id, best)


# --- the generators and the places ----------------------------------------------------------------

func _step_hums(delta: float) -> void:
	var seen: Dictionary[int, bool] = {}
	var loudest: Dictionary[StringName, Vector2] = {}
	var from: Variant = ear()
	for node: Node in session.get_children():
		var generator := node as Generator
		if generator == null or generator.data == null or generator.is_queued_for_deletion():
			continue
		var key: int = generator.get_instance_id()
		seen[key] = true
		var runs: bool = generator.state == Generator.State.RUNNING
		var was: Variant = _generators.get(key)
		_generators[key] = runs
		if was != null and runs != bool(was):
			# la-candela-y-el-ciclon: it dies lower than it caught, and a lamp has a sound of its own for being lit.
			_place(generator.data.cough_id, generator.global_position, 0.0, 1.0 if runs else tuning.cough_stop_pitch)
			if runs:
				_place(generator.data.started_id, generator.global_position)
		var hum: StringName = generator.data.hum_id
		if hum.is_empty():
			continue
		if not loudest.has(hum):
			loudest[hum] = Vector2(0.0, 0.0)
		var heard: Variant = tuning.placement(generator.global_position, from) if runs and from != null else null
		if heard != null:
			var level: float = db_to_linear(heard.x)
			if level > loudest[hum].x:
				loudest[hum] = Vector2(level, heard.y)
	for key: int in _generators.keys():
		if not seen.has(key):
			_generators.erase(key)
	_step_places(delta, from, loudest)
	for hum: StringName in hum_levels.keys():
		if not loudest.has(hum):
			loudest[hum] = Vector2(0.0, 0.0)
	for hum: StringName in loudest.keys():
		_ask_hum(hum, loudest[hum].x, loudest[hum].y)


# cada-cayo-suena: every place that speaks now: a loop joins `loudest`, a one-shot waits its gap out.
func _step_places(delta: float, from: Variant, loudest: Dictionary[StringName, Vector2]) -> void:
	var seen: Dictionary[int, bool] = {}
	var phase: DataEnums.DayPhase = phase_source.call()
	for node: Node in get_tree().get_nodes_in_group(PlaceSpeaker.GROUP) if is_inside_tree() else []:
		var speaker := node as PlaceSpeaker
		if speaker == null or speaker.is_queued_for_deletion() or not session.is_ancestor_of(speaker) or not speaker.is_speaking(phase):
			continue
		seen[speaker.get_instance_id()] = true
		_speak(speaker.get_instance_id(), speaker.voice, speaker.global_position, delta, from, loudest)
	var rest := session.get_node_or_null(DominoNight.REST_NAME) as RestKeeper
	var voice: PlaceVoice = DominoTuning.standard().voice
	if not _follow_tables() and rest != null and voice != null:
		for peer: int in rest.table_peers():
			var body: PlayerBody = session.body(peer)
			if is_instance_valid(body):
				seen[rest.get_instance_id()] = true
				_speak(rest.get_instance_id(), voice, body.global_position, delta, from, loudest)
				break
	for key: int in _gaps.keys():
		if not seen.has(key):
			_gaps.erase(key)


func _speak(key: int, voice: PlaceVoice, at: Vector2, delta: float, from: Variant, loudest: Dictionary[StringName, Vector2]) -> void:
	var level_db: float = voice.level_db + (voice.calm_db if voice.calm_db < 0.0 and not _windy() else 0.0)
	if _is_loop(voice.sound_id):
		var heard: Variant = tuning.placement(at, from) if from != null else null
		var level: float = db_to_linear(heard.x + level_db) * voice.reach(at.distance_to(from) / CreatureSounds.TILE_PX) if heard != null else 0.0
		if level > loudest.get(voice.sound_id, Vector2(-1.0, 0.0)).x:
			loudest[voice.sound_id] = Vector2(level, heard.y if heard != null else 0.0)
		return
	if not _gaps.has(key):
		_gaps[key] = _dice.randf_range(0.0, voice.gap_max_s)
		return
	_gaps[key] -= delta
	if _gaps[key] <= 0.0:
		_gaps[key] = _dice.randf_range(voice.gap_min_s, voice.gap_max_s)
		_say(voice, at, from, level_db)


# One sound of a place's voice, now.
func _say(voice: PlaceVoice, at: Vector2, from: Variant, level_db: float) -> void:
	var reach: float = voice.reach(at.distance_to(from) / CreatureSounds.TILE_PX) if from != null else 0.0
	if reach > 0.0:
		_place(voice.sound_id, at, level_db + linear_to_db(reach))


# cuando-toca-el-agua: listens to every dominoes table of this session; whether a game on one of them is drawn now.
func _follow_tables() -> bool:
	var drawn: bool = false
	for node: Node in get_tree().get_nodes_in_group(DominoTable.GROUP) if is_inside_tree() else []:
		var table := node as DominoTable
		if table == null or table.is_queued_for_deletion() or not session.is_ancestor_of(table):
			continue
		drawn = drawn or table.visible
		if not table.slapped.is_connected(_on_slapped):
			table.slapped.connect(_on_slapped.bind(table))
	return drawn


func _on_slapped(table: DominoTable) -> void:
	var voice: PlaceVoice = DominoTuning.standard().voice
	if voice != null and is_instance_valid(session) and is_instance_valid(table):
		_say(voice, table.global_position, ear(), voice.level_db)


# la-candela-y-el-ciclon: whether a wind blows on the island now (a breeze, a squall, a hurricane, the norte).
func _windy() -> bool:
	var weather: StringName = weather_source.call()
	return int(norte_source.call()) > 0 or RunAmbience.is_squall(weather, _sounds()) or RunAmbience.is_breeze(weather, _sounds())


func _is_loop(id: StringName) -> bool:
	var entry: SoundData = _sounds().entry(id)
	return entry != null and entry.loop


func _sounds() -> SoundBank:
	if _bank == null:
		_bank = load(SoundBank.STANDARD_PATH) as SoundBank
	return _bank


func _ask_hum(hum: StringName, level: float, side: float) -> void:
	var out: Node = _out()
	if level > 0.0 and out.has_method(&"set_loop_pan"):
		out.call(&"set_loop_pan", hum, side)
	if is_equal_approx(level, hum_levels.get(hum, 0.0)) and hum_levels.has(hum):
		return
	hum_levels[hum] = level
	if out.has_method(&"set_loop_level"):
		out.call(&"set_loop_level", hum, level)


# --- out ------------------------------------------------------------------------------------------

## Where this peer listens from: its player, else nowhere (null).
func ear() -> Variant:
	return EarSpot.at(session, local_peer)


func _place(id: StringName, at: Vector2, db_offset: float = 0.0, pitch: float = 1.0, take: int = -1) -> void:
	if id.is_empty():
		return
	var from: Variant = ear()
	if from == null:
		return
	var heard: Variant = tuning.placement(at, from)
	if heard == null:
		return
	played.append(id)
	_out().play_sfx_at(id, heard.x + db_offset, heard.y, pitch, take)


func _play(id: StringName, db_offset: float = 0.0) -> void:
	if id.is_empty():
		return
	played.append(id)
	_out().play_sfx(id, db_offset)


func _out() -> Node:
	return audio if audio != null else AudioManager
