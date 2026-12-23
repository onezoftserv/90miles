class_name ConsignaData
extends Resource
## las-consignas (island-generation "Painted slogans"): one slogan painted on a wall, embedded in
## ConsignaTable.slogans. Invented, in the formal Spanish of notices; under each a small mark
## somebody added by hand, which is what the found note's order names. Spanish first.

## The engine's script cleanup at exit needs a row script to hold itself (see creature_post_rule.gd).
const SELF: Script = ConsignaData

## Unique in the table; keys the libreta's entry.
@export var id: StringName = &""
## Its wall (los-trastos-de-la-playa): a key of StructureArtData.sign_looks. Drawing only.
@export var look: StringName = &"slogan"
## The slogan as painted, without quotes.
@export var text_es: String = ""
@export var text_en: String = ""
## The mark as the wall shows it ("un gallo") and as the note names it ("el gallo").
@export var mark_a_es: String = ""
@export var mark_a_en: String = ""
@export var mark_the_es: String = ""
@export var mark_the_en: String = ""
