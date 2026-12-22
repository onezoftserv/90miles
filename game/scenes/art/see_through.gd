class_name SeeThrough
extends Node
## a-la-medida (art-pass "Nobody is lost behind a building"): a tall picture (its parent, a sprite that
## stands on its origin) turns see-through round every player and every creature, person and pick-up
## that stands behind it, as the trees do (GrowthView, whose list of what this peer may see it shares).
## Buildings, palms and masts are as tall as they are beside a person, so they hide more ground than
## they stand on. Drawing only: it reads places and changes nothing.

const SHADER: Shader = preload("res://scenes/art/see_through.gdshader")
const NODE: StringName = &"SeeThrough"
## A picture lower than this hides no more than a head: it needs none.
const TALL_PX: float = 40.0
## How far past the picture's sides and top a figure still reaches under it, in px.
const REACH: float = 12.0

# What could stand behind something, found once for every tall picture and kept for a moment.
static var _things: Array[Node2D] = []
static var _looked_at_ms: int = -1

var _sprite: Node2D = null
var _clear: bool = true


## Makes `sprite` (a Sprite2D or an AnimatedSprite2D) see-through when it is tall enough to hide
## somebody, and returns the node that does it, or null for a low picture.
static func over(sprite: Node2D) -> SeeThrough:
	if sprite == null or rect_of(sprite).size.y < TALL_PX or sprite.has_node(NodePath(NODE)):
		return null
	var node := SeeThrough.new()
	node.name = NODE
	sprite.add_child(node)
	return node


## The picture's rect round its origin, whichever kind of sprite it is.
static func rect_of(sprite: Node2D) -> Rect2:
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
	var look := ShaderMaterial.new()
	look.shader = SHADER
	_sprite.material = look


func _process(_delta: float) -> void:
	if not _sprite.is_visible_in_tree():
		return
	var points: PackedVector3Array = points_behind()
	if points.is_empty() and _clear:
		return
	_clear = points.is_empty()
	points.resize(GrowthView.POINTS)
	var look := _sprite.material as ShaderMaterial
	look.set_shader_parameter(&"foot", _sprite.global_position.y)
	look.set_shader_parameter(&"seen", points)


## Who and what stands behind the picture now, each (x, y, radius) in the world with y at the feet.
func points_behind() -> PackedVector3Array:
	var found := PackedVector3Array()
	var hides: Rect2 = rect_of(_sprite).grow(REACH)
	hides.position += _sprite.global_position
	hides.end.y = _sprite.global_position.y
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as Node2D
		if body != null and hides.has_point(body.global_position) and body.is_visible_in_tree() and found.size() < GrowthView.POINTS:
			found.append(Vector3(body.global_position.x, body.global_position.y, GrowthView.PLAYER_RADIUS))
	for thing: Variant in _everything(get_tree()):
		if found.size() >= GrowthView.POINTS:
			break
		if is_instance_valid(thing) and hides.has_point((thing as Node2D).global_position) and (thing as Node2D).is_visible_in_tree():
			found.append(Vector3((thing as Node2D).global_position.x, (thing as Node2D).global_position.y, GrowthView.THING_RADIUS))
	return found


# Every creature, person and pick-up this peer may see, looked up a few times a second for all.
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
	return _things
