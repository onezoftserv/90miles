class_name HardToSee
extends RefCounted
## cual-es-cual: when a friend on the screen cannot be told by their clothes, so their name goes over their head
## (NameTag.lost): the night of an island or the fog hides them from this peer, whoever they are, or they are a head
## in the water and there is more than one friend it could be. Drawing only: it reads what this peer draws.

## The moves that leave only a head over the water, or less.
const IN_WATER: Array[MovementStep.Move] = [MovementStep.Move.SWIM, MovementStep.Move.FLOAT, MovementStep.Move.DIVE]


static func is_so(session: CoopSession, viewer: int, friend: PlayerBody) -> bool:
	if session == null or not is_instance_valid(session) or friend == null or friend.meters == null or friend.meters.dead:
		return false
	if IN_WATER.has(friend.movement_state) and _friends(session, viewer) >= 2:
		return true
	var night := NightDarkness.of(session)
	if night != null and night.hides(friend.global_position):
		return true
	var own: PlayerBody = session.body(viewer)
	return own != null and not own.meters.dead and FogOverlay.hides(WeatherManager.sky, own.global_position, friend.global_position)


# How many others there are to take one for another: those on the same side of the water as the viewer, for whoever set
# out on a crossing is away from the island (CoopSession.has_left) till its end.
static func _friends(session: CoopSession, viewer: int) -> int:
	var count: int = 0
	for peer_id: int in session.peer_ids():
		var body: PlayerBody = session.body(peer_id)
		if peer_id != viewer and body != null and not body.meters.dead and not body.left_island \
				and session.has_left(peer_id) == session.has_left(viewer):
			count += 1
	return count
