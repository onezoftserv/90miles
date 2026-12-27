class_name RaidWarning
extends Node
## island-threats "The raid is announced": the night raid's warning on this peer's HUD. While any
## raider of the run stands gathered at its nest (a NightRaid creature whose synced state is GATHER,
## which is the whole warning: the host brings the wave out and holds it there) the HUD's notice row
## reads the tuning's warning line, coming back after any refusal shown over it, and the tuning's
## sound plays once as the warning starts. When the wave leaves the nest the raid line shows for a
## few seconds and the sound plays once more. The text carries everything; the sound adds nothing a
## player must hear. los-avisos: and once the last of the wave is gone, another says so. It reads the
## creatures' synced state and writes nothing to the run, so it is the same on every peer, the host and
## a solo player included.
## letra-entera: a player away from the island (at sea, or waiting on the next shore) neither sees nor
## hears the island's raid; a warning standing as they leave is dropped from the row.
## en-la-mala: both lines are alerts (HudNotice.Priority.ALERT): news waits behind the warning, a
## refusal shows over it and the warning comes back after; it shows again whenever the row holds
## nothing above news.
## lo-que-acaba-de-pasar: each warning is said in one way from start to end, the one this player's game has not
## shown or showed longest ago.
## la-tropa-entera: whoever died and looks on reads that they come, and not where to run; and with the friend they watch
## away from the island, neither.
## la-ultima-lectura (creatures-ai "The crabs in the rain"): the line as they leave names a fire only under a sky
## that lets one burn.

## Seconds one showing of the warning line lasts; it is shown again while the warning does.
const SHOW_S: float = 1.0
## What this player's game remembers the ways of the warning by.
const WAY_STEM: String = "aviso_cangrejos"
## What the line as the wave leaves is, by the weather (OtrosOjos has its other ways).
const DRY_KEY: StringName = &"cangrejos"
const RAIN_KEY: StringName = &"cangrejos_lluvia"
const STORM_KEY: StringName = &"cangrejos_ciclon"

var session: CoopSession = null
var notice: HudNotice = null
## The peer whose HUD this is (0: the session's own).
var local_peer: int = 0
var tuning: ThreatTuning = preload("res://resources/threat_tuning.tres")
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is shown while a screen is over the run.
var screen_shown: bool = false

var _warning: bool = false
# The way this warning is said in.
var _way: int = 0
# Raiders were out of the nest as of the last look.
var _raided: bool = false


func _init() -> void:
	name = "RaidWarning"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s creatures from now on, writing on `row` for `peer_id`'s player (0: the
## session's own).
func bind(run_session: CoopSession, row: HudNotice, peer_id: int = 0) -> void:
	session = run_session
	notice = row
	local_peer = peer_id
	step()


## letra-entera: the peer whose view this is.
func viewer() -> int:
	if local_peer != 0 or not is_instance_valid(session):
		return local_peer
	return session.multiplayer.get_unique_id()


## True while a wave stands gathered at its nest.
func is_warning() -> bool:
	return _warning


## One frame of reading.
func step() -> void:
	if not is_instance_valid(session) or not is_instance_valid(notice):
		return
	# letra-entera: away from the island the raid is not theirs; a warning on the row goes with them.
	if session.view_off_island(viewer()):
		if _warning:
			notice.drop_line(tuning.warning_line(CoopSession.locale_of(session), _way))
		# la-tropa-entera: whoever died only looked at another friend: it is the same warning when they look back.
		if not _is_dead():
			_warning = false
		_raided = false
		return
	var gathered: bool = false
	var out: bool = false
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or not creature.brain is NightRaid:
			continue
		if creature.state_id == NightRaid.State.GATHER:
			gathered = true
		else:
			out = true
	var locale: String = CoopSession.locale_of(session)
	if gathered and not _warning:
		_way = session.way_of(WAY_STEM, tuning.warning_way_count())
		_cue(tuning.warning_sound_id)
	elif _warning and not gathered and out and not screen_shown:
		_cue(tuning.warning_sound_id)
		if not _is_dead():
			notice.show_line(_raid_words(locale), tuning.raid_line_s, HudNotice.Priority.ALERT)
	elif _raided and not out and not gathered:
		_cue(tuning.over_sound_id)
	_warning = gathered
	_raided = out
	if gathered and not screen_shown and notice.shown_priority() < HudNotice.Priority.ALERT and not notice.has_line(tuning.warning_line(locale, _way)):
		notice.show_line(tuning.warning_line(locale, _way), SHOW_S, HudNotice.Priority.ALERT)


func _is_dead() -> bool:
	var player: PlayerBody = session.body(viewer())
	return player != null and player.meters.dead


# la-ultima-lectura: what saves whoever they come for, under the weather there is now: the rain puts every fire out
# (Fire reads the same number), and the hurricane hurts whoever is out in it.
func _raid_words(locale: String) -> String:
	var id: StringName = session.climate.weather_id
	var weather := GameState.content.get_entry(&"weather", id) as WeatherData if not id.is_empty() else null
	if weather == null or weather.fire_extinguish_s < 0.0:
		return OtrosOjos.say(session, DRY_KEY, tuning.raid_line(locale), locale)
	if weather.exposed_damage_per_s > 0.0:
		return OtrosOjos.say(session, STORM_KEY, Habla.of_pair(tuning.raid_storm_line, locale), locale)
	return OtrosOjos.say(session, RAIN_KEY, Habla.of_pair(tuning.raid_rain_line, locale), locale)


func _cue(id: StringName) -> void:
	if id.is_empty():
		return
	var out: Node = audio if audio != null else AudioManager
	out.call(&"play_sfx", id)
