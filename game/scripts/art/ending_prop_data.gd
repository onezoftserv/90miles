class_name EndingPropData
extends Resource
## One prop of an ending's picture (las-estampas design D5): a texture, or a region of it, standing
## with its bottom centre on `at` in the picture's px. It shows always, or only when the party landed
## in `vessel`, or only while the run flag `flag` holds. A `flat` prop lies on the ground under
## everyone (a pier, a deck); any other stands among the people, sorted by its feet. Drawing only.

## No vessel asked: the prop shows whatever the party landed in.
const ANY_VESSEL: int = -1

@export var texture: Texture2D = null
## The part of the texture drawn; an empty rect draws it whole.
@export var region: Rect2i = Rect2i()
## Where its bottom centre stands, in the picture's px (EndingArtData.VIEW).
@export var at: Vector2 = Vector2.ZERO
@export var flip_h: bool = false
## Lies on the ground under every standing thing instead of sorting among them by its feet.
@export var flat: bool = false
## The DataEnums.Vessel the party must have landed in, or ANY_VESSEL.
@export var vessel: int = ANY_VESSEL
## A run flag that must hold; empty for none.
@export var flag: StringName = &""


## Whether the prop shows for a party that landed in `landed_in` (a DataEnums.Vessel, or
## EndingScene.NO_VESSEL) under the run's `flags`.
func shows(landed_in: int, flags: Dictionary[StringName, bool]) -> bool:
	if texture == null:
		return false
	if vessel != ANY_VESSEL and vessel != landed_in:
		return false
	return flag.is_empty() or flags.get(flag, false)


## The size it is drawn at, in px.
func drawn_size() -> Vector2:
	if region.size != Vector2i.ZERO:
		return Vector2(region.size)
	return texture.get_size() if texture != null else Vector2.ZERO
