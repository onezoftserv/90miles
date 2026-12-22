class_name SoundBank
extends Resource
## The sound bank (sound-pass design D3), res://resources/sound_bank.tres: every sound the game
## plays by id, and the numbers its cues read (the patrol motor's swell, the low-thirst step, the
## thunder, the ambience levels). Adding, replacing or retuning a sound edits only this file.
## Callers load STANDARD_PATH themselves (no static loader beside the typed entries array: art-pass
## K26 saw that leak scripts at exit).

const STANDARD_PATH: String = "res://resources/sound_bank.tres"
const SFX_FOLDER: String = "res://assets/audio/sfx/"
const LOOPS_FOLDER: String = "res://assets/audio/loops/"
## la-habladera: the instruments people talk with, `<id>_<vowel>.wav`, a file a vowel.
const TALK_FOLDER: String = "res://assets/audio/habla/"

@export var entries: Array[SoundData] = []

@export_group("Patrol motor")
## The motor's level as a boat's horizon warning starts, in dB under its bank level.
@export var motor_low_db: float = -24.0
## Its level as the warning ends, and while a boat in sight is within motor_near_tiles.
@export var motor_high_db: float = 0.0
## Tiles from the view within which a boat in sight is at motor_high_db.
@export var motor_near_tiles: float = 8.0
## Tiles at which a boat in sight has faded to motor_far_db; beyond twice this it is silent.
@export var motor_far_tiles: float = 28.0
@export var motor_far_db: float = -18.0
## el-megafono: seconds over which the crossing cutter's motor fades out after a pass or a loss.
@export var cutter_fade_s: float = 4.0
## el-megafono: how far to its side (0 centre to 1) the crossing cutter is heard: its motor while it
## is the louder source, its loudhailer and its siren.
@export_range(0.0, 1.0) var cutter_pan: float = 0.6
## la-guardia-y-los-bichos: a patrol boat on the island calling out: it has seen somebody (an alert), and any other
## call (all clear, the hour, the launch reporting in).
@export var patrol_alert_id: StringName = &"patrol_alert"
@export var patrol_calm_id: StringName = &"patrol_calm"

@export_group("Low thirst")
## thirst_low plays when thirst falls to this or less: the Sed bar's pulse step (MeterBar.CRITICAL_LOW).
@export var thirst_low_at: float = 25.0
## It plays again only after thirst has been above this.
@export var thirst_rearm_above: float = 30.0

@export_group("Thunder")
## Seconds between rolls while a squall blows, picked at random by the audio, never the game.
@export var thunder_gap_min_s: float = 9.0
@export var thunder_gap_max_s: float = 22.0
## A warned squall's thunder, in dB under the bank level: it is still far off.
@export var thunder_far_db: float = -12.0
## Weathers that blow: thunder, and the wind at its squall level.
## la-candela-y-el-ciclon: the hurricane is one, and the loudest.
@export var squall_weathers: Array[StringName] = [&"squall", &"huracan"]
## palmas-al-viento D7: weathers that bring a breeze ashore: the wind at `wind_breeze` on an island.
@export var breeze_weathers: Array[StringName] = [&"brisa"]

@export_group("Fog")
## lo-que-trae-la-mar: weathers that muffle the sea and the birds to `fog_hush` of their level, and hide a lost
## ship whose horn is heard after `fog_horn_first_s` and then every `fog_horn_gap_s` seconds, `fog_horn_db` on top
## of its bank level (each from, to). Picked at random by the audio, never the game.
@export var fog_weathers: Array[StringName] = [&"neblina"]
@export_range(0.0, 1.0) var fog_hush: float = 0.55
@export var fog_horn_id: StringName = &"fog_horn"
@export var fog_horn_first_s: Vector2 = Vector2(4.0, 12.0)
@export var fog_horn_gap_s: Vector2 = Vector2(24.0, 55.0)
@export var fog_horn_db: Vector2 = Vector2(-10.0, -3.0)

@export_group("Music")
## la-musica: the loop under the title and every menu (lobby, Ajustes, Recuerdos...); never a run's.
@export var title_music: StringName = &"music_title"
## la-musica, la-banda: each ending's own theme under the summary, by DataEnums.Ending (TODOS, LOS_QUE_LLEGAMOS,
## SOLO, DEVUELTO, EL_NINO, SE_QUEDARON); a missing one plays `lost_music`.
@export var ending_music: Array[StringName] = [&"ending_todos", &"ending_llegada", &"ending_solo", &"ending_devuelto", &"ending_nino", &"ending_quedaron"]
## la-musica: under the summary of a run that ended with no ending (everyone lost at sea).
@export var lost_music: StringName = &"ending_lost"
## la-musica: the level a Músico's song plays at for a player who hears it.
@export_range(0.0, 1.0) var song_level: float = 1.0
## la-vitrola: the level (0 to 1) from which a score asked for takes the turn of those under it (SoundData.turn).
## A radio heard from far off, under this, silences nobody.
@export_range(0.0, 1.0) var turn_level: float = 0.1

@export_group("Ambience")
## Loop levels (0 to 1, on top of each loop's bank level).
@export var sea_island: float = 0.55
@export var sea_crossing: float = 1.0
@export var wind_crossing: float = 0.6
@export var wind_squall: float = 1.0
## palmas-al-viento D7: the wind on an island while a breeze weather blows (under the crossing's).
@export var wind_breeze: float = 0.35
## la-candela-y-el-ciclon: the wind on an island at each level of the norte, from the first on.
@export var wind_norte: PackedFloat32Array = [0.2, 0.45, 0.75]
@export var night_level: float = 1.0
## el-ambiente: the day birds by day, and at dawn and dusk; the rain in a squall.
@export var birds_day_level: float = 1.0
@export var birds_edge_level: float = 0.45
@export var rain_level: float = 1.0
## lo-que-trae-la-mar: the sea lapping at the planks on a crossing by night.
@export var laps_night_level: float = 1.0

# Where each id was found.
var _places: Dictionary[StringName, int] = {}


## The entry for `id`, or null (an empty id included).
func entry(id: StringName) -> SoundData:
	if id == &"":
		return null
	# Looked up many times a frame: the place found last is looked at first, and it still has to be the one.
	var at: int = _places.get(id, -1)
	if at >= 0 and at < entries.size() and entries[at] != null and entries[at].id == id:
		return entries[at]
	for index: int in entries.size():
		if entries[index] != null and entries[index].id == id:
			_places[id] = index
			return entries[index]
	return null


func ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for sound: SoundData in entries:
		if sound != null:
			found.append(sound.id)
	return found


## What is wrong with the bank, each line naming the id: an empty or repeated id, no file, or a
## loop flag its file does not match.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	var seen: Dictionary[StringName, bool] = {}
	for i: int in entries.size():
		var sound: SoundData = entries[i]
		if sound == null:
			found.append("entry %d is empty" % i)
			continue
		if sound.id == &"":
			found.append("entry %d has no id" % i)
		elif seen.has(sound.id):
			found.append("%s is listed twice" % sound.id)
		seen[sound.id] = true
		if sound.stream == null:
			found.append("%s has no file" % sound.id)
			continue
		if sound.takes.has(null):
			found.append("%s has a take with no file" % sound.id)
		if sound.bus == SoundData.Bus.TALK and sound.takes.size() != SoundData.SYLLABLES - 1:
			found.append("%s talks, so it has a take a vowel" % sound.id)
		if sound.loop and not sound.takes.is_empty():
			found.append("%s goes round, so it has one take" % sound.id)
		if sound.loop != loops(sound.stream, sound.loop):
			found.append("%s's loop flag is %s but its file %s" % [sound.id, sound.loop, "loops" if sound.loop == false else "does not loop"])
	return found


## Whether `stream` was imported to go round: a WAV by its loop mode, the music's Ogg Vorbis (la-banda) by its
## flag. Any other kind of stream is taken at its word (`claimed`).
static func loops(stream: AudioStream, claimed: bool = false) -> bool:
	var wav := stream as AudioStreamWAV
	if wav != null:
		return wav.loop_mode != AudioStreamWAV.LOOP_DISABLED
	var ogg := stream as AudioStreamOggVorbis
	return ogg.loop if ogg != null else claimed


## la-musica: the shell's own loops (the title's and the endings'), which a run's end leaves alone.
func shell_music() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: StringName in [title_music, lost_music] + ending_music:
		if not id.is_empty() and not ids.has(id):
			ids.append(id)
	return ids


## la-musica: the theme under a summary whose run ended with `ending` (DataEnums.Ending, or a
## negative number for none).
func ending_theme(ending: int) -> StringName:
	if ending >= 0 and ending < ending_music.size() and not ending_music[ending].is_empty():
		return ending_music[ending]
	return lost_music
