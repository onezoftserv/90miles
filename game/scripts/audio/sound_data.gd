class_name SoundData
extends Resource
## One sound of the sound bank (sound-pass design D3): the file the game plays for one id and how.
## Content data: replacing a file or retuning a level edits only the bank.

## Efectos carries every cue and the patrol motor (a warning); Ambiente the sea, wind and night beds;
## Música the scores, the songs and the radios (cada-cosa-a-su-volumen); Voces what people talk with (la-habladera).
enum Bus {
	SFX,
	AMBIENCE,
	MUSIC,
	TALK,
}

## la-habladera: the files of a voice (a sound on Voces): its a, and a take each for e, i, o and u.
const SYLLABLES: int = 5

## What callers ask for: AudioManager.play_sfx(id) or set_loop_level(id, level).
@export var id: StringName = &""
## sin-esperar-la-orquesta: the file it plays, by name and not as a resource: the bank opens in no time, and each
## file is read behind the title (SoundWarmer) or at the latest as it is first asked for. A path and not a uid: the
## tools that set the levels read these names in the bank's text.
@export_file_path("*.wav", "*.ogg") var file: String = ""
## las-tomas: other takes of the same sound, for a one-shot heard over and over (a step, a knock): each play is
## one of them or `file`, never the one just heard. Empty for a sound that is a signal, which is always itself;
## que-la-musica-respire: but the guards' loudhailer talks, and does not say the same twice running.
## la-habladera: a `habla_*` voice's takes are its syllables e, i, o and u (`file` is its a), asked for by number.
@export_file_path("*.wav", "*.ogg") var take_files: PackedStringArray = []
@export var bus: Bus = Bus.SFX
## The level at which it plays, before the volume setting and any loop level or db offset.
@export_range(-60.0, 0.0, 0.5) var volume_db: float = 0.0
## Loops are set to a level and keep playing; the rest play once per request.
@export var loop: bool = false
## Each play's pitch is 1 ± a random fraction up to this (SPD's hit-sound spread).
@export_range(0.0, 0.5, 0.01) var pitch_spread: float = 0.0
## Requests for this id closer together than this play once.
@export var min_interval_s: float = 0.0
## Loops: seconds to move from silence to full or back.
@export var fade_s: float = 1.0
## True for a file made by tools/audio/sfx.py; false for an approved recording (owner Q2 B), whose
## author, licence and source its folder's License.txt carries.
@export var generated: bool = true
## sonidos-por-escrito: what is heard, as the HUD writes it for a player who asked for it ("" for a sound
## that tells nothing the screen does not already say: a hand's own work, a menu, a bed, a score). It
## names the sound, not who made it: several creatures share one. At most WrittenSounds.GLYPHS letters.
@export var caption_es: String = ""
@export var caption_en: String = ""
## el-rayo-ya-cayo: how long those words stay written, seconds; 0 as long as any (WrittenSounds.SHOW_S). For a warning
## whose danger comes sooner than that: written on beside the thunder, it would tell of another.
@export_range(0.0, 5.0, 0.1) var caption_s: float = 0.0
## el-mando-tiembla: how a gamepad in hand shakes with it: its light motor (x) and its heavy one (y), 0 to
## 1, for `rumble_s` seconds. Nothing for a sound that does not happen to the player.
@export var rumble: Vector2 = Vector2.ZERO
@export_range(0.0, 1.0, 0.05) var rumble_s: float = 0.0
## la-vitrola: whose turn it is when two scores are asked for at once: only the highest plays, and the others
## wait where they were (AudioManager). 0 takes no part: every sound that is not a run's music.
@export_range(0, 9) var turn: int = 0
## a-tono: a short tune written in C, played as many semitones off as the score under it asks for (its `key_step`),
## so that it is in its key. False for what must always be the same note: a horn, a bell, an alarm.
@export var in_c: bool = false
## a-tono: a score: how far a tune in C is moved while this one is heard. Worked out of the score by music.key_step
## (tools/audio), which a test holds to the bank.
@export_range(-3, 3) var key_step: int = 0
## que-la-musica-respire: a loop that has faded out waits this many seconds where it was, and asked for again goes on
## from there; 0 for one that starts from its first bar each time, as every loop whose length somebody counts must.
@export var keeps_place_s: float = 0.0

# What was read, by number: 0 is `file` and the rest `take_files`. A take that has not been asked for is missing.
var _read: Dictionary[int, AudioStream] = {}

## The sound of `file`, read now if nobody asked for it before. Checks may put one here that is in no file.
var stream: AudioStream:
	get:
		return take(0)
	set(value):
		_read[0] = value

## The sounds of `take_files`, all of them read (for checks: to play one, ask for `take`).
var takes: Array[AudioStream]:
	get:
		var found: Array[AudioStream] = []
		for number: int in range(1, take_count() + 1):
			found.append(take(number))
		return found
	set(value):
		take_files = PackedStringArray()
		for number: int in value.size():
			take_files.append(value[number].resource_path if value[number] != null else "")
			_read[number + 1] = value[number]


## How many takes there are beside `file`. Reads nothing.
func take_count() -> int:
	return take_files.size()


## Whether there is anything to play at all. Reads nothing.
func has_file() -> bool:
	return not file.is_empty() or _read.get(0) != null


## Take `number` (0 for `file`), read now if it was not yet. Null for one that is not there.
func take(number: int) -> AudioStream:
	if _read.has(number):
		return _read[number]
	var path: String = path_of(number)
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	_read[number] = ResourceLoader.load(path) as AudioStream
	return _read[number]


## Take `number`'s file, "" for none.
func path_of(number: int) -> String:
	if number == 0:
		return file
	return take_files[number - 1] if number > 0 and number <= take_files.size() else ""


## Whether take `number` is in memory.
func is_read(number: int) -> bool:
	return _read.has(number)


## `read` is take `number`, read by somebody else (SoundWarmer).
func keep(number: int, read: AudioStream) -> void:
	if read != null and not _read.has(number):
		_read[number] = read


## la-musica-cuando-toca: lets go of what was read of `file`; whoever asks for it next has it read again. What a check put
## here is in no file, and stays.
func forget() -> void:
	if not file.is_empty():
		_read.erase(0)
