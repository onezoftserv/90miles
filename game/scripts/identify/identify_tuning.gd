class_name IdentifyTuning
extends Resource
## fruta-roja: the identify game's numbers and its looks (identify_tuning.tres). What names a plant
## by sight, how much the profile may bring, and how many unknown plants grow on an island (Matas).

const PATH: String = "res://resources/identify_tuning.tres"

static var _standard: IdentifyTuning = null

@export_group("Looks")
## Every look, of every group. A fixed look (ItemData.fixed_unknown_look) is never drawn for another
## plant; each group keeps more looks than it has plants.
@export var looks: Array[PlantLook] = []

@export_group("Sight")
## A player with the right to see a plant (the Médico, a listed background, Alfredo's company) names
## one lying on the ground within this many tiles.
@export var sight_tiles: float = 3.0
## ... and one in another living player's bag within this many tiles (shown to the doctor).
@export var show_tiles: float = 2.0
## Seconds between the host's sight checks.
@export var check_s: float = 0.5

@export_group("Carry")
## The most plant ids a profile keeps and brings.
@export var max_carried: int = 32

@export_group("On the islands")
## How many unknown plants a journey island holds (inclusive range), whatever the party's size.
@export var per_island: Vector2i = Vector2i(3, 4)
## The plant that is one of them on `manzanillo_chance` of islands.
@export var manzanillo_id: StringName = &"manzanillo"
@export_range(0.0, 1.0) var manzanillo_chance: float = 0.5
## Where they grow; `fallback_terrains` when too few cells of these are free.
@export var terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB]
@export var fallback_terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH]
## Steps of walking from the first landing cell, at least.
@export var min_walk_tiles: int = 6
## Tiles between two plants, at least (Chebyshev).
@export var apart_tiles: int = 3


static func standard() -> IdentifyTuning:
	if _standard == null:
		_standard = load(PATH) as IdentifyTuning
	return _standard


## The look with `id`, or null.
func look(id: StringName) -> PlantLook:
	for found: PlantLook in looks:
		if found != null and found.id == id:
			return found
	return null


## The looks of `group`, in table order.
func looks_of(group: ItemData.IdentifyGroup) -> Array[PlantLook]:
	var found: Array[PlantLook] = []
	for candidate: PlantLook in looks:
		if candidate != null and candidate.group == group:
			found.append(candidate)
	return found
