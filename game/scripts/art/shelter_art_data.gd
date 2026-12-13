class_name ShelterArtData
extends Resource
## Which island layouts get a shelter drawn over their hut, only in
## res://assets/art/structures/shelter_art.tres (art-pass "Lean-to over the hut"; design.md D18).
## A layout it does not name keeps only its shade decal (the coast cay's watch post, until its
## building art comes). The shelter scene's origin is the hut's back edge.

const STANDARD_PATH: String = "res://assets/art/structures/shelter_art.tres"

## Shelter scene by island layout id.
@export var shelters: Dictionary[StringName, PackedScene] = {}
## The layouts whose shaded cells take the hut shade, darkest under the roof (art-prop-polish D5).
## The coast cay's garita keeps the post's own corner-set shade (D7), so it is not here.
@export var hut_shade: Dictionary[StringName, bool] = {}


static func standard() -> ShelterArtData:
	return load(STANDARD_PATH) as ShelterArtData


## The shelter of the layout `layout_id`, or null for none.
func shelter_for(layout_id: StringName) -> PackedScene:
	return shelters.get(layout_id, null) as PackedScene


## el-faro: the shelter of `layout`: by its id, else by the chain it was generated from (a generated
## island's id is `<chain>_<index>`, so a chain's islands share its entry), or null for none.
func shelter_of(layout: IslandLayoutData) -> PackedScene:
	if layout == null:
		return null
	var scene: PackedScene = shelter_for(layout.id)
	return scene if scene != null else shelter_for(IslandSource.source_id(layout))


## el-faro: whether the shaded cells of the layout named `layout_name`, generated from `chain_name`
## (its own name for a handmade one), take the hut shade.
func hut_shade_for(layout_name: StringName, chain_name: StringName) -> bool:
	return hut_shade.get(layout_name, false) or hut_shade.get(chain_name, false)
