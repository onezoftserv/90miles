class_name BackgroundData
extends ContentData
## A player class picked at run start: starting items, own skills, perks and passive modifiers.
## Files live in game/resources/backgrounds/. Sources: GAME_DESIGN §10 and §14.
## Relations other content reads stay on the acting side (CreatureCounterData, ItemData,
## EffectData conditions, NpcData.background_trust_mult), not here.

## Character-select text.
@export_multiline var description_es: String = ""
## English character-select text.
@export_multiline var description_en: String = ""
## Skill line, e.g. 'Pesca: capturas más rápidas, lee la marea'.
@export var skill_summary_es: String = ""
## English skill line, e.g. 'Fishing: faster catches, reads the tide'.
@export var skill_summary_en: String = ""
## algo-que-querer: what the run summary says of it to a player who has landed and never with this one.
@export_multiline var dare_es: String = ""
## The same in English.
@export_multiline var dare_en: String = ""

## The place it comes from (cada-oficio-su-lugar): the 112x64 picture beside its words, painted by
## tools/art/oficios.py, where the player's own figure stands. Without one the window shows no picture.
@export var portrait: Texture2D = null
## Its 16x16 icon in the list and on the buttons that name it: a tool of the trade.
@export var icon: Texture2D = null
## 32×32 frames if the look differs from the default (asset).
@export var sprite_frames: SpriteFrames = null

## Own skills, capped at skill_cap; the others cap at 3 (global rule). Ex-militar has two.
@export var skills: Array[DataEnums.Skill] = []
## Level cap for the own skills.
@export var skill_cap: int = 5
## Own skill level before carry-over (TBD).
@export var starting_skill_level: int = 0
## Item id -> count at run start: the background's kit (oficio-cierto). The host hands it once, as
## the run sets the background (Oficio.set_background); what does not fit is not handed.
@export var starting_items: Dictionary[StringName, int] = {}
## Yes/no abilities. A keepsake can grant one too.
@export var perks: Array[DataEnums.Perk] = []
## Passive bonuses (build ×2, catch interval 10 s, healing, text finding, noise, melee). The manía
## (recetas-de-oficio) may be one: BUILD_SPEED or REPAIR_SPEED MULTIPLY below 1 slows this
## background's bench and building work, or its raft mends (Oficio.work_factor).
@export var modifiers: Array[ModifierData] = []

@export_group("Manía")
## The background's one mild drawback, said on the oficio screen (recetas-de-oficio).
@export var mania_es: String = ""
## English manía line.
@export var mania_en: String = ""
## Meter -> extra points that meter loses per real minute while the player is on an island and
## standing (the other shape of a manía; Oficio.tick applies it on the host).
@export var meter_drain_per_min: Dictionary[DataEnums.Meter, float] = {}
## oficio-cierto: a meter manía that pays only away from the water: while a water cell lies within
## this many tiles of the player (their own cell included), `meter_drain_per_min` takes nothing.
## 0: wherever they stand on the island.
@export var drain_away_from_water_tiles: int = 0

@export_group("Unlock and voice")
## el-recomendado: the oficio screen offers this background only once a run of this install has
## landed (the profile's `won`). The host does not check it: the profile is the player's own.
@export var needs_win: bool = false
## el-recomendado: the dialogue file whose states replace this background's spoken lines: the
## meter-voice keys ("thirst_50") and `quick_chat` (eight lines, in wheel order). Empty: the
## common lines.
@export var voice_dialogue_id: StringName = &""


## The manía line in `locale` (Spanish unless it starts with "en" and an English line exists).
func mania_for(locale: String = Habla.locale) -> String:
	if locale.begins_with("en") and not mania_en.is_empty():
		return mania_en
	return mania_es


## The product of this background's MULTIPLY modifiers of `stat`, 1 with none.
func factor(stat: ModifierData.Stat) -> float:
	var product: float = 1.0
	for modifier: ModifierData in modifiers:
		if modifier != null and modifier.stat == stat and modifier.op == ModifierData.Op.MULTIPLY:
			product *= modifier.value
	return product


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"starting_items": &"items",
		&"voice_dialogue_id": &"dialogue",
	}
