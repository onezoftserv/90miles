class_name IslandSignData
extends DataPart
## A glyph of a handmade island's map that stands for a sign: a wall slogan, a dead radio, two
## crossed sticks. Interacting with it opens a sign note with its line on the reader's HUD; reading changes
## nothing else. One glyph, one cell. Spanish first.

## The character in the layout's rows.
@export var glyph: String = ""
@export_multiline var text_es: String = ""
@export_multiline var text_en: String = ""
## letra-fresca: what else it says to whoever reads it in another run (Letreros), Spanish then English of each
## text, the ones above first; add at the end, since players remember a text by its place. What it teaches is in
## every one. Written once: another sign that says the same (a variant's) shares them.
@export var more_texts: PackedStringArray = PackedStringArray()
## letra-fresca: what its texts are remembered by; needed with `more_texts`, and never changed.
@export var text_id: StringName = &""
## How the sign is drawn (art-prop-polish D7): a key of StructureArtData.sign_looks (radio, sticks,
## slogan), or empty for the sign board. Drawing only.
@export var look: StringName = &""
## el-fallo (island-generation "A POI's sign"): the POI whose sign this is (the piling's board), set by the
## layout writer and kept in the island's text; empty for a layout's own sign or a dressing's.
@export var poi_id: StringName = &""


## The line in `locale` (Spanish unless it starts with "en" and an English line exists).
func text_for(locale: String = Habla.locale) -> String:
	return Habla.both(text_es, text_en, locale)
