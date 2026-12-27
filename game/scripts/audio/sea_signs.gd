class_name SeaSigns
extends Node
## lo-que-trae-la-mar: one per peer, under the run's HUD beside SeaSounds. Each frame it reads the crossing this
## peer's player rides, from state every peer already holds, and plays what the sea brings, from its side:
## - What to dodge, while there is time: a waterspout turning nearer, and the water breaking on a rock the vessel
##   runs into if nobody paddles (CrossingCourse), gone the moment it is clear. Both are loops that grow. In a squall
##   the rock starts louder (la-mar-con-lo-suyo): the rain and the wind would cover it, and nobody sees far then.
##   la-mar-con-lo-suyo: floating sticks on that course knock twice, once for each lot, as the row calls them.
## - A fin coming up, the tiger's own sting, the lunge, and the tail of one that was shooed. cuando-toca-el-agua: the
##   lunge as the shark is drawn to rush, and its jaws as they shut on somebody in the water (CrossingSharks), or at once
##   when that bite is their end.
## - The lookout's whistle when they call something early; a mat of sargassum taking hold.
## - Who and what comes by (EncounterTuning "Sounds"): another raft, a castaway, a turtle, dolphins.
## - recien-llegao: what they say: a line of the crossing's strip in quotes is somebody's own words, and is talked on
##   their instrument as people ashore talk (Habladera), once. The rest of the strip is the riders' own remark.
## - The stern line thrown, running and creaking as it loads, and a fish that got away.
## - What somebody held falling in, and sinking for good; a bottle uncorked; the stove put out, and a plate eaten.
##   con-el-oido-puesto: and what went over the side for want of room in a bag. cuando-toca-el-agua: a thing that flies
##   out of somebody's hands is heard where it falls in, as it does.
## - The current taking the vessel east past the line's warning.
## - The last crossing's lights: Florida nearer and nearer, and the false ones buzzing for whoever believes them.
##   con-el-oido-puesto: the moment the true ones come up, and each shore from where it is drawn, so as the vessel is
##   paddled to one side they move over to the other.
## The first sight of a crossing only seeds. It writes nothing to the session, adds no synced property or RPC and
## never draws from the simulation's dice, so it never changes the simulation, and it works the same solo and
## offline.

## The crossing's own HUD, by its name there.
const HUD: NodePath = ^"Hud"
## What opens and shuts somebody's own words, in Spanish and in English.
const QUOTES: PackedStringArray = ["«»", "\"\""]


## recien-llegao: somebody out there talking: on what, the tune, how far they are in it (characters; under 0 their hail
## is still heard), and where they are: an encounter, or null for the fisherman.
class Talk:
	var voice: HablaVoice
	var line: Habladera
	var chars: float = 0.0
	var who: CrossingEncounter = null


var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: SeaSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()
## This peer's sky, read each frame; tests replace it.
var weather_source: Callable = func() -> StringName: return WeatherManager.weather_id()

var _bank: SoundBank = null
# The crossing last read (its instance id, 0 for none), and what it had shown: the fins up, struck and shooed, the
# beats called early, the mats met, the sticks told, and each encounter's state and whether it was seen.
var _key: int = 0
var _fins: Dictionary[int, bool] = {}
var _struck: Dictionary[int, bool] = {}
var _shooed: Dictionary[int, bool] = {}
var _early: Dictionary[int, bool] = {}
var _mats: Dictionary[int, bool] = {}
var _sticks: Dictionary[int, bool] = {}
# cuando-toca-el-agua: seconds this has listened, and when jaws were last heard as they were drawn shut, and as somebody
# died of them.
var _now_s: float = 0.0
var _jaws_s: float = -INF
var _last_bite_s: float = -INF
var _met: Dictionary[StringName, int] = {}
var _seen: Dictionary[StringName, bool] = {}
# recien-llegao: the strip's line as last read, the ones already said on this crossing, and who is talking.
var _strip: String = ""
var _said: Dictionary[String, bool] = {}
var _talk: Talk = null
# The stern line: its state, when its last fight ended, and how far along it is to its next creak (0 to 1).
var _line: int = 0
var _line_end_s: float = -1.0
var _creak: float = 1.0
# When each rider last lost something, had it sink, and the plops still to come (peer -> seconds).
var _dropped: Dictionary[int, float] = {}
var _sank: Dictionary[int, float] = {}
var _plops: Dictionary[int, float] = {}
# The newest thing afloat that was looked at (CrossingOverboard's ids only grow), and the ones still in the air.
var _last_adrift: int = 0
var _aloft: Dictionary[int, bool] = {}
var _bottle: int = 0
var _doused_s: float = -1.0
var _eaten_s: float = -1.0
var _dragged: bool = false
# con-el-oido-puesto: whether Florida's lights have been up on this crossing.
var _shore_up: bool = false
var _bound: bool = false


func _init() -> void:
	name = "SeaSigns"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	out.hush()


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = SeaSoundTuning.standard()
	_bank = load(SoundBank.STANDARD_PATH) as SoundBank
	out.bind(run_session, peer_id)
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	var crossing: Crossing = Crossing.ridden_by(session, _ear_peer())
	if crossing == null or crossing.plan == null or crossing.rider_state(_ear_peer()) == Crossing.Rider.DEAD:
		_key = 0
		_talk = null
		out.hush()
		return
	var fresh: bool = crossing.get_instance_id() != _key
	_key = crossing.get_instance_id()
	if fresh:
		_forget()
	# A crossing first seen is read as any other step, without a one-shot of what it already shows.
	_step_course(crossing, fresh)
	_step_sharks(crossing, fresh)
	_step_watch(crossing, fresh)
	_step_mats(crossing, fresh)
	_step_met(crossing, fresh)
	_step_talk(crossing, delta, fresh)
	_step_line(crossing, delta, fresh)
	_step_overboard(crossing, delta, fresh)
	_step_deck(crossing, fresh)
	_step_shore(crossing, fresh)


func _forget() -> void:
	for marks: Dictionary[int, bool] in [_fins, _struck, _shooed, _early, _mats, _sticks]:
		marks.clear()
	_met.clear()
	_seen.clear()
	_strip = ""
	_said.clear()
	_talk = null
	_dropped.clear()
	_sank.clear()
	_plops.clear()
	_last_adrift = 0
	_aloft.clear()
	_shore_up = false


# --- what to dodge --------------------------------------------------------------------------------

func _step_course(crossing: Crossing, fresh: bool) -> void:
	var spout: CrossingBeat = crossing.waterspout_coming()
	if spout != null:
		var near: float = 1.0 - (spout.time_s - crossing.elapsed_s) / maxf(crossing.tuning.waterspout_warn_s, 0.1)
		out.ask(tuning.spout_id, _grown(tuning.spout_from, near), _lane_side(crossing, spout))
	else:
		out.ask(tuning.spout_id, 0.0)
	var rock: CrossingBeat = rock_ahead(crossing)
	if rock != null:
		var near: float = 1.0 - (rock.time_s - crossing.elapsed_s) / maxf(crossing.tuning.hazard_lead_s, 0.1)
		var from: float = tuning.rock_from_squall if RunAmbience.is_squall(weather_source.call(), _bank) else tuning.rock_from
		out.ask(tuning.rock_ahead_id, _grown(from, near), _lane_side(crossing, rock))
	else:
		out.ask(tuning.rock_ahead_id, 0.0)
	_step_sticks(crossing, fresh)


# la-mar-con-lo-suyo: the sticks the vessel runs into if nobody touches the paddle, once for each lot, as they come onto
# the sea or as she is steered into their way. For whoever has a deck under them, as the row that calls them.
func _step_sticks(crossing: Crossing, fresh: bool) -> void:
	var aboard: bool = crossing.rider_state(_ear_peer()) != Crossing.Rider.IN_WATER and crossing.vessel_of(_ear_peer()).intact()
	for index: int in crossing.plan.events.size():
		var beat: CrossingBeat = crossing.plan.beat_at(index)
		if beat.kind != CrossingBeat.Kind.DEBRIS or beat.is_sargassum() or _sticks.has(index):
			continue
		var left_s: float = beat.time_s - crossing.elapsed_s
		# Any later and it would be heard with the blow.
		if left_s > crossing.tuning.hazard_lead_s or left_s < tuning.sticks_least_s:
			continue
		if fresh or (aboard and CrossingCourse.hits(crossing, beat)):
			_sticks[index] = true
			if not fresh:
				out.play(tuning.sticks_ahead_id, 0.0, _lane_side(crossing, beat))


## The next rock `crossing`'s vessel runs into if nobody touches the paddle, once it is on the sea; or null.
func rock_ahead(crossing: Crossing) -> CrossingBeat:
	var next: CrossingBeat = null
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		var left_s: float = beat.time_s - crossing.elapsed_s
		if beat.kind != CrossingBeat.Kind.ROCK or left_s <= 0.0 or left_s > crossing.tuning.hazard_lead_s:
			continue
		if (next == null or beat.time_s < next.time_s) and CrossingCourse.hits(crossing, beat):
			next = beat
	return next


# A loop's level `near` (0 to 1) of the way, from `from` to full.
func _grown(from: float, near: float) -> float:
	return lerpf(from, 1.0, clampf(near, 0.0, 1.0))


# The side a lane beat bears down on, from the vessel.
func _lane_side(crossing: Crossing, beat: CrossingBeat) -> float:
	return _side_of_lane(crossing, float(beat.lane))


# The side `lane` (tiles east of the line) lies on, from the vessel.
func _side_of_lane(crossing: Crossing, lane: float) -> float:
	return clampf((lane - crossing.steer.position) / maxf(tuning.lane_tiles, 0.1), -1.0, 1.0) * tuning.lane_pan


# --- fins, the lookout and the mats ---------------------------------------------------------------

func _step_sharks(crossing: Crossing, fresh: bool) -> void:
	_follow_sharks(crossing)
	for index: int in crossing.fins:
		var beat: CrossingBeat = crossing.plan.beat_at(index)
		var gone: bool = crossing.shooed.has(index)
		if not _fins.has(index):
			_fins[index] = true
			if not fresh and not gone:
				out.place(tuning.boss_fin_id if crossing.is_boss_pass(index) else tuning.fin_id, crossing.fins[index])
		if beat != null and not _struck.has(index) and _rushes(crossing, index, beat):
			_struck[index] = true
			if not fresh and not gone:
				out.place(tuning.lunge_id, crossing.fins[index])
	for index: int in crossing.fins:
		if _is_driven(crossing, index):
			_leaves(crossing, index, fresh)
	for index: int in crossing.shooed:
		_leaves(crossing, index, fresh)


# The tiger turns and goes as the small shark that stood for her is killed, and is heard to, as one that was shooed.
static func _is_driven(crossing: Crossing, index: int) -> bool:
	var sharks: CrossingSharks = CrossingSharks.of(crossing)
	var seen: CrossingSharks.Shown = sharks.shown(index) if sharks != null else null
	return seen != null and seen.driven


func _leaves(crossing: Crossing, index: int, fresh: bool) -> void:
	if _shooed.has(index):
		return
	_shooed[index] = true
	# A pass the stern line's blood put off (CrossingTroll.draw_shark) never had a fin.
	if not fresh and crossing.fins.has(index):
		out.place(tuning.shooed_id, crossing.fins[index])


# cuando-toca-el-agua: whether the shark of pass `index` has gone for them: as it is seen to, or by the clock where this
# peer draws none. One that was killed, or finds nobody and no hull to bite, never does.
func _rushes(crossing: Crossing, index: int, beat: CrossingBeat) -> bool:
	var sharks: CrossingSharks = CrossingSharks.of(crossing)
	var seen: CrossingSharks.Shown = sharks.shown(index) if sharks != null else null
	if seen == null or seen.pass_look == null:
		return crossing.elapsed_s >= beat.time_s - tuning.lunge_lead_s
	return not seen.felled and (seen.part == SharkPass.Part.RUSHING or seen.part == SharkPass.Part.BITING)


func _follow_sharks(crossing: Crossing) -> void:
	var sharks: CrossingSharks = CrossingSharks.of(crossing)
	if sharks != null and not sharks.bit.is_connected(_on_bit):
		sharks.bit.connect(_on_bit.bind(crossing.get_instance_id()))
	for peer: int in crossing.peers():
		var body: PlayerBody = crossing.body_of(peer)
		if is_instance_valid(body) and not body.meters.died.is_connected(_on_died):
			body.meters.died.connect(_on_died.bind(body))


# `at` is in the session's own coordinates. The hull that is bitten says so itself (SeaSounds).
func _on_bit(at: Vector2, swimmer: bool, crossing_key: int) -> void:
	if swimmer and crossing_key == _key and is_instance_valid(session) and _now_s - _last_bite_s > tuning.struck_within_s:
		_jaws_s = _now_s
		out.place(tuning.bite_id, session.to_global(at))


# At once, and not as they are drawn: alone at sea a bite can be the last, and the death that ends a run takes the HUD
# with it, and this listener too, before the next picture (as AlarmSounds has the bells). Whoever was down before it died
# of nobody coming, and those jaws were heard in their time.
func _on_died(body: PlayerBody) -> void:
	if not is_instance_valid(session) or not is_instance_valid(body) or body.meters.downed or body.meters.last_stand:
		return
	if Crossing.ridden_by(session, session.peer_of(body)) == null or not GameState.content.has_entry(&"creatures", body.meters.death_cause):
		return
	if _now_s - _jaws_s > tuning.struck_within_s:
		_last_bite_s = _now_s
		out.place((GameState.content.get_entry(&"creatures", body.meters.death_cause) as CreatureData).bite_sound_id, body.global_position)


func _step_watch(crossing: Crossing, fresh: bool) -> void:
	for index: int in crossing.early:
		if _early.has(index):
			continue
		_early[index] = true
		var body: PlayerBody = crossing.body_of(crossing.lookout) if crossing.lookout != 0 else null
		if not fresh and is_instance_valid(body):
			out.place(tuning.watch_id, body.global_position, 0.0, 0.0, tuning.watch_pitch)


func _step_mats(crossing: Crossing, fresh: bool) -> void:
	for index: int in crossing.plan.events.size():
		var beat: CrossingBeat = crossing.plan.beat_at(index)
		if not beat.is_sargassum() or _mats.has(index) or crossing.elapsed_s < beat.time_s:
			continue
		_mats[index] = true
		if not fresh and crossing.beat_hits_vessel(beat):
			out.play(tuning.mat_id, 0.0, _lane_side(crossing, beat))


# --- who comes by ---------------------------------------------------------------------------------

func _step_met(crossing: Crossing, fresh: bool) -> void:
	for encounter: CrossingEncounter in crossing.encounters:
		var id: StringName = encounter.tuning.piece_id
		var was: int = _met.get(id, 0)
		_met[id] = encounter.state
		if not _seen.has(id):
			_see(crossing, encounter, fresh)
		if fresh or encounter.state == was:
			continue
		if encounter.state == CrossingEncounter.LOST:
			out.play(encounter.tuning.lost_sound_id, tuning.away_db)
		elif encounter.tuning.hailed:
			# Whoever was hailed answers from their own raft.
			var beat: CrossingBeat = _beat_of(crossing, encounter)
			out.place(encounter.tuning.taken_sound_id, crossing.beat_center(beat) if beat != null else crossing.deck_center())
		else:
			_place_rider(encounter.tuning.taken_sound_id, crossing, encounter.state)


# The moment whoever comes by is out there to see: heard once, from there.
func _see(crossing: Crossing, encounter: CrossingEncounter, fresh: bool) -> void:
	var beat: CrossingBeat = _beat_of(crossing, encounter)
	if beat == null or not crossing.beat_on_sea(beat) or not crossing.beat_shown(beat):
		return
	_seen[encounter.tuning.piece_id] = true
	var mood: EncounterMood = encounter.mood(crossing)
	var own: bool = mood != null and not mood.sight_sound_id.is_empty()
	if not fresh:
		out.place(mood.sight_sound_id if own else encounter.tuning.sight_sound_id, crossing.beat_center(beat))


func _beat_of(crossing: Crossing, encounter: CrossingEncounter) -> CrossingBeat:
	var piece: int = encounter.piece(crossing.tuning)
	var at: int = crossing.plan.find_piece(piece) if piece >= 0 else -1
	return crossing.plan.beat_at(at) if at >= 0 else null


# recien-llegao: whoever's words come up on the strip says them, and is quiet as soon as another line has it: a danger
# that is called, or the cutter, whose loudhailer has the strip for as long as it bears down.
func _step_talk(crossing: Crossing, delta: float, fresh: bool) -> void:
	var hud := crossing.get_node_or_null(HUD) as CrossingHud
	var strip: String = hud.shown_line if hud != null else ""
	if strip != _strip:
		_strip = strip
		_talk = null
		if fresh:
			_said[strip] = true
		elif not _said.has(strip):
			_talk = _talk_of(crossing, strip)
	if _talk == null:
		return
	var note: Habladera.Syllable = _talk.line.due(_talk.chars)
	_talk.chars += delta * CaptureScene.REVEAL_CHARS_PER_S
	if note == null:
		return
	_said[strip] = true
	var beat: CrossingBeat = _beat_of(crossing, _talk.who) if _talk.who != null else null
	var pitch: float = _talk.voice.pitch * note.pitch
	if beat != null:
		out.place(_talk.voice.id, crossing.beat_center(beat), tuning.voice_db + note.volume_db, 0.0, pitch, &"", note.vowel)
	else:
		out.play(_talk.voice.id, tuning.voice_db + note.volume_db, _fisherman_side(crossing) if _talk.who == null else 0.0, pitch, &"", note.vowel)
	if _talk.line.is_over():
		_talk = null


# Whoever says the strip's line `strip`, ready to start; null when it is nobody's own words, or those of somebody left
# behind, who is out of earshot by then: no tune goes with that.
func _talk_of(crossing: Crossing, strip: String) -> Talk:
	var words: String = own_words(strip)
	if words.is_empty():
		return null
	var talk := Talk.new()
	talk.line = Habladera.of(words, DataEnums.Emotion.NEUTRAL, HabladeraTuning.standard().call_notes)
	if talk.line.syllables.is_empty():
		return null
	var after_s: float = 0.0
	if _fisherman_speaks(crossing):
		var strait := EstrechoTuning.standard()
		talk.voice = HablaVoice.new(strait.fisherman_talk_sound_id, strait.fisherman_talk_pitch)
	else:
		for encounter: CrossingEncounter in crossing.encounters:
			if encounter.state != CrossingEncounter.LOST and encounter.line_for(crossing, session.locale) == strip:
				talk.who = encounter
				talk.voice = voice_of(encounter.tuning)
				after_s = encounter.tuning.talk_after_s
				break
	if talk.voice == null or not talk.voice.talks():
		return null
	talk.chars = talk.line.syllables[0].at - after_s * CaptureScene.REVEAL_CHARS_PER_S
	return talk


## The words of `line` that somebody says: what stands between its first quote and its last, or "" with none.
static func own_words(line: String) -> String:
	for pair: String in QUOTES:
		var from: int = line.find(pair[0])
		var to: int = line.rfind(pair[1])
		if from >= 0 and to > from:
			return line.substr(from + 1, to - from - 1).replace(pair[0], "").replace(pair[1], "")
	return ""


## The instrument of whoever `encounter` is: its own, or its crew's.
static func voice_of(encounter: EncounterTuning) -> HablaVoice:
	if not encounter.talk_sound_id.is_empty():
		return HablaVoice.new(encounter.talk_sound_id, encounter.talk_pitch)
	if encounter.crew_npc.is_empty() or not GameState.content.has_entry(&"npcs", encounter.crew_npc):
		return HablaVoice.new()
	return HablaVoice.of_npc(GameState.content.get_entry(&"npcs", encounter.crew_npc) as NpcData)


# el-canal-68: whether the Miami fisherman has the strip now.
func _fisherman_speaks(crossing: Crossing) -> bool:
	var beat: CrossingBeat = EstrechoPass.fisherman_of(crossing.plan) if crossing.in_strait else null
	var since_s: float = crossing.elapsed_s - beat.time_s if beat != null else -1.0
	return since_s >= 0.0 and since_s < EstrechoTuning.standard().fisherman_line_s


func _fisherman_side(crossing: Crossing) -> float:
	return FishermanTow.motor_pan(crossing, load(SoundBank.STANDARD_PATH) as SoundBank)


# --- the stern line -------------------------------------------------------------------------------

# The bite, the line parting and the fish landed are WorldSounds'.
func _step_line(crossing: Crossing, delta: float, fresh: bool) -> void:
	var troll: CrossingTroll = crossing.troll
	var was: int = _line
	var ended: bool = not is_equal_approx(troll.outcome_at_s, _line_end_s)
	_line = int(troll.state)
	_line_end_s = troll.outcome_at_s
	var at: Vector2 = troll.point.global_position if is_instance_valid(troll.point) else crossing.deck_center()
	if not fresh:
		if was == CrossingTroll.State.IN and _line == CrossingTroll.State.OUT:
			out.place(tuning.line_throw_id, at)
		if ended and troll.outcome == CrossingTroll.Outcome.GOT_AWAY:
			out.place(tuning.line_away_id, at)
	var fighting: bool = troll.state == CrossingTroll.State.FIGHT
	out.ask(tuning.line_run_id, 1.0 if fighting and troll.running else 0.0, out.side_of(at))
	if not fighting or troll.reeler == 0 or troll.tension < tuning.creak_from:
		_creak = 1.0
		return
	# Faster and faster as it loads, not only from one creak to the next.
	_creak += delta / maxf(lerpf(tuning.creak_slow_s, tuning.creak_fast_s, troll.tension), 0.05)
	if _creak >= 1.0:
		_creak = 0.0
		out.place(tuning.line_creak_id, at, lerpf(tuning.creak_soft_db, 0.0, troll.tension))


# --- what goes in the water, and what happens on the deck -----------------------------------------

func _step_overboard(crossing: Crossing, delta: float, fresh: bool) -> void:
	for peer: int in crossing.peers():
		var fell_s: float = crossing.overboard.dropped_at.get(peer, -1.0)
		var sank_s: float = crossing.overboard.sank_at.get(peer, -1.0)
		if not fresh and fell_s > _dropped.get(peer, -1.0):
			# The rider's own splash first, then what they held.
			_plops[peer] = tuning.plop_after_s
		if not fresh and sank_s > _sank.get(peer, -1.0):
			_place_rider(tuning.sink_id, crossing, peer)
		_dropped[peer] = fell_s
		_sank[peer] = sank_s
	for peer: int in _plops.keys():
		_plops[peer] -= delta
		if _plops[peer] <= 0.0:
			_plops.erase(peer)
			_place_rider(tuning.plop_id, crossing, peer)
	# bota-algo: a stack thrown over the side. con-el-oido-puesto: and what had no room in the bag (lay_afloat): the gift or
	# the fish it was is heard first. Both fly out of their hands (AdriftPoint); what they held as they fell in is heard
	# above already.
	var last: int = _last_adrift
	var splashed: Dictionary[int, bool] = {}
	for entry: Dictionary in crossing.overboard.adrift:
		var id: int = entry["id"]
		var owner_peer: int = entry["owner"]
		if id > last:
			_last_adrift = maxi(_last_adrift, id)
			if not fresh and (entry["thrown"] or not is_equal_approx(float(entry["from_s"]), crossing.overboard.dropped_at.get(owner_peer, -1.0))):
				_aloft[id] = true
		if not _aloft.has(id) or crossing.elapsed_s - float(entry["from_s"]) < AdriftPoint.FLY_S:
			continue
		_aloft.erase(id)
		# Two that fall together are one plop.
		if not splashed.has(owner_peer):
			splashed[owner_peer] = true
			out.place(tuning.plop_id, crossing.overboard.position_of(crossing, entry), _of(owner_peer))
	for id: int in _aloft.keys():
		if crossing.overboard.thing(id).is_empty():
			# Caught before it was in the water.
			_aloft.erase(id)


func _step_deck(crossing: Crossing, fresh: bool) -> void:
	var bottle: int = crossing.bottle.taker
	if not fresh and _bottle == 0 and bottle != 0:
		_place_rider(tuning.cork_id, crossing, bottle)
	_bottle = bottle
	var stove: CrossingStove = crossing.stove
	if not fresh and stove.doused_at_s > _doused_s:
		out.place(tuning.stove_out_id, stove.point.global_position if is_instance_valid(stove.point) else crossing.deck_center())
	if not fresh and stove.eaten_at_s > _eaten_s:
		_place_rider(tuning.eat_id, crossing, stove.eater)
	_doused_s = stove.doused_at_s
	_eaten_s = stove.eaten_at_s
	var dragged: bool = crossing.drift.warning(crossing.route)
	if not fresh and dragged and not _dragged:
		# The Gulf Stream only ever pushes east.
		out.play(tuning.current_id, 0.0, tuning.lane_pan)
	_dragged = dragged


func _place_rider(id: StringName, crossing: Crossing, peer: int) -> void:
	var body: PlayerBody = crossing.body_of(peer)
	if is_instance_valid(body):
		out.place(id, body.global_position, _of(peer))


# How far below this player's own a sound of `peer`'s is.
func _of(peer: int) -> float:
	return 0.0 if peer == _ear_peer() else tuning.mate_db


# --- the last crossing's lights -------------------------------------------------------------------

# con-el-oido-puesto: the lights are up once a run, and that is the sight of it. Both shores stand over a lane of the sea
# (FalseShoreView): Florida dead ahead on the line, the false ones off it.
func _step_shore(crossing: Crossing, fresh: bool) -> void:
	var lights: FalseShore = crossing.fe
	var body: PlayerBody = crossing.body_of(_ear_peer())
	var up: bool = lights.true_shown(crossing)
	if up and not _shore_up and not fresh:
		out.play(tuning.shore_seen_id, tuning.shore_seen_db, _side_of_lane(crossing, 0.0))
	# For good: the host's word can set a guest's clock back over that very moment.
	_shore_up = _shore_up or up
	if not up:
		out.ask(tuning.shore_id, 0.0)
		out.ask(tuning.false_shore_id, 0.0)
		return
	var from_s: float = lights.window(crossing).x
	out.ask(tuning.shore_id, _grown(tuning.shore_from, inverse_lerp(from_s, crossing.plan.length_s, crossing.elapsed_s)), _side_of_lane(crossing, 0.0))
	var fooled: bool = lights.false_shown(crossing) and is_instance_valid(body) and lights.believes(body.meters)
	out.ask(tuning.false_shore_id, 1.0 if fooled else 0.0, _side_of_lane(crossing, lights.false_lane(crossing)))


# The peer this one hears with: its own, or the teammate it watches.
func _ear_peer() -> int:
	return EarSpot.peer(session, local_peer)
