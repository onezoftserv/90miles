class_name DropShadow
extends Sprite2D
## A soft dark ellipse at an actor's feet (art-pass "Drop shadows"; design.md D15, K6, K25): a
## child of the actor's look at relative z -1, so it lies over every ground layer and under every
## actor. Drawing only (`art_view`). The look picks the size and places it.

enum Size {
	## MetroCity's 12x7 ellipse: players.
	LARGE,
	## 8x4: pick-ups.
	MEDIUM,
	## 6x3: the smallest things.
	SMALL,
	## 23x5: what lies low and flat (it was a lying body's until tendio-en-la-arena).
	LYING,
	## 84x22: a raft, or its half-built site, resting on the sand (art-terrain-polish D3).
	WIDE,
	## 64x12, 86x14 and 132x16: a shack or a tower, a house, the hotel (a-la-medida).
	SHACK,
	HOUSE,
	HOTEL,
	## 30x11: the foot of the manchineel, the one tree that is a creature (las-matas-de-verdad D6).
	TREE,
	## 29x7: whoever lies along the ground, showing all along their near side (tendio-en-la-arena).
	BODY,
}

## The ellipse of each Size, in the enum's order (set in shadow.tscn).
@export var textures: Array[Texture2D] = []
@export var size: Size = Size.LARGE:
	set(value):
		size = value
		_show_size()


func _ready() -> void:
	_show_size()


func _show_size() -> void:
	if size < textures.size():
		texture = textures[size]
