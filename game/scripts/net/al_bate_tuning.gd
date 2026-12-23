class_name AlBateTuning
extends Resource
## al-bate: what can be pitched and batted, how fast, how far, and what is said, as data
## (res://resources/al_bate_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/al_bate_tuning.tres"

## What works as a ball: item id to the share of the full distance it flies.
@export var balls: Dictionary[StringName, float] = {}
## What works as a bat, in the batter's hand.
@export var bats: Array[StringName] = []
## Seconds a pitch takes to reach the batter, whatever the distance.
@export var pitch_s: float
## How far from the moment it arrives a swing still counts, in seconds: right on it, well hit, or a foul.
@export var homer_s: float
@export var hit_s: float
@export var foul_s: float
@export var homer_tiles: float
@export var hit_tiles: float
@export var foul_tiles: float
## A swing at the edge of a hit sends it this far to a side; a foul goes `foul_deg` from the pitcher.
@export var pull_deg: float
@export var foul_deg: float
## A batted ball: seconds in the air for each tile, the least of them, and how high it goes.
@export var fly_s_per_tile: float
@export var fly_least_s: float
@export var hop_px: float
## Whoever stands within this of where it comes down, hands free, catches it.
@export var catch_tiles: float
@export var strikes_out: int
## Ánimo for the batter, the pitcher and who catches it, once in `animo_every_s` for each.
@export var animo: float
@export var animo_every_s: float
## How far the crack of the bat is heard, by creatures and guards.
@export var noise_tiles: float
## Spanish then English: what the batter's own screen says as the pitch comes, with the key for the %s.
@export var cue: PackedStringArray = PackedStringArray()
## Spanish and English, as many in each. The pitcher's call, the batter's on a strike, on the third, on a
## foul, on a hit and on a long one, and the call of who catches it.
@export var pitch_es: PackedStringArray = PackedStringArray()
@export var pitch_en: PackedStringArray = PackedStringArray()
@export var strike_es: PackedStringArray = PackedStringArray()
@export var strike_en: PackedStringArray = PackedStringArray()
@export var struck_out_es: PackedStringArray = PackedStringArray()
@export var struck_out_en: PackedStringArray = PackedStringArray()
@export var foul_es: PackedStringArray = PackedStringArray()
@export var foul_en: PackedStringArray = PackedStringArray()
@export var hit_es: PackedStringArray = PackedStringArray()
@export var hit_en: PackedStringArray = PackedStringArray()
@export var homer_es: PackedStringArray = PackedStringArray()
@export var homer_en: PackedStringArray = PackedStringArray()
@export var out_es: PackedStringArray = PackedStringArray()
@export var out_en: PackedStringArray = PackedStringArray()

static var _standard: AlBateTuning


static func standard() -> AlBateTuning:
	if _standard == null:
		_standard = load(PATH) as AlBateTuning
	return _standard


func fly_s(tiles: float) -> float:
	return maxf(fly_least_s, tiles * fly_s_per_tile)
