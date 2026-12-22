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
@export var stream: AudioStream = null
## las-tomas: other takes of the same sound, for a one-shot heard over and over (a step, a knock): each play is
## one of them or `stream`, never the one just heard. Empty for a sound that is a signal, which is always itself.
## la-habladera: a `habla_*` voice's takes are its syllables e, i, o and u (`stream` is its a), asked for by number.
@export var takes: Array[AudioStream] = []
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
## el-mando-tiembla: how a gamepad in hand shakes with it: its light motor (x) and its heavy one (y), 0 to
## 1, for `rumble_s` seconds. Nothing for a sound that does not happen to the player.
@export var rumble: Vector2 = Vector2.ZERO
@export_range(0.0, 1.0, 0.05) var rumble_s: float = 0.0
## la-vitrola: whose turn it is when two scores are asked for at once: only the highest plays, and the others
## wait where they were (AudioManager). 0 takes no part: every sound that is not a run's music.
@export_range(0, 9) var turn: int = 0
