class_name PeopleSpots
extends RefCounted
## con-quien-hablas: where the people of an island stand as a player sees them: how much of each figure
## the drawings in front of it cover, pixel by pixel, and which fixed thing that answers the button, or which
## found page, is in the next cell. It reads the drawn island and none of the rules that placed anybody, so it measures the
## game before and after a rule alike. `walk` takes one lone player through every kind of island.

const TILE: int = IslandLayout.TILE
## A figure with this much of it covered is hidden: a trunk down its middle is.
const HIDDEN_SHARE: float = 0.25
## The islands of the walks: every chain of the journey at an index its stop deals it.
const WALKS: Array[Array] = [
	[&"sandbar", &"coast_cay", &"reef_traps", &"lighthouse_caridad", &"storm_family", &"final_sandbar"],
	[&"sandbar", &"coast_cay", &"mangrove_maze", &"rock_colony", &"reef_traps", &"final_sandbar"],
	[&"sandbar", &"coast_cay", &"rock_colony", &"reef_traps", &"wreck_freighter", &"final_sandbar"],
	[&"sandbar", &"coast_cay", &"reef_traps", &"mangrove_maze", &"reef_traps", &"final_sandbar"],
]


## One person, or a camp's pile, on an island.
class Spot extends RefCounted:
	var who: String = ""
	var cell: Vector2i = Vector2i.ZERO
	## The share of the figure the island's palms cover, and the share its other tall pictures do.
	var under_palms: float = 0.0
	var under_others: float = 0.0
	## The fixed things that answer the button, and the found pages, in the next cell or its own.
	var beside: PackedStringArray = PackedStringArray()

	func hidden() -> bool:
		return under_palms >= HIDDEN_SHARE

	func _to_string() -> String:
		return "%s %s palms %.2f others %.2f beside %s" % [who, cell, under_palms, under_others, ",".join(beside)]


## Walks a lone player down the journey WALKS gives run seed `run_seed` and calls `at_island` with the shell
## and the island's index on each. The dice are the game's own (the suite holds some of them off).
static func walk(rig: PeopleRig, run_seed: int, at_island: Callable) -> void:
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	NpcPlacement.unpin_all()
	var journey := (load(Journey.PATH) as JourneyData).duplicate(true) as JourneyData
	var islands: Array[StringName] = []
	islands.assign(WALKS[posmod(run_seed, WALKS.size())])
	journey.islands = islands
	journey.stops = []
	Journey.use(journey)
	var shell: GameShell = rig.shell(run_seed)
	for index: int in range(1, islands.size() + 1):
		await rig.go_to(shell, index)
		WeatherManager.stop()
		await rig.test.wait_process_frames(2)
		await at_island.call(shell, index)
	rig.test.remove_child(shell)
	shell.free()
	NetManager.leave()
	NetManager.start_solo()
	WeatherManager.sky.start_at(0.0)
	Journey.use(null)


## Everybody who stands on the island `shell` is on, their mates and their piles.
static func of(shell: GameShell) -> Array[Spot]:
	var found: Array[Spot] = []
	var palms: Array[Sprite2D] = []
	for palm: Palm in shell.island.palms:
		palms.append(palm.get_node(^"Look/Still") as Sprite2D)
	var others: Array[Sprite2D] = []
	for node: Node in shell.session.find_children(String(SeeThrough.NODE), "", true, false):
		var tall := node.get_parent() as Sprite2D
		if tall != null and not palms.has(tall) and tall.is_visible_in_tree():
			others.append(tall)
	for node: Node in shell.get_tree().get_nodes_in_group(NpcBody.GROUP):
		var body := node as NpcBody
		if body == null or not shell.is_ancestor_of(body) or body.is_queued_for_deletion():
			continue
		_add(found, shell, String(body.data.id), body.global_position, body.sprite.texture, body.sprite.offset, palms, others)
		for child: Node in body.get_children():
			var mate := child as BalseroMate
			if mate != null:
				var still: Texture2D = mate.sprite.sprite_frames.get_frame_texture(&"idle_down", 0)
				_add(found, shell, "%s/%s" % [body.data.id, mate.name], mate.global_position, still, mate.sprite.offset, palms, others)
			elif child is BalserosPile:
				_add(found, shell, "%s/pile" % body.data.id, (child as Node2D).global_position, null, Vector2.ZERO, palms, others)
	return found


static func _add(found: Array[Spot], shell: GameShell, who: String, at: Vector2, figure: Texture2D, offset: Vector2, palms: Array[Sprite2D], others: Array[Sprite2D]) -> void:
	var spot := Spot.new()
	spot.who = who
	spot.cell = CreatureNav.cell_of(at)
	spot.under_palms = covered(at, figure, offset, palms)
	spot.under_others = covered(at, figure, offset, others)
	for node: Node in shell.get_tree().get_nodes_in_group(Interactable.GROUP):
		var thing := node as Interactable
		if thing == null or not (is_fixed(thing) or is_page(thing)) or not shell.is_ancestor_of(thing):
			continue
		var gap: Vector2i = (CreatureNav.cell_of(thing.global_position) - spot.cell).abs()
		if maxi(gap.x, gap.y) <= 1:
			spot.beside.append(String(thing.prompt_id if not thing.prompt_id.is_empty() else thing.name))
	found.append(spot)


## Whether `thing` is part of the island: not a person or what they have, an animal, a player, or a find.
static func is_fixed(thing: Interactable) -> bool:
	if not thing.enabled or thing.is_queued_for_deletion() or thing is BuriedCache:
		return false
	var node: Node = thing
	while node != null and node is not CoopSession:
		if node is NpcBody or node is Creature or node is PlayerBody or node is WorldItem or node is CompanionBody or node is RouteSighting:
			return false
		node = node.get_parent()
	return true


## Whether `thing` is a page the run lays by a point of interest (FoundPages).
static func is_page(thing: Interactable) -> bool:
	var item := thing.get_parent() as WorldItem
	if item == null or item.is_queued_for_deletion():
		return false
	return FoundPageTable.standard().pages.any(func(page: FoundPage) -> bool: return page.item_id == item.item_id)


## The share of `figure` (its frame at `offset` from `at`; a heap of icons for null) that the `drawings` in
## front of it cover.
static func covered(at: Vector2, figure: Texture2D, offset: Vector2, drawings: Array[Sprite2D]) -> float:
	var body: Image = _pixels(figure)
	var size: Vector2i = body.get_size() if body != null else Vector2i(22, 18)
	var corner: Vector2 = at + (offset if body != null else Vector2(-11.0, -14.0))
	var front: Array[Sprite2D] = []
	for drawing: Sprite2D in drawings:
		var rect := Rect2(drawing.global_position + _corner(drawing), drawing.get_rect().size)
		if drawing.global_position.y > at.y and rect.intersects(Rect2(corner, size)):
			front.append(drawing)
	if front.is_empty():
		return 0.0
	var all: int = 0
	var under: int = 0
	for y: int in size.y:
		for x: int in size.x:
			if body != null and body.get_pixel(x, y).a == 0.0:
				continue
			all += 1
			for drawing: Sprite2D in front:
				var pixel := Vector2i((corner + Vector2(x, y) - drawing.global_position - _corner(drawing)).floor())
				var picture: Image = _pixels(drawing.texture)
				if Rect2i(Vector2i.ZERO, picture.get_size()).has_point(pixel) and picture.get_pixelv(pixel).a > 0.0:
					under += 1
					break
	return float(under) / maxf(all, 1.0)


static func _corner(drawing: Sprite2D) -> Vector2:
	return drawing.offset - (drawing.get_rect().size / 2.0 if drawing.centered else Vector2.ZERO)


static var _images: Dictionary[Texture2D, Image] = {}


static func _pixels(texture: Texture2D) -> Image:
	if texture == null:
		return null
	if not _images.has(texture):
		_images[texture] = texture.get_image()
	return _images[texture]
