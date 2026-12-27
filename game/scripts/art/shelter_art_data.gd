class_name ShelterArtData
extends Resource
## Which island layouts get a shelter drawn over their hut, only in
## res://assets/art/structures/shelter_art.tres (art-pass "Lean-to over the hut"; design.md D18).
## A layout it does not name keeps only its shade decal (the coast cay's watch post, until its
## building art comes). The shelter scene's origin is the hut's back edge.

const STANDARD_PATH: String = "res://assets/art/structures/shelter_art.tres"

## Shelter scene by island layout id, chain id, or el-hotel `<chain>:<variant>` (the resort's hotel).
@export var shelters: Dictionary[StringName, PackedScene] = {}
## The layouts whose shaded cells take the hut shade, darkest under the roof (art-prop-polish D5).
## The coast cay's garita keeps the post's own corner-set shade (D7), so it is not here.
@export var hut_shade: Dictionary[StringName, bool] = {}
## la-cueva-se-ve: the chains whose picture is of a cave (the reef's): it stands over the shade that the tides
## know for the cave's (TideBand.cave_cells) and over no other, or the car run aground would lie in one too.
## hueco-entre-piedras: El Loco's key too, whose cave is drawn by its own place. Everywhere else the shade over
## rock is a roof (the guard post, the village's houses, the lighthouse keeper's), and nobody there speaks of a cave.
@export var caves: Dictionary[StringName, bool] = {}

static var _standard: ShelterArtData = null


static func standard() -> ShelterArtData:
	if _standard == null:
		_standard = load(STANDARD_PATH) as ShelterArtData
	return _standard


## The shelter of the layout `layout_id`, or null for none.
func shelter_for(layout_id: StringName) -> PackedScene:
	return shelters.get(layout_id, null) as PackedScene


## el-faro: the shelter of `layout`: by its id, else by the chain it was generated from (a generated
## island's id is `<chain>_<index>`, so a chain's islands share its entry), or null for none. el-hotel
## (art-pass "A shelter drawn per chain variant"): an island that drew a chain variant looks for
## `<chain>:<variant>` first (the resort's hotel); a variant with no entry draws its chain's.
func shelter_of(layout: IslandLayoutData) -> PackedScene:
	if layout == null:
		return null
	var variant: StringName = ChainVariants.variant_id(layout)
	if not variant.is_empty():
		var own: PackedScene = shelter_for(variant_key(IslandSource.source_id(layout), variant))
		if own != null:
			return own
	var scene: PackedScene = shelter_for(layout.id)
	return scene if scene != null else shelter_for(IslandSource.source_id(layout))


## el-hotel: the entry name of `chain`'s variant `variant` (`storm_family:hotel`).
static func variant_key(chain: StringName, variant: StringName) -> StringName:
	return StringName("%s:%s" % [chain, variant])


## el-faro: whether the shaded cells of the layout named `layout_name`, generated from `chain_name`
## (its own name for a handmade one), take the hut shade. el-caserio: an island that drew variant
## `variant` reads `<chain>:<variant>` first when it has an entry (the village's houses take it, the
## bunker's post keeps its own).
func hut_shade_for(layout_name: StringName, chain_name: StringName, variant: StringName = &"") -> bool:
	if not variant.is_empty():
		var key: StringName = variant_key(chain_name, variant)
		if hut_shade.has(key):
			return hut_shade[key]
	return hut_shade.get(layout_name, false) or hut_shade.get(chain_name, false)
