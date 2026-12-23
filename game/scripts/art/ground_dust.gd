class_name GroundDust
extends RefCounted
## las-manos-en-la-obra D10: what each kind of ground gives up when it is run on, landed on or opened: the
## lit and the shaded colour of its dust, from the master palette. Ground that raises none (rock, coral, the
## decks, water) has no colours. Drawing only.

const SAND: PackedColorArray = [Color("ffedde"), Color("c08a5a")]
const TILLED: PackedColorArray = [Color("d9a066"), Color("8f563b")]
const LITTER: PackedColorArray = [Color("8f974a"), Color("524b24")]
const PEBBLES: PackedColorArray = [Color("cbdbfc"), Color("847e87")]
const OF: Dictionary[DataEnums.Terrain, PackedColorArray] = {
	DataEnums.Terrain.BEACH: SAND,
	DataEnums.Terrain.DUNE: SAND,
	DataEnums.Terrain.SCRUB: LITTER,
	DataEnums.Terrain.HAMMOCK: LITTER,
	DataEnums.Terrain.CASUARINA: TILLED,
	DataEnums.Terrain.SHINGLE: PEBBLES,
}


## The lit and the shaded colour of `ground`'s dust; empty when it raises none.
static func colours(ground: DataEnums.Terrain) -> PackedColorArray:
	return OF.get(ground, PackedColorArray())


## Whether a foot leaves its print on `ground`.
static func keeps_prints(ground: DataEnums.Terrain) -> bool:
	return ground == DataEnums.Terrain.BEACH or ground == DataEnums.Terrain.DUNE
