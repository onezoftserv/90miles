class_name RaidWarning
extends Node
## island-threats "The raid is announced": the night raid's warning on this peer's HUD. While any
## raider of the run stands gathered at its nest (a NightRaid creature whose synced state is GATHER,
## which is the whole warning: the host brings the wave out and holds it there) the HUD's notice row
## reads the tuning's warning line, coming back after any refusal shown over it, and the tuning's
## sound plays once as the warning starts. When the wave leaves the nest the raid line shows for a
## few seconds and the sound plays once more. The text carries everything; the sound adds nothing a
## player must hear. It reads the creatures' synced state and writes nothing to the run, so it is
## the same on every peer, the host and a solo player included.

## Seconds one showing of the warning line lasts; it is shown again while the warning does.
const SHOW_S: float = 1.0

var session: CoopSession = null
var notice: HudNotice = null
var tuning: ThreatTuning = preload("res://resources/threat_tuning.tres")
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is shown while a screen is over the run.
var screen_shown: bool = false

var _warning: bool = false


func _init() -> void:
	name = "RaidWarning"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s creatures from now on, writing on `row`.
func bind(run_session: CoopSession, row: HudNotice) -> void:
	session = run_session
	notice = row
	step()


## True while a wave stands gathered at its nest.
func is_warning() -> bool:
	return _warning


## One frame of reading.
func step() -> void:
	if not is_instance_valid(session) or not is_instance_valid(notice):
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
		_cue()
	elif _warning and not gathered and out and not screen_shown:
		_cue()
		notice.show_line(tuning.raid_line(locale), tuning.raid_line_s)
	_warning = gathered
	if gathered and not screen_shown and notice.shown_text().is_empty():
		notice.show_line(tuning.warning_line(locale), SHOW_S)


func _cue() -> void:
	var out: Node = audio if audio != null else AudioManager
	out.call(&"play_sfx", tuning.warning_sound_id)
