class_name CarriedLook
extends Node2D
## bicho-que-se-ve-venir (art-pass "A theft is seen"): what a creature has stolen, on every peer (its parent's synced
## `haul`): it comes flying from the hands of whoever it took it from (ThiefFly) and is then on the thief, where its
## art entry says, wherever its look is drawn: over a crab's claws, in a rat's mouth, in a gull's beak. What it took
## off the ground is on it at once. When it is killed FallenLook keeps it until the blow is seen to land. Drawing
## only.

const NODE_NAME: StringName = &"Carried"
## It sorts this far south, or north, of the look: before the body or behind it.
const SORT_PX: float = 1.0

## The thing drawn, "" for none.
var shown: StringName = &""
var sprite: Sprite2D = Sprite2D.new()

var _seen: int = -1
var _fly: ThiefFly = null
# The rows of the icon under its middle that have something drawn on them, and as many over it.
var _foot_px: float = 0.0


func _init() -> void:
	name = NODE_NAME
	# After the look (1), which says where the body is drawn in this frame.
	process_priority = 2
	add_child(sprite)
	visible = false


func _process(_delta: float) -> void:
	step()


# cada-golpe-a-su-tiempo: one that steals beside its nest is home on the next tick, and can be gone before this peer has
# drawn a frame of the theft (a long frame, a guest who hears of both at once).
func _exit_tree() -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.slain or _seen < 0 or creature.haul_count == _seen or creature.haul_from == 0:
		return
	_dress(creature.haul)
	_seen = creature.haul_count
	_fly_off(creature, true)


## Draws what the creature carries now.
func step() -> void:
	var creature := get_parent() as Creature
	if creature == null:
		return
	if creature.haul != shown:
		_dress(creature.haul)
	if creature.haul_count != _seen:
		# One that carried something before this peer saw it: nobody saw that theft.
		if _seen >= 0 and creature.haul_from != 0:
			_fly_off(creature, false)
		_seen = creature.haul_count
	visible = false
	if sprite.texture == null:
		return
	var look := creature.get_node_or_null(^"Look") as CreatureLook
	var entry: CreatureArtEntry = look.art.entry(creature.data.id) if look != null and look.art != null else null
	if entry == null or not look.visible or not look.sprite.visible or entry.carry_px == Vector2.ZERO:
		return
	_place(look, entry)
	# In the frame the flight ends it is already on the thief, or that frame would show it nowhere.
	visible = not is_instance_valid(_fly) or _fly.is_queued_for_deletion()


## The middle of what it carries, where it is or will be drawn (global pixels).
func middle() -> Vector2:
	var creature := get_parent() as Creature
	var look := creature.get_node_or_null(^"Look") as CreatureLook
	var entry: CreatureArtEntry = look.art.entry(creature.data.id) if look != null and look.art != null else null
	if entry == null or entry.carry_px == Vector2.ZERO or not look.sprite.visible:
		return creature.global_position + CreatureLook.offset_of(creature) - Vector2(0.0, entry.head_px / 2.0 if entry != null else 0.0)
	_place(look, entry)
	return global_position + sprite.position


func _dress(id: StringName) -> void:
	shown = id
	var item := GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() and GameState.content != null else null
	# fruta-roja: an unknown plant is carried off as its run's look.
	sprite.texture = PlantLooks.shown_icon(item, self) if item != null else null
	if sprite.texture != null:
		_foot_px = float(sprite.texture.get_image().get_used_rect().end.y) - sprite.texture.get_size().y / 2.0


# At the look's own spot, before it or behind it, the thing's foot where the entry says.
func _place(look: CreatureLook, entry: CreatureArtEntry) -> void:
	var animation: String = String(look.sprite.animation)
	var size: Vector2 = look.sprite.sprite_frames.get_frame_texture(look.sprite.animation, 0).get_size()
	var at: Vector2 = entry.carry_fly_px if entry.carry_fly_px != Vector2.ZERO and look.drawn_lift() > 0.0 else entry.carry_px
	var up: bool = animation.ends_with("_" + String(CreatureAnim.UP))
	if up or animation.ends_with("_" + String(CreatureAnim.DOWN)):
		at.x = 0.0
	elif look.sprite.flip_h:
		at.x = -at.x
	var sort_px: float = SORT_PX if entry.carry_front and not up else -SORT_PX
	position = look.position + Vector2(0.0, sort_px)
	sprite.position = (look.sprite.position + Vector2(0.0, size.y / 2.0) + at - Vector2(0.0, _foot_px + sort_px)).round()


# `leaves`: the creature is leaving the tree, which takes in nobody meanwhile.
func _fly_off(creature: Creature, leaves: bool) -> void:
	var session := CoopSession.of(creature)
	var body: PlayerBody = session.body(creature.haul_from) if session != null else null
	if body == null or sprite.texture == null or not creature.is_visible_in_tree():
		return
	_fly = ThiefFly.off(body, creature, sprite.texture)
	if leaves:
		_send_after.call_deferred(session.get_instance_id(), _fly)
	else:
		session.add_child(_fly)


static func _send_after(session_id: int, fly: ThiefFly) -> void:
	var session := instance_from_id(session_id) as Node
	if session == null or not session.is_inside_tree() or session.is_queued_for_deletion():
		fly.free()
		return
	session.add_child(fly)
