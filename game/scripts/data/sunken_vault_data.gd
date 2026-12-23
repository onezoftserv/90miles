class_name SunkenVaultData
extends DataPart
## los-yates (island-generation "The six yachts"): a one-room vault under water (PoiData.sunken_vault):
## a sunk yacht whose hatch a diver forces. The island's sunken vaults are one set, kept by one keeper
## (SunkenVaults): the party opens `picks` of them, any players' dives together, and the rest are lost.
## What each holds is here and is seen from outside (`peek`, and the look drawn while it is shut), so
## the choice is made knowing. Borrowed (design.md "Reference games"): Brogue CE's item library.

## How many of the island's sunken vaults the party may open. The same on every vault of an island.
@export var picks: int = 3
## Seconds one dive must spend within `reach_tiles` of the hull to force the hatch; coming up first
## leaves it shut, and the next dive starts from nothing.
@export var dive_s: float = 3.0
## How near (tiles, from the POI's anchor) a dive works at the hatch: from the middle of a hull five to six tiles
## long almost to its ends (yates-de-verdad).
@export var reach_tiles: float = 2.5
## What is inside, ITEM rows with one count each: into the diver's bag, and what does not fit floats up
## beside the hull.
@export var contents: Array[SpawnEntryData] = []

@export_group("Words")
## The name on the stern, as the opened line says it.
@export var name_es: String = ""
@export var name_en: String = ""
## What is seen of it from outside while it is shut, read once a stay by each player who comes near.
@export var peek_es: String = ""
@export var peek_en: String = ""

@export_group("Look")
## The sheet the hull is drawn from, its frames in a row, and the frame shut, opened and buried.
@export var sheet: Texture2D = null
@export var shut_frame: int = 0
@export var opened_frame: int = 0
@export var buried_frame: int = 0


## The name on the stern in `locale` (the Spanish one where the English is empty).
func stern(locale: String) -> String:
	return name_en if locale.begins_with("en") and not name_en.is_empty() else name_es
