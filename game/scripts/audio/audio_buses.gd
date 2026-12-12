class_name AudioBuses
extends RefCounted
## The game's mix (sound-pass design D4): the Efectos and Ambiente buses, both sending to Master,
## whose volume is the player's volume setting, and the size of AudioManager's voice pool (a
## service declares no constants, core-services). Made in code at start, so no editor bus layout
## file is needed.

const SFX: StringName = &"Efectos"
const AMBIENCE: StringName = &"Ambiente"
const MASTER: StringName = &"Master"
## patrol-sounds: the bus a one-shot heard from one side plays on. It sends to Efectos and carries one
## AudioEffectPanner, which AudioManager.play_sfx_at turns before each play.
const SFX_PAN: StringName = &"EfectosLado"
## One-shot voices AudioManager keeps; the oldest is reused when all are taken.
const VOICES: int = 8
## A loop level below this counts as silent.
const SILENT: float = 0.0001
## el-ambiente: the Ambiente bus (beds and music) ducks under loud effects through a compressor keyed
## to Efectos: above this level an effect presses the beds down by the ratio, quickly, and lets them
## back up over the release, so a hit, a sting or the loudhailer is never covered by the sea.
const DUCK_THRESHOLD_DB: float = -22.0
const DUCK_RATIO: float = 3.0
const DUCK_ATTACK_US: float = 8000.0
const DUCK_RELEASE_MS: float = 350.0


## Adds the two buses under Master unless they are there already.
static func ensure() -> void:
	for bus_name: StringName in [SFX, AMBIENCE]:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		AudioServer.add_bus()
		var index: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, MASTER)
	_ensure_duck()


## el-ambiente: the Ambiente bus's sidechain compressor (keyed to Efectos), added once.
static func duck() -> AudioEffectCompressor:
	var index: int = AudioServer.get_bus_index(AMBIENCE)
	if index < 0:
		return null
	for i: int in AudioServer.get_bus_effect_count(index):
		var effect := AudioServer.get_bus_effect(index, i) as AudioEffectCompressor
		if effect != null:
			return effect
	return null


static func _ensure_duck() -> void:
	var index: int = AudioServer.get_bus_index(AMBIENCE)
	if index < 0 or duck() != null:
		return
	var compressor := AudioEffectCompressor.new()
	compressor.sidechain = SFX
	compressor.threshold = DUCK_THRESHOLD_DB
	compressor.ratio = DUCK_RATIO
	compressor.attack_us = DUCK_ATTACK_US
	compressor.release_ms = DUCK_RELEASE_MS
	AudioServer.add_bus_effect(index, compressor)


## patrol-sounds: the side bus's panner, adding the bus (under Efectos) the first time it is asked for.
static func panner() -> AudioEffectPanner:
	ensure()
	var index: int = AudioServer.get_bus_index(SFX_PAN)
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, SFX_PAN)
		AudioServer.set_bus_send(index, SFX)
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
	return AMBIENCE if bus == SoundData.Bus.AMBIENCE else SFX
