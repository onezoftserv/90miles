class_name SetPieceLook
extends Node
## la-balsa-en-la-sala (design D11, art-pass "The living-room raft's house"): how a set piece shows on
## the building drawn over its site's cell. Its `textures`, by state (`&""` while the piece is open,
## else the id of the choice that closed it), are set on that building's sprite; a state with none
## gives the building back its own picture. Drawing only: nothing here changes the game, and with no
## building (open ground, a test with no island) it shows nothing.

## State -> the building's picture in that state.
@export var textures: Dictionary[StringName, Texture2D] = {}

## The building's sprite the pictures go on, or null.
var sprite: Sprite2D = null
## The building's own picture, given back for a state with none.
var own_texture: Texture2D = null
## The state shown now.
var state: StringName = &""


## Every peer: the building drawn over the site, or null.
func bind(over: Node2D) -> void:
	sprite = over as Sprite2D
	own_texture = sprite.texture if sprite != null else null


## Every peer: the piece's state is `now`.
func show_state(now: StringName) -> void:
	state = now
	if sprite == null or not is_instance_valid(sprite):
		return
	sprite.texture = texture_for(now)


## The building's picture for state `now`.
func texture_for(now: StringName) -> Texture2D:
	return textures.get(now, own_texture) as Texture2D
