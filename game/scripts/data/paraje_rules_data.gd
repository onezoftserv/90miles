class_name ParajeRulesData
extends DataPart
## los-parajes: how a handmade island's empty ground is dressed from the run seed (ParajeDresser).
## Embedded in IslandLayoutData.parajes; a layout without it (the secret cay) is the same every run.
## parajes-del-arrecife: also embedded in ChainData.parajes, for the islands a chain generates.

## How many parajes the island gets (min, max), as many as fit. (0, 0) lays none.
@export var zones: Vector2i = Vector2i(3, 3)
## parajes-del-arrecife: when above 0, the island's land reached on foot over this many cells is
## how many parajes it gets, or one more, kept within `zones`: a bigger island gets more. 0 draws
## the count within `zones` alone.
@export var land_per_zone: int = 0
## A paraje's spot lies at least this many steps of walking from anything the layout already stands
## (a palm, a pick-up, a sign, a spawn...) and from the other parajes' spots.
@export var empty_tiles: int = 12
## Two parajes' spots lie at least this many tiles apart (straight line).
@export var apart_tiles: int = 14
## Ground within this many tiles (Chebyshev) of anything the layout stands is never repainted,
## carved or built on: the island's own places stay as drawn.
@export var keep_tiles: int = 5
## How far (tiles, Chebyshev) a paraje may move from its zone's spot to find ground that fits it.
@export var site_tiles: int = 6
## The parajes it may roll (ids in game/resources/parajes/); empty means every paraje that names
## this layout.
@export var pool: Array[StringName] = []


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"pool": &"parajes",
	}
