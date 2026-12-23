class_name TalkPoint
extends Interactable
## con-algo-en-la-mano (npcs-dialogue "A camp answers at any of its people"): where a standing NPC is talked to.
## A group (los-otros-balseros) has one who talks and mates drawn beside them, and to whoever walks up they are
## all people: the talk answers at any of them who stands in their place, and not at one who is off gathering.
## Alone, the NPC answers from their own spot, as anything does.


func distance_from(from: Vector2) -> float:
	return from.distance_to(spot_for(from))


func spot_distance(from: Vector2, _by: Node) -> float:
	return distance_from(from)


## Where the nearest of them to `from` stands (all global): the prompt goes over that one.
func spot_for(from: Vector2) -> Vector2:
	var nearest: Vector2 = global_position
	for child: Node in get_parent().get_children():
		var mate := child as BalseroMate
		if mate != null and mate.is_home() and from.distance_to(mate.global_position) < from.distance_to(nearest):
			nearest = mate.global_position
	return nearest
