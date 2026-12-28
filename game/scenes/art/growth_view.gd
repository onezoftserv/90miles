class_name GrowthView
extends TileMapLayer
## monte-adentro (art-pass "Trees and plants on the ground", "Nobody is lost behind a tree"): the trees,
## shrubs and low plants of the island, set from the ground's TerrainPaint (`growth`) of the TerrainView
## beside it and y-sorted with the palms, the players and what lies on the ground. Drawing only: its
## tiles have no physics, navigation or occlusion, and it changes nothing it reads.
## - A tall piece turns see-through round a body or a thing standing behind it (growth.gdshader):
##   every player, and the nearest things on the screen (creatures, people, pick-ups, structures). What
##   the game keeps from the player (a creature dug in, a cache still buried) never clears one.
##   la-hoja-se-ve: what lies in plain sight and is used where it lies clears one too (PLAIN_SIGHT), and
##   nothing grows on its very cell.
## - A cell the machete cut (TrochaKeeper) loses its piece, and so do those under a picture laid on the ground
##   after the island was drawn (LAID_GROUP), with the tall ones whose crown would hang over it.
## - la-mar-se-lo-lleva: a low piece is not drawn while the sea stands over its cell, and is again once it leaves.

## The TerrainView whose ground this grows on, a sibling.
const GROUND: NodePath = ^"../Terrain"
## As many points as the shader takes.
const POINTS: int = 16
## How often the things behind the trees are looked up, in seconds; players are followed every frame.
const LOOK_EVERY_S: float = 0.15
## How far round a point a tree turns see-through, in px: a player's figure, and a thing's.
const PLAYER_RADIUS: float = 30.0
const THING_RADIUS: float = 20.0
## con-quien-hablas: a camp's mates (BalseroMate.GROUP) are people too; named here and not by their class, as below.
const GROUPS: Array[StringName] = [Creature.GROUP, NpcBody.GROUP, &"balsero_mates", CompanionState.GROUP, Interactable.GROUP, PlayerBody.STRUCTURE_GROUP]
## los-trastos-del-monte: the group of what lies in plain sight and is used where it lies: a sign, a chest,
## a box of dominoes, a heavy find, a page. Each joins it by this name alone and nothing here names their
## classes: a tall picture stands in half the scenes, and a ring of loads can leave one of them empty.
const PLAIN_SIGHT: StringName = &"in_plain_sight"
const CREATURE_LOOK: NodePath = ^"Look"
## la-balsa-de-verdad: the sprites that lie on the ground and came after it: other balseros' raft.
const LAID_GROUP: StringName = &"laid_on_growth"
## What one of that group that is no sprite says its ground with: Array[Rect2], in the world.
const LAID_ON: StringName = &"laid_on"

## Cells whose piece was cut away this stay.
var cut_cells: Dictionary[Vector2i, bool] = {}

var _drawn: TerrainPaint = null
var _cut_count: int = 0
var _since_s: float = 0.0
# The things behind a tree at the last look, each kept by its node.
var _things: Array[Node2D] = []
# The laid sprites whose ground is already bare, by instance id.
var _bared: Dictionary[int, bool] = {}


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_follow()


func _process(delta: float) -> void:
	_follow()
	if _drawn == null or _drawn.growth.is_empty():
		return
	_since_s += delta
	if _since_s >= LOOK_EVERY_S:
		_since_s = 0.0
		_clear_cut()
		_clear_laid()
		_things = _behind_trees()
	(material as ShaderMaterial).set_shader_parameter(&"seen", seen_points())


## The points round which the trees in front are see-through now, at most POINTS of them, each (x, y,
## radius) in the world with y at the feet, the unused ones with radius 0.
func seen_points() -> PackedVector3Array:
	var found := PackedVector3Array()
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as Node2D
		if body != null and body.is_visible_in_tree() and found.size() < POINTS:
			found.append(Vector3(body.global_position.x, body.global_position.y, PLAYER_RADIUS))
	for fallen: FallenLook in FallenLook.laid():
		if fallen.is_visible_in_tree() and found.size() < POINTS:
			found.append(Vector3(fallen.global_position.x, fallen.global_position.y, THING_RADIUS))
	for thing: Node2D in _things:
		if found.size() >= POINTS:
			break
		if is_instance_valid(thing):
			found.append(Vector3(thing.global_position.x, thing.global_position.y, THING_RADIUS))
	found.resize(POINTS)
	return found


# Sets the tiles again when the ground beside it is another one; a tide keeps the same growth and only covers
# what is low.
func _follow() -> void:
	var view := get_node_or_null(GROUND) as TerrainView
	var paint: TerrainPaint = view.paint if view != null else null
	if paint == _drawn:
		return
	var same: bool = paint != null and _drawn != null and is_same(paint.growth, _drawn.growth)
	_drawn = paint
	if same:
		_cover_low()
		return
	clear()
	cut_cells.clear()
	_cut_count = 0
	_bared.clear()
	if paint == null:
		return
	for cell: Vector2i in paint.growth:
		var piece: Vector3i = paint.growth[cell]
		set_cell(cell, piece.x, Vector2i(piece.y, 0))
	_cover_low()


# la-mar-se-lo-lleva: takes the low pieces off the cells under the water and puts back those of the cells it left.
# What is higher than its cell stands out of the water, and the mangrove's own shoots live in it.
func _cover_low() -> void:
	var source: Node = get_parent()
	var built := (source.get(&"built") if source != null else null) as IslandLayout
	for cell: Vector2i in _drawn.growth:
		var piece: Vector3i = _drawn.growth[cell]
		if piece.z > 0 or cut_cells.has(cell):
			continue
		var under: bool = TerrainQuery.is_water(_drawn.grid.terrain_at(cell)) \
				and (built == null or built.terrain.terrain_at(cell) != DataEnums.Terrain.MANGROVE)
		if under == (get_cell_source_id(cell) < 0):
			continue
		if under:
			erase_cell(cell)
		else:
			set_cell(cell, piece.x, Vector2i(piece.y, 0))


# The trail's new cells lose their piece.
func _clear_cut() -> void:
	var keeper: TrochaKeeper = null
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		keeper = TrochaKeeper.of(CoopSession.of(node))
		if keeper != null:
			break
	if keeper == null or keeper.cut_cells.size() == _cut_count:
		return
	_cut_count = keeper.cut_cells.size()
	for cell: Vector2i in keeper.cut_cells:
		if not cut_cells.has(cell):
			cut_cells[cell] = true
			erase_cell(cell)


# What grows under a laid sprite goes, once for each, and the trees just in front of it.
func _clear_laid() -> void:
	for node: Node in get_tree().get_nodes_in_group(LAID_GROUP):
		if _bared.has(node.get_instance_id()):
			continue
		_bared[node.get_instance_id()] = true
		# la-cueva-se-ve: what draws itself on the ground says where (the hollow the tide opens by the cave).
		if node.has_method(LAID_ON):
			for ground: Rect2 in node.call(LAID_ON):
				_bare(ground)
		elif node is Sprite2D:
			_bare((node as Sprite2D).global_transform * (node as Sprite2D).get_rect())
	# la-hoja-se-ve: a trunk or a bush on the very cell of a page is over it, not before it: no hole shows that.
	for node: Node in get_tree().get_nodes_in_group(PLAIN_SIGHT):
		if _bared.has(node.get_instance_id()):
			continue
		_bared[node.get_instance_id()] = true
		var cell: Vector2i = local_to_map(to_local((node as Node2D).global_position))
		if _drawn.growth.has(cell):
			cut_cells[cell] = true
			erase_cell(cell)


# What grows on `ground` goes, and the tall pieces whose crown would hang over it.
func _bare(ground: Rect2) -> void:
	for cell: Vector2i in _drawn.growth:
		var foot: Vector2 = to_global(map_to_local(cell))
		var tall: bool = _drawn.growth[cell].z > 0
		var side: float = GrowthRule.COVER_SIDE * IslandLayout.TILE if tall else 0
		var rows: float = GrowthRule.COVER_ROWS * IslandLayout.TILE if tall else 0
		if ground.grow_individual(side, 0.0, side, rows).has_point(foot):
			cut_cells[cell] = true
			erase_cell(cell)


# The things on the screen with a tall piece in front of them, nearest the middle of the screen first.
func _behind_trees() -> Array[Node2D]:
	var found: Array[Node2D] = []
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
	for group: StringName in GROUPS + ([PLAIN_SIGHT] as Array[StringName]):
		for node: Node in get_tree().get_nodes_in_group(group):
			var thing: Node2D = node as Node2D if group == PLAIN_SIGHT else thing_of(node)
			if thing == null or not view.has_point(thing.global_position) or not thing.is_visible_in_tree():
				continue
			if is_covered(local_to_map(to_local(thing.global_position))) and not found.has(thing):
				found.append(thing)
	var middle: Vector2 = view.get_center()
	found.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.global_position.distance_squared_to(middle) < b.global_position.distance_squared_to(middle))
	return found.slice(0, POINTS)


## Whether a tall piece standing in front of `cell` can cover what stands on it. A crown four cells wide
## still covers half of whoever stands two cells to the side, so this looks one cell further than the
## rule that keeps the trees apart from things.
func is_covered(cell: Vector2i) -> bool:
	var side: int = GrowthRule.COVER_SIDE + 1
	for y: int in range(0, GrowthRule.COVER_ROWS + 1):
		for x: int in range(-side, side + 1):
			var at: Vector2i = cell + Vector2i(x, y)
			if _drawn.growth.get(at, Vector3i.ZERO).z > 0 and not cut_cells.has(at):
				return true
	return false


# The body or thing `node` stands for, or null for one that is not drawn or that nobody has found yet:
# of the things that can be used, only the pick-ups, and none that the sea is still drawn over. A gull up in its palm (las-matas-de-verdad) is not
# at the trunk's foot, where its position is, so it opens nothing there.
static func thing_of(node: Node) -> Node2D:
	if node is Interactable:
		var item := node.get_parent() as WorldItem
		return item if item != null and not item.under_sea else null
	if node is Creature:
		var look := node.get_node_or_null(CREATURE_LOOK) as CreatureLook
		return node as Node2D if look == null or (look.sprite.visible and not look.is_up()) else null
	return node as Node2D
