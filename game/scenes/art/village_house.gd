class_name VillageHouse
extends Sprite2D
## las-cosas-del-caserio (art-pass "No two houses alike"): one of several houses drawn from one scene:
## which picture it wears follows its place among them, so every peer sees the same street. Drawing
## only.

## The pictures by place, north to south; past the last they start again.
@export var coats: Array[Texture2D] = []


## The island that stands it (SandbarIsland): it is the `place`-th building, from 0.
func take_place(place: int) -> void:
	if not coats.is_empty():
		texture = coats[posmod(place, coats.size())]
