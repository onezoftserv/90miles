class_name StructureArtData
extends Resource
## The structures' art and their numbers, only in res://assets/art/structures/structure_art.tres
## (art-pass "Palms", "Camp structures", "Raft site and raft"; design.md D18). Every frame stands
## bottom-centre on its structure's origin (StructureArt.frame_offset); StructureArt picks the frame.

const STANDARD_PATH: String = "res://assets/art/structures/structure_art.tres"

## The palm, three people tall (80x88, las-matas-de-verdad), its trunk base at the bottom-centre. It
## is palm look 0.
@export var palm: Texture2D
## The other palm looks (art-prop-polish D4, owner QP1 (a)), lit from the upper left like `palm`:
## look i is palm_looks[i - 1]. Each has the same frame and the same trunk base; its trunk leans its
## own way, so its crown is `palm_crowns[i]` from look 0's.
@export var palm_looks: Array[Texture2D] = []
## las-matas-de-verdad: how far each look's crown is from look 0's (zero for look 0). The overlays and
## the perched gull move by it.
@export var palm_crowns: Array[Vector2] = []
## Overlays on look 0's frame for 1, 2 and 3 coconuts, in that order.
@export var coconut_overlays: Array[Texture2D] = []
## la-tierra-viva: the middle of the coconut each overlay adds, from look 0's trunk base: where it
## falls from.
@export var coconut_points: PackedVector2Array = PackedVector2Array()
## The gull nest overlay, on look 0's frame.
@export var nest: Texture2D
## Where a perched gull stands on look 0, from the trunk base: in the nest.
@export var nest_point: Vector2
## FIRE_LIT (a 4-frame flicker) and FIRE_OUT (embers).
@export var fire: SpriteFrames
## CATCHER_POOLS.
@export var rain_catcher: SpriteFrames
## RAFT_WHOLE, RAFT_WORN and RAFT_BREAKING, 96x64 each, the 64x32 deck in the middle (DeckArt).
@export var raft: SpriteFrames
## The almendrón between its drums on the crossing, seen from behind (la-balsa-de-verdad): the raft's three
## states, 96x80 each, the 64x32 deck in the middle. car.png is the same car from the side, ashore.
@export var car: SpriteFrames
## One rider's board on the crossing (vessel-car-board): the raft's three frames, 40x48, nose north, the
## hull in the middle and the sail out to the east.
@export var board: SpriteFrames
## The fishing boat's open deck on the crossing (route sightings art pass): the raft's three frames,
## 96x80, bow north, the way it sails (la-balsa-de-verdad).
@export var boat: SpriteFrames
## deriva-a-la-vista: a route's own deck on the crossing, by route id, over its vessel's (the mended
## launch of wreck_repair over the fishing boat's deck): the raft's three frames, 96x80, bow north.
@export var route_decks: Dictionary[StringName, SpriteFrames] = {}
## La Vieja's back on the crossing: the raft's three frames, 128x112, head north; worn and breaking
## are her tiring (lower in the water, scratched, then cracked and barnacled).
@export var turtle: SpriteFrames
## el-cajon: the cajón's LOCKER_EMPTY, LOCKER_STOCKED and LOCKER_FULL, 24x24.
@export var raft_locker: SpriteFrames
## el-cajon: the fogón's FIRE_LIT (a 3-frame flicker) and FIRE_OUT, 16x16.
@export var raft_stove: SpriteFrames
## lo-que-se-prende: the spit over a fire with something on it, 38x23, and the net over a creature that is
## caught, for a small one and for one a body long.
@export var spit: Texture2D
@export var net: Texture2D
@export var net_wide: Texture2D
## One-frame structures by kind: the workbench, the stake marker and the sign post; el-nido adds the
## turtle nest, whose sheet holds its two frames (the mound, the dug pit) that TurtleNest cuts itself.
@export var stills: Dictionary[StringName, Texture2D] = {}
## A sign's look by IslandSignData.look (art-prop-polish D7): the radio, the crossed sticks, the slogan
## fragment. A sign with no look, or one this does not name, draws the sign board of `stills`.
@export var sign_looks: Dictionary[StringName, Texture2D] = {}
## A build site's stages (SITE_MARKED, SITE_MATERIALS, SITE_HALF_BUILT) by recipe id; any other
## site is the stake marker.
@export var site_frames: Dictionary[StringName, SpriteFrames] = {}
## ultima-vuelta: the raft drawn in the sand inside its site's line, and the sheet of what is put in it, a
## row of frames of `site_piece_size` (RaftPieces).
@export var site_plan: Texture2D
@export var site_pieces: Texture2D
@export var site_piece_size: Vector2i
## Where each piece of an item lies, the middle of its frame, from the top left of the site's frame: the
## first one put in at the first place. tools/art/rafts.py draws the plan at the same places.
@export var site_places: Dictionary[StringName, PackedVector2Array] = {}
## The first frame of each item in `site_pieces`, and how many it has: its pieces take them in turn.
@export var site_piece_frames: Dictionary[StringName, Vector2i] = {}
## The drop shadow of each kind: a DropShadow.Size, or -1 for none.
@export var shadows: Dictionary[StringName, int] = {}
## Where each kind's shadow is centred, from its origin.
@export var shadow_offsets: Dictionary[StringName, Vector2] = {}
## A frame's own shadow, a DropShadow.Size or -1, before its kind's (art-terrain-polish D3): the raft
## site casts the WIDE one from its half-built stage on, and none while marked or holding materials.
@export var frame_shadows: Dictionary[StringName, int] = {}
## How far a kind's frame and shadow lean toward land from its origin (art-terrain-polish D3): x
## toward the land side StructureArt.land_side picks, mirrored for east; y as it is. The raft and
## its site lean so the hull rests on the sand instead of hanging over the shallows. Drawing only:
## the structure, its interactable and its prompt stay on the origin, and the crossing deck never
## reads this.
@export var look_offsets: Dictionary[StringName, Vector2] = {}
## la-balsa-de-verdad: the kinds that lie under everybody's feet: a deck is walked on, so whoever is on it
## or beside it is drawn over it, never behind it, and so is what lies on it.
@export var underfoot: Array[StringName] = []
## la-marca: the tide mark's staff, 20x32, notched at the turn (TideKeeper draws its waterline over it).
@export var tide_mark: Texture2D
## la-marca: the cave's low-tide chamber, dry on the first row and flooded on the second. el-farallon: 16
## columns by the sides on which the chamber goes on (TideKeeper.chamber_sides), so it has one rim.
@export var tide_chamber: Texture2D

static var _standard: StructureArtData = null


static func standard() -> StructureArtData:
	if _standard == null:
		_standard = load(STANDARD_PATH) as StructureArtData
	return _standard


## How many palm looks there are: `palm` and the redrawn ones.
func palm_look_count() -> int:
	return 1 + palm_looks.size()


## The frame of palm look `look`; `palm` for a look the table does not hold.
func palm_texture(look: int) -> Texture2D:
	if look >= 1 and look <= palm_looks.size():
		return palm_looks[look - 1]
	return palm


## How far the crown of palm look `look` is from look 0's; zero for a look the table does not hold.
func palm_crown(look: int) -> Vector2:
	return palm_crowns[look] if look >= 0 and look < palm_crowns.size() else Vector2.ZERO


## Where a gull perches on palm look `look` standing upright, from the trunk base.
func perch_point(look: int) -> Vector2:
	return nest_point + palm_crown(look)


## The one-frame sprite of `kind`, or null when the kind draws nothing of its own.
func still_for(kind: StringName) -> Texture2D:
	return stills.get(kind, null) as Texture2D


## The texture of a sign with `look`: its look, or the sign board.
func sign_texture(look: StringName) -> Texture2D:
	var texture: Texture2D = sign_looks.get(look, null) as Texture2D
	return texture if texture != null else still_for(StructureArt.KIND_SIGN)


## How far `kind` leans toward land on `side` (-1 west, 1 east, 0 none); zero for a kind that does
## not lean.
func look_offset(kind: StringName, side: int) -> Vector2:
	if side == 0:
		return Vector2.ZERO
	var lean: Vector2 = look_offsets.get(kind, Vector2.ZERO)
	return Vector2(lean.x * side, lean.y)


## The shadow of `kind` showing `frame`: the frame's own, else the kind's; -1 for none.
func shadow_for(kind: StringName, frame: StringName) -> int:
	return frame_shadows.get(frame, shadows.get(kind, -1))


## The deck a crossing of `route` draws: the route's own (deriva-a-la-vista: the mended launch), else its
## vessel's.
func deck_frames(route: RouteData) -> SpriteFrames:
	if route == null:
		return null
	if route_decks.has(route.id):
		return route_decks[route.id]
	match route.vessel:
		DataEnums.Vessel.CAR:
			return car
		DataEnums.Vessel.BOAT:
			return boat
		DataEnums.Vessel.TURTLE:
			return turtle
	return raft


## The stages of the site of `recipe_id`, or null for a stake marker.
func site_frames_for(recipe_id: StringName) -> SpriteFrames:
	return site_frames.get(recipe_id, null) as SpriteFrames
