class_name InlandPiecesTuning
extends Resource
## la-que-no-salio: the numbers of the things left far inland on the middle islands, in
## game/resources/inland_pieces_tuning.tres. A new one is a set piece and its id in `pieces`.

const PATH: String = "res://resources/inland_pieces_tuning.tres"

@export_group("Which")
## The set pieces dealt, one an island, each once a run until all have come.
@export var pieces: Array[StringName] = []
## The islands of the journey (1-based, both included) that hold one, and the chains whose islands keep
## a cell free for it.
@export var islands: Vector2i = Vector2i.ZERO
@export var chain_ids: Array[StringName] = []
@export_group("Where")
## The ground one stands on.
@export var ground: Array[DataEnums.Terrain] = []
## The cells of that ground one needs, from its own: `room` where the island has it (the raft is drawn seven
## tiles wide and stands behind its cell), else `small_room` (a mangrove's dry patches), where none of the
## `wide` pieces can stand.
@export var room: Rect2i = Rect2i()
@export var small_room: Rect2i = Rect2i()
@export var wide: Array[StringName] = []
## The walk to it from the landing, as shares of the walk to the island's farthest ground (least, most),
## and in tiles whatever the island's size.
@export var walk_share: Vector2 = Vector2.ZERO
@export var walk_tiles: Vector2i = Vector2i.ZERO
## Tiles (Chebyshev) it stands clear of the island's places, of its creatures' posts, and of everything else.
@export var place_tiles: int = 0
@export var post_tiles: int = 0
@export var clear_tiles: int = 0
## And from a boat whose keeper bites, out of its boss bar's reach: RouteData id to tiles.
@export var kept_routes: Dictionary[StringName, int] = {}
@export_group("The rag")
## The rag on a pole at the view's edge: gone once this peer's player has stood this near with it in view.
@export var seen_tiles: float = 0.0
## Seconds an island stands before the player remarks on it, and the seconds the remark shows.
@export var line_delay_s: float = 0.0
@export var line_s: float = 0.0
## The rag's box on the view's edge, how long one wave of it takes, and its colors.
@export var size_px: Vector2 = Vector2.ZERO
@export var wave_s: float = 1.0
@export var rag_color: Color = Color.WHITE
@export var fold_color: Color = Color.WHITE
@export var pole_color: Color = Color.WHITE
@export var outline_color: Color = Color.WHITE

static var _standard: InlandPiecesTuning = null


static func standard() -> InlandPiecesTuning:
	if _standard == null:
		_standard = load(PATH) as InlandPiecesTuning
	return _standard
