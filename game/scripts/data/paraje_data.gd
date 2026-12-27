class_name ParajeData
extends ContentData
## los-parajes: a place the dressing step lays on the empty ground of a handmade island (the
## sandbar, the coast cay) or, since parajes-del-arrecife, of a generated reef, rolled from the run
## seed (ParajeDresser): a patch of its own ground, a landmark, what it holds, who lives there and
## sometimes a changed coast. Like a DST room with its set piece, or a Brogue flavour machine.
## Files live in game/resources/parajes/; adding one is a data edit.

## otro-cartel: the dice stage of `sign_on` (IslandSeeds.rng_for, island index 0: the run's own).
const SIGN_STAGE: StringName = &"paraje_sign"

## How the paraje changes the coast beside it.
enum Coast {
	## The coast stays as it is.
	NONE,
	## A point of ground grows out into the sea from the nearest shore.
	SPIT,
	## The sea bites a small cove of shallows into the nearest shore.
	COVE,
}

@export_group("Text")
## What the place is, for the docs and the album (never a sign: the sign has its own text).
@export_multiline var description_es: String = ""
## English description.
@export_multiline var description_en: String = ""

@export_group("Where")
## The handmade layouts it may dress (ids in game/resources/islands/); empty means none.
@export var layout_ids: Array[StringName] = []
## parajes-del-arrecife: the chains whose generated islands it may dress (ids in
## game/resources/chains/; the chain names its rules in ChainData.parajes); empty means none.
@export var chain_ids: Array[StringName] = []
## Pick weight among the parajes that fit a spot.
@export var weight: float = 1.0
## una-vez-por-viaje: a place with words or a face of its own, met once a run at most: the run deals it to
## one of the stops its chain may stand at (ParajeDeck), and no other island of the chain rolls it. Off for
## ground that may be found on every cay (a thicket, dogtooth rock). Read on generated islands only.
@export var once_per_run: bool = false
## Least and most tiles (Chebyshev) from the anchor to water, after the coast change.
@export var shore_tiles: Vector2i = Vector2i(0, 99)
## Ground the anchor may stand on, after the ground is painted.
@export var anchor_terrain: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.ROCK]

@export_group("Coast")
## The coast change beside the anchor.
@export var coast: Coast = Coast.NONE
## Cells the spit adds or the cove takes (min, max).
@export var coast_cells: Vector2i = Vector2i.ZERO
## The spit's ground.
@export var coast_terrain: DataEnums.Terrain = DataEnums.Terrain.DUNE

@export_group("Ground")
## The ground painted round the anchor (its biome).
@export var ground: DataEnums.Terrain = DataEnums.Terrain.SCRUB
## Cells the ground patch takes (min, max); 0 paints nothing.
@export var ground_cells: Vector2i = Vector2i.ZERO
## The ground the patch may paint over.
@export var ground_over: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB]

@export_group("Look")
## The decor id drawn on the anchor (the skiff, the half-built raft, the lean-to); drawing only.
@export var landmark_id: StringName = &""
## Decor ids laid near the anchor, one cell each (the cold embers).
@export var marks: Array[StringName] = []
## How far from the anchor (tiles, Chebyshev) a mark may lie.
@export var marks_within_tiles: int = 2
## A decor id laid on the cells from the anchor down to the nearest water (the drag mark).
@export var trail_id: StringName = &""
## Cells round the anchor that are shaded (a roof to rest under): Chebyshev radius, -1 for none.
@export var shade_tiles: int = -1
## bajo-techo: as PoiData.inside, for a landmark that is a building (the bus stop); none for a tarp, which people
## stand behind and not inside.
@export var inside: Array[Rect2i] = []
## Tide pools laid in the shallows beside the paraje (min, max).
@export var tide_pools: Vector2i = Vector2i.ZERO

@export_group("Sign")
## How its sign is drawn (IslandSignData.look: empty for the board, radio, slogan, sticks).
@export var sign_look: StringName = &""
## The sign's line, read like any island sign; empty means no sign.
@export_multiline var sign_es: String = ""
## English line.
@export_multiline var sign_en: String = ""
## otro-cartel: what the sign says on the other islands of a run that stand this paraje (`sign_on`), so
## the second camp of the run was somebody else's. letra-fresca: and what the reader gets of them all is the one
## they have not read (Letreros), so add at the end. What the sign teaches is in every one.
@export var more_signs_es: PackedStringArray = PackedStringArray()
## English lines, one for each of the Spanish.
@export var more_signs_en: PackedStringArray = PackedStringArray()

@export_group("Contents")
## What it holds: ITEM entries laid round the anchor (count, per_cell, on_terrain, beside_terrain,
## within_tiles, apart_tiles, group, respawn, party scaling).
@export var loot: Array[SpawnEntryData] = []
## Who lives there: CREATURE entries the host stands round the anchor (count, on_terrain, within_tiles).
@export var creatures: Array[SpawnEntryData] = []


## otro-cartel: the sign's line in `locale` ("es" or "en") on island `index` of the run `run_seed`. The
## run seed rolls which of the paraje's lines comes first and each island takes the next, so two islands
## in a row never say the same (with one line, every island says it). letra-fresca: a place met once a run
## stands with its plain line, and its reader gets the others in other runs.
func sign_on(run_seed: int, index: int, locale: String) -> String:
	var lines: PackedStringArray = PackedStringArray([sign_es if locale == "es" else sign_en])
	if once_per_run:
		return lines[0]
	lines.append_array(more_signs_es if locale == "es" else more_signs_en)
	var first: int = IslandSeeds.rng_for(run_seed, 0, id, 0, SIGN_STAGE).randi_range(0, lines.size() - 1)
	return lines[(first + index) % lines.size()]


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"layout_ids": &"islands",
		&"chain_ids": &"chains",
	}
