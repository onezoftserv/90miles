class_name DecorLook
extends Resource
## One decor cell's look (art-prop-polish D6), an entry of DecorArtData: what a decor id draws on
## a terrain. Drawing only; nothing here touches the simulation.

## The layout decor id this look draws.
@export var decor_id: StringName = &""
## The terrain it is for (DataEnums.Terrain), or -1 for any; a look for the cell's own terrain
## wins over one for any.
@export var terrain: int = -1
## Upright pieces stand on their cell and sort with the actors (DecorView's DecorPieces); flat
## ones lie on the ground under every actor's shadow.
@export var upright: bool = false
## The piece's still frame. A look with neither texture nor frames draws nothing (a drag mark under
## water), which is not the same as having no look (the colour square).
@export var texture: Texture2D
## hay-gente: an upright piece with a life of its own (the lighthouse and its lamp): a scene whose root is
## a Sprite2D, stood where `texture` would be and told its island (`stand_on(layout)`) when it asks.
@export var scene: PackedScene
## An upright piece's animation, in place of `texture` (the stub's smoke).
@export var frames: SpriteFrames
## A flat texture under an upright piece, centred on its foot (a post's ripple in the shallows).
@export var foot: Texture2D
## Where `foot` lies from there, in pixels: a building's shadow on the ground it stands on.
@export var foot_offset: Vector2 = Vector2.ZERO
## A flat piece two cells wide: a cell whose west neighbour holds the same decor draws the
## texture's east half, any other its west half, so a run of pairs joins up (the drag mark).
@export var pair: bool = false
## Where the piece is drawn from its usual place, in pixels, inside its own cell: the embers sit on
## their cell's north edge, clear of the palm crown that hangs over its south half.
@export var offset: Vector2 = Vector2.ZERO
## ultima-vuelta: how far behind its cell's middle an upright piece is sorted, in pixels; its picture stays where it is.
## The rental shack's bench stands on the shack's own cell, and whoever works there stands before both.
@export var depth: float = 0.0
## a-la-vista: the words of the board that lies beside it are on the thing itself and in its picture (the paper on
## a refrigerator's door, a scarecrow's cardboard): no board is drawn before it, and it is read where it stands.
@export var carries_words: bool = false


## ultima-vuelta: how wide its picture is, in pixels.
func width_px() -> float:
	if frames != null:
		return frames.get_frame_texture(frames.get_animation_names()[0], 0).get_size().x
	return texture.get_size().x if texture != null else 0.0


## Whether the look draws anything at all.
func draws() -> bool:
	return texture != null or frames != null
