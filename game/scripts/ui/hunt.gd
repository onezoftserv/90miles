class_name Hunt
extends RefCounted
## las-letras-en-su-sitio (art-pass "Thoughts wait while something hunts", "What hunts is seen through a bubble"): what
## hunts now, as every peer can tell it from the synced states: the list the danger music goes by
## (DangerMusicTuning, a behaviour and a state each), and the three that it has no tune for (ALSO_NEAR). It reads and
## answers; nothing of the simulation asks it.

const TILE_PX: float = 16.0
## How much of a creature's or a guard's frame its body fills: the frames have room at the sides and over the head.
const FILLS: Vector2 = Vector2(0.5, 0.75)

## What is about to hurt whoever is there, and gets no music for it: El Viejo as he rises off his nest, an iguana at bay
## and, lo-que-ya-no-es-suyo, a needlefish as it leaps at the light of the stove.
const ALSO_NEAR: Array[StringName] = [&"NEST_GUARD.RISE", &"PASSIVE_FLEE.BAY", &"LIGHT_LEAP.LEAP"]

static var _near: Dictionary[StringName, bool] = {}
static var _island: Dictionary[StringName, bool] = {}
static var _tuning: DangerMusicTuning = null


static func tuning() -> DangerMusicTuning:
	if _tuning == null:
		_tuning = load(DangerMusicTuning.STANDARD_PATH) as DangerMusicTuning
	return _tuning


## Whether `creature` is in a hunt now: it stalks, chases, circles, strikes or searches.
static func is_on(creature: Creature) -> bool:
	if not is_instance_valid(creature) or creature.is_queued_for_deletion() or creature.data == null:
		return false
	_read_list()
	var key: StringName = DangerMusic.key_of(creature)
	return _near.has(key) or _island.has(key)


## Whether something hunts `player` now: an animal in reach, guards who search, a boat on alert or the crabs of a raid
## that is out, wherever these are on their island, a shark that was called at sea.
static func after(player: PlayerBody) -> bool:
	var session: CoopSession = CoopSession.of(player) if is_instance_valid(player) else null
	if session == null or session.entities == null or player.meters == null or player.meters.dead:
		return false
	_read_list()
	var numbers: DangerMusicTuning = tuning()
	var peer: int = session.peer_of(player)
	var at_sea: bool = false
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() and crossing.peers().has(peer):
			at_sea = true
			if DangerMusic.shark_near(crossing, numbers):
				return true
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.data == null:
			continue
		var key: StringName = DangerMusic.key_of(creature)
		if _island.has(key) and not at_sea:
			return true
		if _near.has(key) and creature.global_position.distance_to(player.global_position) <= numbers.engage_tiles * TILE_PX:
			return true
	return false


## Whether any of what is drawn of an animal in a hunt, of a guard or of a shark on its pass lies under `plate` (its
## canvas's screen pixels) in `session`.
static func is_under(session: CoopSession, plate: Rect2) -> bool:
	if session == null or session.entities == null:
		return false
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and (creature.is_in_group(FreeHandle.SOLDIER_GROUP) or is_on(creature)) and plate.intersects(drawn_rect(creature)):
			return true
	for node: Node in session.get_children():
		var crossing := node as Crossing
		var sharks: CrossingSharks = CrossingSharks.of(crossing)
		if sharks == null:
			continue
		for index: int in crossing.fins:
			var shark: CrossingSharks.Shown = sharks.shown(index)
			if shark != null and not crossing.shooed.has(index) and plate.intersects(_picture_rect(shark.sprite, Vector2.ONE)):
				return true
	return false


## Where `body` (an animal, a guard, a boat) is drawn now on its canvas, or an empty rect. `whole`: with the room its
## frames leave round it, as a boat that fills them.
static func drawn_rect(body: Node2D, whole: bool = false) -> Rect2:
	var found := Rect2()
	if not is_instance_valid(body) or not body.is_visible_in_tree():
		return found
	for look: Node in body.get_children():
		for node: Node in [look] + look.get_children():
			var there: Rect2 = _picture_rect(node as AnimatedSprite2D, Vector2.ONE if whole else FILLS)
			if there.has_area():
				found = found.merge(there) if found.has_area() else there
	return found


# Where the picture `sprite` shows now is on its canvas, the part of it that a body fills: its middle, down to its foot.
static func _picture_rect(sprite: AnimatedSprite2D, fills: Vector2) -> Rect2:
	if not is_instance_valid(sprite) or not sprite.is_visible_in_tree() or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		return Rect2()
	var picture: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if picture == null:
		return Rect2()
	var frame := Rect2(sprite.offset - (picture.get_size() / 2.0 if sprite.centered else Vector2.ZERO), picture.get_size())
	var filled: Vector2 = frame.size * fills
	return sprite.get_global_transform_with_canvas() * Rect2(frame.position + Vector2((frame.size.x - filled.x) / 2.0, frame.size.y - filled.y), filled)


static func _read_list() -> void:
	if not _near.is_empty():
		return
	var numbers: DangerMusicTuning = tuning()
	for key: StringName in numbers.near_states + ALSO_NEAR:
		_near[key] = true
	for key: StringName in numbers.island_states:
		_island[key] = true
