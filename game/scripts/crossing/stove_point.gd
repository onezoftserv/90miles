class_name StovePoint
extends Interactable
## fogon-a-bordo: the tin stove on a fitted raft's deck at sea. A rider aboard holds interact on it to
## eat a portion from the pot ("Comer"); it yields to an open leak within reach. It only reports the
## hold; the host's CrossingStove decides. It also draws the stove as this peer has it (drawing
## only): the fogón's own frames, lit or cold, and the pot on it with its broth.

const PROMPT_ID: StringName = &"fogon_eat"
## lo-que-se-prende: the pot is the one that hangs over a fire ashore, `empty` or `broth_1` to `broth_3`,
## its foot this far above the stove's.
const POT: SpriteFrames = preload("res://assets/art/structures/caldero_frames.tres")
const POT_FOOT_PX: float = -9.0
## Under the riders, over the deck (as the stern line).
const LOOK_Z: int = -18

var crossing: Crossing = null
var stove: CrossingStove = null
var _sprite: AnimatedSprite2D = null
var _drawn: Array = []


func _init() -> void:
	prompt_id = PROMPT_ID
	z_index = LOOK_Z


func _ready() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# The pot this node draws stands on the stove, so the stove is drawn first.
	_sprite.show_behind_parent = true
	add_child(_sprite)


func _process(_delta: float) -> void:
	var shown: bool = stove != null and stove.aboard and is_instance_valid(crossing) and crossing.integrity.intact()
	_show_stove(shown)
	# la-balsa-se-mece: it stands on planks that ride.
	var ride: Vector2 = CrossingRide.at(crossing, global_position) if shown else Vector2.ZERO
	_sprite.position = ride
	var now: Array = [shown, ride, stove.mounted if stove != null else false, stove.ids.size() if stove != null else 0, stove.portions if stove != null else 0]
	if now != _drawn:
		_drawn = now
		queue_redraw()


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or stove == null:
		return false
	return stove.can_eat(crossing, by) and not stove.leak_in_reach(crossing, by)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


## The dish a portion is: the one waiting, else the one the stew would cook into.
func prompt_target(_by: Node, locale: String) -> String:
	if stove == null:
		return ""
	var id: StringName = stove.dish if stove.portions > 0 else stove.table.dish_for(stove.ids, stove.spoiled, _item)
	var item := _item(id)
	return item.get_display_name(locale) if item != null else ""


func _show_stove(shown: bool) -> void:
	if _sprite == null:
		return
	var frames: SpriteFrames = StructureArtData.standard().raft_stove
	var animation: StringName = StructureArt.stove_frame(stove != null and stove.lit)
	_sprite.visible = shown and frames != null and frames.has_animation(animation)
	if not _sprite.visible:
		return
	if _sprite.sprite_frames != frames:
		_sprite.sprite_frames = frames
	if _sprite.animation != animation or not _sprite.is_playing():
		_sprite.play(animation)
	_sprite.centered = false
	_sprite.offset = StructureArt.frame_offset(frames.get_frame_texture(animation, 0).get_size())


func _draw() -> void:
	if _drawn.is_empty() or not _drawn[0] or stove == null or not (stove.mounted or stove.portions > 0):
		return
	PropLook.draw(self, POT, pot_look(), POT_FOOT_PX, _drawn[1])


## The pot's look for what is in it.
func pot_look() -> StringName:
	var count: int = stove.ids.size() + stove.portions if stove != null else 0
	return &"empty" if count <= 0 else StringName("broth_%d" % mini(count, 3))


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null
