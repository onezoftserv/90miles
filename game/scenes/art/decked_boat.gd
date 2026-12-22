class_name DeckedBoat
extends Sprite2D
## barcos-de-verdad (art-pass "A wrecked boat has a deck"): a boat that never sails again, drawn from its
## decor cell in two parts, side by side in its picture. The first is its hull and deck: `Deck`, flat under
## everybody's feet, so what lies on its cells lies on its boards and whoever stands there is aboard. The
## second, this sprite, is what stands on the deck (an awning, a cabin, a wreck's near ribs), upright from
## `foot_px`: it hides only who is past it, and turns see-through round them (SeeThrough). The cells are
## what they were: nothing here blocks or moves anything. Drawing only.

const DECK_NAME: StringName = &"Deck"
const PARTS: int = 2

## The picture's bottom edge under the middle of its cell, and the foot of its upper part, in px.
@export var bottom_px: int = 8
@export var foot_px: int = -28


func _ready() -> void:
	hframes = PARTS
	frame = 1
	position.y += foot_px
	var size := Vector2(texture.get_size().x / PARTS, texture.get_size().y)
	offset = Vector2(-floorf(size.x * 0.5), bottom_px - size.y - foot_px)
	var deck := Sprite2D.new()
	deck.name = DECK_NAME
	deck.texture = texture
	deck.hframes = PARTS
	deck.centered = false
	deck.offset = offset
	deck.z_index = DecorView.FLAT_Z
	add_child(deck)
	BoatAfloat.open_at_the_foot(self)
