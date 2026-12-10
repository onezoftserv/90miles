class_name FireFeed
extends Interactable
## A fire's Feed point (crafting-inventory "Feeding a fire", fire-anywhere): offered, above the
## fire's put-out, only to a player who carries the feed item while the fire burns low. It only
## reports the hold; the fire, on the host, takes the wood.


func _init() -> void:
	prompt_id = &"feed_fire"
	# Above the fire's own put-out (0), so a low fire asks for wood first.
	priority = 1


func usable_by(by: Node) -> bool:
	var fire := get_parent() as Fire
	return fire != null and fire.can_feed(by)
