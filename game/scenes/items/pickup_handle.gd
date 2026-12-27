class_name PickupHandle
extends Interactable
## bicho-que-se-ve-venir (creatures-ai "Loot flies out of a kill"): a WorldItem's handle. What a blow knocked out of
## a beast, or a hand threw, lies there on the tick of the hit and is drawn when the stroke is seen to land: until
## then this peer does not offer it to its own player, or the prompt would give the kill away. A guest's press at
## the host is judged as ever: their own screen may have shown it before the host's did.


func usable_by(by: Node) -> bool:
	var player := by as PlayerBody
	var item := get_parent() as WorldItem
	return player == null or item == null or not (player.local_player and player.is_multiplayer_authority()) or item.is_seen()
