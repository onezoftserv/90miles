class_name SaborTuning
extends Resource
## sabor: the numbers of the Músico's Sabor meter and his songs, in
## game/resources/sabor_tuning.tres. The script has no numbers of its own.

const PATH: String = "res://resources/sabor_tuning.tres"

## A background with this skill carries the meter (the Músico's Ánimo skill).
@export var skill: DataEnums.Skill = DataEnums.Skill.NONE
## The meter's top.
@export var max_value: float = 0.0
## Tiles round the Músico within which a teammate's work fills the meter.
@export var work_radius_tiles: float = 0.0
## Sabor a second for each teammate working in reach (the bench, a build site, a mend, a paddle).
@export var fill_per_s: float = 0.0
## Sabor a second for the Músico's own work: slower, and all a lone Músico has.
@export var own_fill_per_s: float = 0.0
## Seconds with nobody working before the meter starts to fall, and what it loses a second then.
@export var idle_grace_s: float = 0.0
@export var decay_per_s: float = 0.0
## The noise sources (EffectData.ref_id of a NOISE effect) that are an instrument: the maracas.
@export var instrument_sources: Array[StringName] = []
## los-recuerdos-que-faltan: the items that are a tape (their noise's source is their own id), each with the
## song it plays whoever holds it, for no Sabor, once a day for each holder (the casete's son).
@export var tape_songs: Dictionary[StringName, StringName] = {}
## Seconds between two messages of the meter to the other peers, and the change that sends one.
@export var sync_s: float = 0.0
@export var sync_step: float = 0.0
## Seconds the Músico's call stays over him as a song starts, and its width before it wraps.
@export var call_show_s: float = 0.0
@export var call_wrap_px: float = 0.0
## The songs, lowest threshold first.
@export var songs: Array[SaborSong] = []

@export_group("Mark")
## The Músico's own mark under his feet (drawn on his peer only): one pip per song.
@export var pip_px: float = 0.0
@export var pip_gap_px: float = 0.0
@export var mark_drop_px: float = 0.0
@export var pip_empty: Color = Color.BLACK
@export var pip_open: Color = Color.WHITE
@export var pip_playing: Color = Color.WHITE
@export var pip_outline: Color = Color.BLACK

static var _standard: SaborTuning = null


## The game's numbers, loaded on first use.
static func standard() -> SaborTuning:
	if _standard == null:
		_standard = load(PATH) as SaborTuning
	return _standard


func song(id: StringName) -> SaborSong:
	for row: SaborSong in songs:
		if row != null and row.id == id:
			return row
	return null


## The best song `value` opens (the highest threshold it reaches), or null below the first.
func song_for(value: float) -> SaborSong:
	var best: SaborSong = null
	for row: SaborSong in songs:
		if row != null and value + 0.0001 >= row.threshold and (best == null or row.threshold > best.threshold):
			best = row
	return best


## How many songs `value` opens.
func tier(value: float) -> int:
	var open: int = 0
	for row: SaborSong in songs:
		if row != null and value + 0.0001 >= row.threshold:
			open += 1
	return open


## What is wrong with the numbers; empty when they are sound.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if skill == DataEnums.Skill.NONE:
		found.append("no skill carries the meter")
	if max_value <= 0.0 or fill_per_s <= 0.0 or own_fill_per_s <= 0.0:
		found.append("the meter cannot fill")
	if own_fill_per_s > fill_per_s:
		found.append("a Músico's own work fills faster than a teammate's")
	if songs.is_empty():
		found.append("no songs")
	var last: float = 0.0
	var ids: Dictionary[StringName, bool] = {}
	for source: StringName in tape_songs:
		if song(tape_songs[source]) == null or instrument_sources.has(source):
			found.append("%s: a tape with no song, or an instrument too" % source)
	for row: SaborSong in songs:
		if row == null or row.id.is_empty() or ids.has(row.id):
			found.append("a song has no id of its own")
			continue
		ids[row.id] = true
		if row.threshold <= last or row.threshold > max_value:
			found.append("%s: thresholds must rise and fit the meter" % row.id)
		last = row.threshold
		if row.duration_s <= 0.0 or row.radius_tiles <= 0.0 or row.work_factor < 1.0:
			found.append("%s: no length, no reach or a song that slows work" % row.id)
		for text: String in [row.name_es, row.name_en, row.call_es, row.call_en]:
			if text.is_empty():
				found.append("%s: a text is missing" % row.id)
	return found
