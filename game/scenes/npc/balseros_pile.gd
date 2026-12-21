class_name BalserosPile
extends Interactable
## los-otros-balseros (npcs-dialogue "Robbing the other balseros"): what a group of other balseros has,
## heaped beside them: a child of the talker's NpcBody at the same path on every peer. It is drawn from
## the icons of the goods the group's trade still holds, so buying, a mate's find and a robbery all show
## in it, and it is gone while there is nothing. Holding it only reports the robbery; the keeper decides
## on the host.

const NAME: StringName = &"Pile"
const PROMPT_ID: StringName = &"rob_balseros"
## Where the icons lie in the heap, the back ones first.
const SPOTS: Array[Vector2] = [Vector2(-5.0, -5.0), Vector2(5.0, -5.0), Vector2(0.0, -8.0), Vector2(-7.0, 0.0), Vector2(7.0, 0.0), Vector2(0.0, -1.0)]
const ICON_HALF: Vector2 = Vector2(8.0, 8.0)

## The goods it holds: item id -> units.
var goods: Dictionary[StringName, int] = {}


func _init() -> void:
	name = NAME
	prompt_id = PROMPT_ID
	hides_contents = true


## Shows `held`; with nothing it is neither drawn nor offered.
func show_goods(held: Dictionary[StringName, int]) -> void:
	goods = held
	enabled = units() > 0
	visible = enabled
	queue_redraw()


func units() -> int:
	var count: int = 0
	for id: StringName in goods:
		count += goods[id]
	return count


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## The items the heap draws, one entry an icon: one of each kind first, then the rest, at most the
## heap's spots.
func shown() -> Array[StringName]:
	var found: Array[StringName] = []
	var round_at: int = 0
	var any: bool = true
	while any and found.size() < SPOTS.size():
		any = false
		for id: StringName in goods:
			if goods[id] > round_at and found.size() < SPOTS.size():
				found.append(id)
				any = true
		round_at += 1
	return found


func _draw() -> void:
	var ids: Array[StringName] = shown()
	# The back row is drawn first, so the front of the heap covers it.
	for at: int in ids.size():
		var item := GameState.content.get_entry(&"items", ids[at]) as ItemData
		if item != null and item.sprite != null:
			draw_texture(item.sprite, SPOTS[at] - ICON_HALF)
