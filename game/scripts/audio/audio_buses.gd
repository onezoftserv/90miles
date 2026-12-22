class_name AudioBuses
extends RefCounted
## The game's mix (sound-pass design D4): the Efectos, Ambiente, Música and Voces buses, all sending to Master,
## whose volume is the player's volume setting. Each of the four has a level of its own that the player
## sets (cada-cosa-a-su-volumen), and a death moment lowers them together (MixDuck); both are written
## here, so neither undoes the other. Also the size of AudioManager's voice pool (a
## service declares no constants, core-services). Made in code at start, so no editor bus layout
## file is needed.

const SFX: StringName = &"Efectos"
const AMBIENCE: StringName = &"Ambiente"
const MUSIC: StringName = &"Música"
## la-habladera: what people talk with, on a level of its own: some like the talk and not everybody does.
const TALK: StringName = &"Voces"
const MASTER: StringName = &"Master"
## patrol-sounds: the bus a one-shot heard from one side plays on. It sends to Efectos and carries one
## AudioEffectPanner, which AudioManager.play_sfx_at turns before each play.
const SFX_PAN: StringName = &"EfectosLado"
## la-habladera: the same for somebody talking on one side, under Voces, so a step does not turn a voice round.
const TALK_PAN: StringName = &"VocesLado"
const SIDES: Dictionary[StringName, StringName] = {SFX: SFX_PAN, TALK: TALK_PAN}
## One-shot voices AudioManager keeps; the oldest is reused when all are taken. los-avisos: 16, from 8: a person
## talking takes several a second, and a warning must not be cut by one.
const VOICES: int = 16
## los-avisos: the menus' own, which the solo pause does not freeze.
const UI_VOICES: int = 3
## A loop level below this counts as silent.
const SILENT: float = 0.0001
## el-ambiente: the Ambiente and Música buses (beds and music) duck under loud effects through a compressor keyed
## to Efectos: above this level an effect presses the beds down by the ratio, quickly, and lets them
## back up over the release, so a hit, a sting or the loudhailer is never covered by the sea.
const DUCK_THRESHOLD_DB: float = -22.0
const DUCK_RATIO: float = 3.0
const DUCK_ATTACK_US: float = 8000.0
const DUCK_RELEASE_MS: float = 350.0
const PLAYED: Array[StringName] = [SFX, AMBIENCE, MUSIC, TALK]

# cada-cosa-a-su-volumen: the player's level of each bus (0 to 1; one never set is at 1), and what a
# death moment takes off them all now, in dB.
static var _shares: Dictionary[StringName, float] = {}
static var _ducked_db: float = 0.0


## The player's level for `bus_name` (0 to 1), under the volume setting; 0 silences it.
static func set_share(bus_name: StringName, share: float) -> void:
	_shares[bus_name] = clampf(share, 0.0, 1.0)
	_write()


static func share(bus_name: StringName) -> float:
	return _shares.get(bus_name, 1.0)


## Lowers the four buses by `volume_db` (0 or less) under the player's levels.
static func duck_all(volume_db: float) -> void:
	_ducked_db = volume_db
	_write()


static func _write() -> void:
	ensure()
	for bus_name: StringName in PLAYED:
		var index: int = AudioServer.get_bus_index(bus_name)
		var level: float = share(bus_name)
		AudioServer.set_bus_mute(index, level < SILENT)
		AudioServer.set_bus_volume_db(index, _ducked_db + (linear_to_db(maxf(level, SILENT)) if level < 1.0 else 0.0))


## Adds the four buses under Master unless they are there already.
static func ensure() -> void:
	for bus_name: StringName in PLAYED:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		AudioServer.add_bus()
		var index: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, MASTER)
	_ensure_duck(AMBIENCE)
	_ensure_duck(MUSIC)


## el-ambiente: `bus_name`'s sidechain compressor (keyed to Efectos), added once.
static func duck(bus_name: StringName = AMBIENCE) -> AudioEffectCompressor:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0:
		return null
	for i: int in AudioServer.get_bus_effect_count(index):
		var effect := AudioServer.get_bus_effect(index, i) as AudioEffectCompressor
		if effect != null:
			return effect
	return null


static func _ensure_duck(bus_name: StringName) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0 or duck(bus_name) != null:
		return
	var compressor := AudioEffectCompressor.new()
	compressor.sidechain = SFX
	compressor.threshold = DUCK_THRESHOLD_DB
	compressor.ratio = DUCK_RATIO
	compressor.attack_us = DUCK_ATTACK_US
	compressor.release_ms = DUCK_RELEASE_MS
	AudioServer.add_bus_effect(index, compressor)


## patrol-sounds: the panner of `of`'s side bus (SIDES), adding the bus (under `of`) the first time it is asked for.
static func panner(of: StringName = SFX) -> AudioEffectPanner:
	ensure()
	var index: int = AudioServer.get_bus_index(SIDES[of])
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, SIDES[of])
		AudioServer.set_bus_send(index, of)
		AudioServer.add_bus_effect(index, AudioEffectPanner.new())
	return AudioServer.get_bus_effect(index, 0) as AudioEffectPanner


## el-monte-suena: the name of the bus the loop `id` plays on while it is heard from one side.
static func loop_pan_bus(id: StringName) -> StringName:
	return StringName("Lado_%s" % id)


## el-monte-suena: the panner of the loop `id`'s own side bus, adding the bus (under `send`, the
## loop's bank bus) the first time it is asked for. Each panned loop has its own bus, as the one-shots'
## side bus has one panner that every placed step turns: a bed must not jump with them.
static func loop_panner(id: StringName, send: StringName) -> AudioEffectPanner:
	ensure()
	var bus_name: StringName = loop_pan_bus(id)
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, send)
		AudioServer.add_bus_effect(index, AudioEffectPanner.new())
	return AudioServer.get_bus_effect(index, 0) as AudioEffectPanner


## The bus a sound of the bank plays on.
static func name_of(bus: SoundData.Bus) -> StringName:
	match bus:
		SoundData.Bus.AMBIENCE:
			return AMBIENCE
		SoundData.Bus.MUSIC:
			return MUSIC
		SoundData.Bus.TALK:
			return TALK
	return SFX
