class_name Postales
extends Resource
## las-postales: a postcard of each cay, for "Lo visto", saved as res://resources/postales.tres and taken in the
## game itself by tests/manual/capture_postales.tscn: one pixel of the picture is one of the world, in the master
## palette. It is a resource of its own, not part of VitrinaArt, so that the pictures are in memory only while the
## Recuerdos page is open. A new cay is a line in the capture's SHOTS and its picture here; one with none yet keeps
## its small scene. Drawing only.

const STANDARD_PATH: String = "res://resources/postales.tres"
const PICTURE: Vector2 = Vector2(282.0, 126.0)

## A cay's id (VitrinaArt.cay_id: "reef_traps", "reef_traps.hoyo") and its postcard.
@export var cays: Dictionary[StringName, Texture2D] = {}


## The postcard of `sight`, or null.
func of_sight(sight: Sight) -> Texture2D:
	return cays.get(VitrinaArt.cay_id(sight)) if sight.family >= 0 else null


func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	for id: StringName in cays:
		if cays[id] == null or cays[id].get_size() != PICTURE:
			found.append("the postcard of %s is not %d x %d" % [id, int(PICTURE.x), int(PICTURE.y)])
	return found
