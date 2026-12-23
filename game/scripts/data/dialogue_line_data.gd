class_name DialogueLineData
extends DataPart
## One handwritten line, embedded in DialogueStateData.lines: speaker, es/en with soft variants,
## an emotion from the same set as the AI JSON, or a slot marker that expands to NPC ending
## lines. See CLAUDE.md dialogue, GAME_DESIGN 15, endings-progression.

## Stable key; the voice clip path follows from it.
@export var id: StringName = &""
## NPC id, player or narrator; empty means the file's owner. Not a content reference.
@export var speaker_id: StringName = &""
## Spanish line.
@export_multiline var text_es: String = ""
## English line, keeping slang.
@export_multiline var text_en: String = ""
## Spanish line used when profanity is soft; empty means already clean.
@export var text_es_soft: String = ""
## English soft version; empty means already clean.
@export var text_en_soft: String = ""
## Same set as the AI {speaker, text, emotion}; picks the portrait and grunt.
@export var emotion: DataEnums.Emotion = DataEnums.Emotion.NEUTRAL
## If set, the line expands to the lines of every NPC whose ending_roles match this ending and slot.
@export var slot: StringName = &""
## The line plays only when all hold.
@export var conditions: Array[ConditionData] = []


## las-malas-palabras: the line in `locale` ("en" falls back to Spanish when the English is empty),
## its clean variant when this install asked for soft speech (Habla.soft) or `soft` is true. mijo-y-mija: as it
## is said to or about a woman (`her`) or a man: this install's own player unless told.
func text_in(locale: String = Habla.locale, soft: bool = false, her: bool = Habla.woman) -> String:
	return Habla.said(raw_in(locale, soft), her)


## mijo-y-mija: the same with its marks as they are written, for a text that is read later.
func raw_in(locale: String, soft: bool = false) -> String:
	var english: bool = locale.begins_with("en") and not text_en.is_empty()
	var normal: String = text_en if english else text_es
	var clean: String = text_en_soft if english else text_es_soft
	return clean if (soft or Habla.soft) and not clean.is_empty() else normal
