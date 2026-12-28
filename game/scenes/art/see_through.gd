class_name SeeThrough
extends Node
## a-la-medida (art-pass "Nobody is lost behind a building"): a tall picture (its parent, a sprite that
## stands on its origin) turns see-through round every player and every creature, person and pick-up
## that stands behind it, as the trees do (GrowthView, whose list of what this peer may see it shares).
## Buildings, palms and masts are as tall as they are beside a person, so they hide more ground than
## they stand on. los-trastos-del-monte: a sign, a chest and a heavy find behind one show through it as
## well, and so does what lies beside its foot on the same row, or nobody would know there is anything to
## read or to take. Drawing only: it reads places and changes nothing.

const SHADER: Shader = preload("res://scenes/art/see_through.gdshader")
const NODE: StringName = &"SeeThrough"
## los-trastos-del-monte: what lies in plain sight and is used where it lies; the trees open for it too.
const PLAIN_SIGHT: StringName = GrowthView.PLAIN_SIGHT
## A picture lower than this hides no more than a head: it needs none.
const TALL_PX: float = 40.0
## los-trastos-del-monte: one lower than that, but not than this, still hides what lies on the ground.
const LOW_PX: float = 24.0
## How far past the picture's sides and top a figure still reaches under it, in px.
const REACH: float = 12.0
## los-trastos-del-monte: a thing on the picture's own row counts as behind it, unless it is nearer its
## middle than BESIDE (that one is part of the picture) or nearer its side (that one stands clear of it).
## Any other lies this far behind the picture's foot, as the shader's BEHIND has it for the trees.
const BESIDE: float = 8.0
const BEHIND_PX: float = 7.0
## en-la-misma-fila: a boat people walk under opens from a pixel before its foot: who stands on its very row, as
## everybody does who came ashore there, is drawn under it as often as over it.
const NOTHING_UNDER: float = -1.0
## computadora-humilde: a picture this far off the screen, in px, looks for nobody behind it.
const NEAR_VIEW: float = 48.0
## los-trastos-del-monte: the hole round what lies on the ground is the find's own shape and this much more
## on every side, or a place with its finds about it would be all holes. A find's frame leaves a pixel
## round what it draws, so one is clear and the hole's edge is the next.
const FIND_ROOM: float = 1.0
## Where a thing that draws itself without a sprite shows, round its origin, when it does not say (PICTURE).
const FIND_PICTURE := Rect2(-8.0, -14.0, 16.0, 16.0)
## What a node that draws itself (a shrine, a well, a chest) says its picture's rect round its origin with.
const PICTURE: StringName = &"picture_rect"

# What could stand behind something, found once for every tall picture and kept for a moment.
static var _things: Array[Node2D] = []
static var _looked_at_ms: int = -1

## How far under the sprite's own origin the picture stands, in px: 0 for one that stands on it.
var foot_px: float = 0.0
## How far behind the foot somebody is before the picture opens: none, for past its foot it is already drawn over them.
## lo-que-quedaba-suelto: it was BEHIND_PX, and whoever stopped on the doorstep of the first hut was gone. Nothing solid
## lies under a boat, a dock or a deck's cabin, so people swim and walk right up to its foot, and it opens on its row too
## (NOTHING_UNDER).
var behind_px: float = 0.0
var _sprite: Node2D = null
var _clear: bool = true
# A low picture: it opens round what lies on the ground, never round who stands.
var _low: bool = false
# lo-que-el-ciclon-se-lleva: how far over its top it still hides somebody, and how far behind its foot a find is before
# it opens for it.
var _over_top: float = REACH
var _find_px: float = BEHIND_PX


## Makes `sprite` (a Sprite2D, an AnimatedSprite2D or a node with a PICTURE of its own) see-through when it is tall enough to hide
## somebody, and returns the node that does it, or null for a low picture.
static func over(sprite: Node2D) -> SeeThrough:
	if sprite == null or rect_of(sprite).size.y < TALL_PX or sprite.has_node(NodePath(NODE)):
		return null
	return _on(sprite, false)


## The same for a low picture that stands (a ridge, a table): see-through round what lies on the ground
## behind it, and null for a tall one (`over`) or one too low to hide a find.
static func over_finds(sprite: Node2D) -> SeeThrough:
	if sprite == null or sprite.has_node(NodePath(NODE)):
		return null
	var tall: float = rect_of(sprite).size.y
	return _on(sprite, true) if tall >= LOW_PX and tall < TALL_PX else null


## lo-que-el-ciclon-se-lleva: a sign, whatever its height: a board on a post hid the fire and the fish right behind it. It
## opens round whoever and whatever is behind where it is sorted, `back_px` from its foot (StructureLook.depth), a
## fire at the first pixel, for a board is as thin as a thing on the ground. It is clear of whoever stands past its top.
static func over_board(sprite: Node2D, back_px: float) -> void:
	if sprite == null or sprite.has_node(NodePath(NODE)):
		return
	var node: SeeThrough = _on(sprite, false)
	node.foot_px = -back_px
	node._find_px = 0.0
	node._over_top = 0.0


## Has `sprite`, which already turns see-through, open for whoever is anywhere past its foot, or on its row.
static func nothing_under(sprite: Node2D) -> void:
	var through := sprite.get_node_or_null(NodePath(NODE)) as SeeThrough
	if through != null:
		through.behind_px = NOTHING_UNDER


static func _on(sprite: Node2D, low: bool) -> SeeThrough:
	var node := SeeThrough.new()
	node.name = NODE
	node._low = low
	sprite.add_child(node)
	return node


## The picture's rect round its origin, whichever kind of sprite it is, or a node that draws its own.
static func rect_of(sprite: Node2D) -> Rect2:
	if sprite.has_method(PICTURE):
		return sprite.call(PICTURE)
	if sprite is Sprite2D:
		return (sprite as Sprite2D).get_rect()
	var moving := sprite as AnimatedSprite2D
	if moving == null or moving.sprite_frames == null or moving.sprite_frames.get_frame_count(moving.animation) == 0:
		return Rect2()
	var size: Vector2 = moving.sprite_frames.get_frame_texture(moving.animation, 0).get_size()
	return Rect2(moving.offset - (size / 2.0 if moving.centered else Vector2.ZERO), size)


func _ready() -> void:
	_sprite = get_parent() as Node2D
	# barcos-de-verdad: a boat brings its own look, which reads the same points and cuts it at the water.
	if _sprite.material is ShaderMaterial:
		return
	_wear()


func _wear() -> void:
	var look := ShaderMaterial.new()
	look.shader = SHADER
	_sprite.material = look


func _process(_delta: float) -> void:
	if _sprite.is_visible_in_tree() and _is_near_view():
		look_behind()


## Opens the picture round whoever and whatever is behind it now, and closes it when nothing is.
func look_behind() -> void:
	var points: PackedVector3Array = points_behind()
	var finds: PackedVector4Array = finds_behind()
	if points.is_empty() and finds.is_empty() and _clear:
		return
	_clear = points.is_empty() and finds.is_empty()
	points.resize(GrowthView.POINTS)
	finds.resize(GrowthView.POINTS)
	# A look that takes its material off (a boat come ashore) gets this one back.
	if _sprite.material == null:
		_wear()
	var look := _sprite.material as ShaderMaterial
	# The shader takes BEHIND_PX off for every picture: this one's own distance is put in its foot.
	look.set_shader_parameter(&"foot", _sprite.global_position.y + foot_px + BEHIND_PX - behind_px)
	look.set_shader_parameter(&"seen", points)
	look.set_shader_parameter(&"finds", finds)


# computadora-humilde: whether the picture is on the screen, or could be by the time this frame is drawn (the
# camera may move after this).
func _is_near_view() -> bool:
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * _sprite.get_viewport_rect()
	return view.grow(NEAR_VIEW).intersects(Rect2(_sprite.global_position + rect_of(_sprite).position, rect_of(_sprite).size))


## Who stands behind the picture now, each (x, y, radius) in the world with y at the feet.
func points_behind() -> PackedVector3Array:
	var found := PackedVector3Array()
	if _low:
		return found
	var hides: Rect2 = _hides()
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as Node2D
		if body != null and hides.has_point(body.global_position) and body.is_visible_in_tree() and found.size() < GrowthView.POINTS and not body.is_in_group(BoatAfloat.RIDES):
			found.append(Vector3(body.global_position.x, body.global_position.y, GrowthView.PLAYER_RADIUS))
	for fallen: FallenLook in FallenLook.laid():
		if hides.has_point(fallen.global_position) and fallen.is_visible_in_tree() and found.size() < GrowthView.POINTS:
			found.append(Vector3(fallen.global_position.x, fallen.global_position.y, GrowthView.THING_RADIUS))
	for thing: Variant in _everything(get_tree()):
		if found.size() >= GrowthView.POINTS:
			break
		if not is_instance_valid(thing):
			continue
		# Where it is first: hardly anything is behind this one picture.
		var at: Vector2 = (thing as Node2D).global_position
		if not hides.has_point(at) or lies(thing as Node2D) or not (thing as Node2D).is_visible_in_tree() or (thing as Node2D).is_in_group(BoatAfloat.RIDES):
			continue
		# en-la-misma-fila: the smugglers beside the boat that is theirs.
		if not (thing as Node2D).is_ancestor_of(_sprite):
			found.append(Vector3(at.x, at.y, GrowthView.THING_RADIUS))
	return found


## los-trastos-del-monte: the hole round each thing that lies on the ground behind the picture now: its
## left, top, right and bottom in the world, in whole pixels.
func finds_behind() -> PackedVector4Array:
	var found := PackedVector4Array()
	var hides: Rect2 = _hides()
	var foot: float = _sprite.global_position.y + foot_px
	for thing: Variant in _everything(get_tree()):
		if found.size() >= GrowthView.POINTS:
			break
		if not is_instance_valid(thing):
			continue
		var at: Vector2 = (thing as Node2D).global_position
		var aside: float = absf(at.x - _sprite.global_position.x)
		if behind_px < 0.0:
			if not hides.has_point(at):
				continue
		elif is_equal_approx(at.y, foot):
			if aside <= BESIDE or aside >= hides.size.x / 2.0 - REACH - BESIDE:
				continue
		elif not hides.has_point(at) or at.y + _find_px >= foot:
			continue
		if not lies(thing as Node2D) or not (thing as Node2D).is_visible_in_tree():
			continue
		# What is concealed gives nothing away.
		var item := thing as WorldItem
		if item != null and item.concealed and not item.revealed:
			continue
		var hole: Rect2 = picture_of(thing as Node2D).grow(FIND_ROOM)
		found.append(Vector4(roundf(hole.position.x), roundf(hole.position.y), roundf(hole.end.x), roundf(hole.end.y)))
	return found


## Whether `thing` lies on the ground to be taken or read.
static func lies(thing: Node2D) -> bool:
	return thing is WorldItem or thing.is_in_group(PLAIN_SIGHT)


## Where the picture of a thing on the ground is, in the world: its biggest sprite's place.
static func picture_of(thing: Node2D) -> Rect2:
	if thing.has_method(PICTURE):
		var own: Rect2 = thing.call(PICTURE)
		if own.has_area():
			return Rect2(thing.global_position + own.position, own.size)
	var picture := Rect2(thing.global_position + FIND_PICTURE.position, FIND_PICTURE.size)
	var most: float = 0.0
	for node: Node in thing.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.texture != null and sprite.is_visible_in_tree() and sprite.get_rect().get_area() > most:
			most = sprite.get_rect().get_area()
			picture = Rect2(sprite.global_position + sprite.get_rect().position, sprite.get_rect().size)
	return picture


# The ground the picture can hide, in the world.
func _hides() -> Rect2:
	var hides: Rect2 = rect_of(_sprite).grow_individual(REACH, _over_top, REACH, REACH)
	hides.position += _sprite.global_position
	hides.end.y = _sprite.global_position.y + foot_px + maxf(-behind_px, 0.0)
	return hides


# Every creature, person, pick-up, sign, chest and heavy find this peer may see, looked up a few times a
# second for all.
static func _everything(tree: SceneTree) -> Array[Node2D]:
	var now: int = Time.get_ticks_msec()
	if _looked_at_ms >= 0 and now >= _looked_at_ms and now - _looked_at_ms < int(GrowthView.LOOK_EVERY_S * 1000.0):
		return _things
	_looked_at_ms = now
	_things = []
	for group: StringName in GrowthView.GROUPS:
		for node: Node in tree.get_nodes_in_group(group):
			var thing: Node2D = GrowthView.thing_of(node)
			if thing != null:
				_things.append(thing)
	for node: Node in tree.get_nodes_in_group(PLAIN_SIGHT):
		_things.append(node as Node2D)
	return _things
