class_name ComeBack
extends RefCounted
## el-que-vuelve (coop-networking "A dead friend comes back once"): a player who died while others play on
## lands with them on the next island, once a run: weak, and with nothing in the bag but their
## memories. The host brings them back as the party leaves for that island (IslandTravel.travel, or a
## release after a capture); a restart, the end of the journey and a solo run bring nobody.


## Whether `body`'s player, dead, would come back at the party's next landing. Every peer.
static func waits(body: PlayerBody) -> bool:
	return body != null and body.meters.dead and not body.meters.came_back


## Whether the island the party is on leads to another one, where the dead could land. Every peer.
static func has_landing(session: CoopSession) -> bool:
	var travel := IslandTravel.of(session)
	return travel != null and is_instance_valid(travel.island) and not travel.next_id().is_empty()


## al-caido-lo-suyo: whether leaving the island the party is on ends the run: nothing is needed on the other shore.
## Every peer.
static func ends_here(session: CoopSession) -> bool:
	var travel := IslandTravel.of(session)
	return travel != null and is_instance_valid(travel.island) and travel.is_final_crossing()


## Host: every dead player who may come back is alive again, and their peers are returned. One whose
## game is disconnected stays dead, and may still come back at a later landing.
static func bring(session: CoopSession) -> Array[int]:
	var back: Array[int] = []
	var tuning: PartyTuning = PartyTuning.standard()
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if not waits(body) or session.is_dropped(peer_id):
			continue
		_empty_bag(body.inventory)
		body.meters.come_back(tuning.return_health, tuning.return_meters)
		back.append(peer_id)
	var places := AnimoPlaces.of(session)
	if places != null and not back.is_empty():
		places.friends_back(back.size())
	return back


## Every peer: `body` gets up, as the party lands.
static func stand(body: PlayerBody) -> void:
	body.meters.stand_again()
	body.set_captive(false)
	body.set_downed(false)
	body.net.net_downed = false


# The memories stay, as in a capture, and so do the pieces of the secret, which are the party's.
static func _empty_bag(bag: Inventory) -> void:
	for slot: InventorySlot in bag.slots:
		if slot.is_empty() or CaptureRules.is_keepsake(bag, slot.item_id) or SecretRules.is_secret(bag.item_for(slot.item_id)):
			continue
		slot.clear()
	bag.changed.emit()
