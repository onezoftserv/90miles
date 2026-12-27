class_name CrossingOverboard
extends RefCounted
## lo-que-se-lleva-el-mar (crossing "What the sea takes"): a rider who falls in lets go of the item
## in their hand. It floats astern of the deck, in the lane they fell in, for the tuning's seconds
## and then sinks for good. A swimmer takes it back by touch (their own or a mate's); a rider aboard
## fishes it out with a short hold when it floats within reach; so the swimmer chooses: chase it, or
## climb back aboard and let it go. Keepsakes, items flagged `kept_overboard` (the knife) and worn
## gear never go. lo-que-dice-la-mar: what a rider is given at sea and has no room for (a gift, a landed
## fish, what a can leaves) floats there too, by the same rules (`lay`). bota-algo: and what a rider throws over to
## make room (`throw_over`), which gives the button up to what the sea brings. The host owns the list and the inventories; clients hold what it sent in the
## play state ("adrift") and draw it. Solo is the same rule with no mate to fish it out.

## One floating thing on the wire: [id, item id, count, lane, astern px, sinks at, owner, dropped at, thrown].
const WIRE_SIZE: int = 9

var tuning: OverboardTuning = OverboardTuning.standard()
## The things afloat, oldest first: {"id", "item", "count", "lane" (tiles east of the line),
## "y" (px south of the deck's centre when dropped), "from_s", "until_s", "owner", "thrown"}; the host's also
## hold "uses" and "spoil".
var adrift: Array[Dictionary] = []
## The crossing time each rider last lost something, and last had it sink (the HUD's lines).
var dropped_at: Dictionary[int, float] = {}
var sank_at: Dictionary[int, float] = {}
# lo-que-falta-por-decir: the item each rider lost last, and the one of theirs that sank last, for the name in their
# line: noted by the host as it happens, since the line may be read later, or not at all under a danger's.
var _fallen: Dictionary[int, StringName] = {}
var _sunk: Dictionary[int, StringName] = {}

var _next_id: int = 1
var _points: Dictionary[int, AdriftPoint] = {}


## Whether `item` leaves a falling rider's hand: never a keepsake, never an item flagged to stay.
static func drops(item: ItemData) -> bool:
	if item == null or item is KeepsakeData or item.category == ItemData.Category.KEEPSAKE:
		return false
	return not item.kept_overboard and not item.tags.has(DataEnums.ItemTag.KEEPSAKE)


## Host: `peer` has just gone into the water from a deck. What they held, if it drops, leaves their
## inventory and floats. Returns the floating thing, or an empty Dictionary.
func fell_in(crossing: Crossing, peer: int) -> Dictionary:
	var body := crossing.body_of(peer)
	if body == null or not crossing.vessel_of(peer).has_integrity():
		return {}
	var slot: int = ToolVerbs.held_slot(body)
	if slot == ToolVerbs.NO_SLOT:
		return {}
	var held: InventorySlot = body.inventory.slots[slot]
	# lo-tuyo: what is worn is on the body, not in the hand, even with its slot selected (the life vest).
	if held.worn or not drops(body.inventory.item_for(held.item_id)):
		return {}
	var thing: Dictionary = lay(crossing, peer, held.item_id, held.count, held.uses_left, held.spoil_left_s)
	_fallen[peer] = held.item_id
	body.inventory.take_from_slot(slot, held.count)
	dropped_at[peer] = crossing.elapsed_s
	return thing


## Host: `count` of `item` float astern of `peer`'s deck, in the lane they stand in, theirs to take back
## (lo-que-dice-la-mar: also what had no room in their bag). Returns the floating thing, or an empty
## Dictionary for a rider with no deck.
func lay(crossing: Crossing, peer: int, item: StringName, count: int, uses: int = -1, spoil: float = -1.0) -> Dictionary:
	var body := crossing.body_of(peer)
	if body == null or count <= 0 or not crossing.vessel_of(peer).has_integrity():
		return {}
	var deck: Rect2 = crossing.deck_rect_of(peer)
	var thing: Dictionary = {
		"id": _next_id,
		"item": item,
		"count": count,
		"uses": uses,
		"spoil": spoil,
		"lane": crossing.steer.position + (body.global_position.x - crossing.deck_center().x) / Crossing.TILE_PX,
		"y": deck.end.y - crossing.deck_center().y + tuning.astern_tiles * Crossing.TILE_PX,
		"from_s": crossing.elapsed_s,
		"until_s": crossing.elapsed_s + tuning.float_s,
		"owner": peer,
		"thrown": false,
	}
	_next_id += 1
	adrift.append(thing)
	while adrift.size() > maxi(tuning.max_adrift, 1):
		_sink(crossing, adrift[0])
	crossing.touch()
	return thing


## bota-algo, host: `stack`, just taken out of `peer`'s bag, goes over the side of their deck and floats there. They
## let it go to make room, so fishing it out gives way to what the sea brings: flotsam, a leak, a fish on the line, a swimmer, a fin.
func throw_over(crossing: Crossing, peer: int, stack: InventorySlot) -> Dictionary:
	var thing: Dictionary = lay(crossing, peer, stack.item_id, stack.count, stack.uses_left, stack.spoil_left_s)
	if not thing.is_empty():
		thing["thrown"] = true
	return thing


## Where `thing` floats now (session coordinates): its lane beside the vessel, falling astern.
func position_of(crossing: Crossing, thing: Dictionary) -> Vector2:
	var centre: Vector2 = crossing.deck_center()
	var drifted: float = maxf(crossing.elapsed_s - float(thing.get("from_s", 0.0)), 0.0) * tuning.drift_tiles_per_s * Crossing.TILE_PX
	var at := Vector2(centre.x + (float(thing["lane"]) - crossing.steer.position) * Crossing.TILE_PX, centre.y + float(thing["y"]) + drifted)
	var inside: Rect2 = crossing.swim_rect().grow_individual(-Crossing.TILE_PX * 0.5, 0.0, -Crossing.TILE_PX * 0.5, 0.0)
	return at.clamp(inside.position, inside.end)


## The floating thing with `id`, or an empty Dictionary.
func thing(id: int) -> Dictionary:
	for entry: Dictionary in adrift:
		if entry["id"] == id:
			return entry
	return {}


## Host: `peer` takes floating thing `id` back into their inventory, with the uses and freshness it
## had. What does not fit stays afloat. False when nothing was taken.
func take(crossing: Crossing, id: int, peer: int) -> bool:
	var entry: Dictionary = thing(id)
	var body := crossing.body_of(peer)
	if entry.is_empty() or body == null:
		return false
	var added: int = body.inventory.add(entry["item"], entry["count"], entry.get("uses", -1), entry.get("spoil", -1.0))
	if added <= 0:
		return false
	var point := _points.get(id) as AdriftPoint
	SeaTakes.show(crossing, body, entry["item"], point.drawn_at() if is_instance_valid(point) else position_of(crossing, entry))
	entry["count"] = int(entry["count"]) - added
	if entry["count"] <= 0:
		adrift.erase(entry)
	crossing.touch()
	return true


## Host: one step. Things past their time sink; a swimmer touching one takes it.
func step(crossing: Crossing) -> void:
	for entry: Dictionary in adrift.duplicate():
		if crossing.elapsed_s >= float(entry["until_s"]) - Crossing.EPSILON_S:
			_sink(crossing, entry)
			continue
		var at: Vector2 = position_of(crossing, entry)
		for peer: int in crossing.peers():
			var body := crossing.body_of(peer)
			if body == null or crossing.rider_state(peer) != Crossing.Rider.IN_WATER:
				continue
			if body.global_position.distance_to(at) <= tuning.touch_tiles * Crossing.TILE_PX and take(crossing, entry["id"], peer):
				break


## Every peer: a fish-out point on each floating thing, where it floats now.
func refresh(crossing: Crossing) -> void:
	var afloat: Array[int] = []
	for entry: Dictionary in adrift:
		var id: int = entry["id"]
		afloat.append(id)
		var point := _points.get(id) as AdriftPoint
		var is_new: bool = not is_instance_valid(point)
		if is_new:
			point = AdriftPoint.new()
			point.crossing = crossing
			point.overboard = self
			point.thing_id = id
			point.hold_time_s = tuning.grab_hold_s
			point.thrown = entry["thrown"]
			point.priority = tuning.thrown_priority if point.thrown else tuning.grab_priority
			point.interacted.connect(_on_fished.bind(point))
			crossing.add_child(point)
			_points[id] = point
		point.draw_offset = Vector2(0.0, tuning.reach_in_tiles * Crossing.TILE_PX)
		point.global_position = position_of(crossing, entry) - point.draw_offset
		point.enabled = not crossing.finished
		if is_new:
			# A client's is drawn before its first frame: it is in the hands already.
			point.step(0.0)
	for id: int in _points.keys():
		if not afloat.has(id):
			if is_instance_valid(_points[id]):
				_points[id].queue_free()
			_points.erase(id)


## The play state's "adrift": what floats, without what only the host needs.
func to_array() -> Array:
	var list: Array = []
	for entry: Dictionary in adrift:
		list.append([entry["id"], entry["item"], entry["count"], entry["lane"], entry["y"], entry["until_s"], entry["owner"], entry["from_s"], entry["thrown"]])
	var marks: Dictionary = {}
	marks.merge(dropped_at)
	var sunk: Dictionary = {}
	sunk.merge(sank_at)
	return [list, marks, sunk, _fallen.duplicate(), _sunk.duplicate()]


## Clients: the host's floating things. Malformed data changes nothing.
func read(data: Variant, crossing: Crossing) -> void:
	if not data is Array or (data as Array).size() != 5 or not data[0] is Array or (data[0] as Array).size() > maxi(tuning.max_adrift, 1):
		return
	var fresh: Array[Dictionary] = []
	for raw: Variant in data[0]:
		if not raw is Array or (raw as Array).size() != WIRE_SIZE:
			return
		var row: Array = raw
		if not row[0] is int or not (row[1] is StringName or row[1] is String) or not row[2] is int or not row[6] is int or not row[8] is bool:
			return
		for index: int in [3, 4, 5, 7]:
			if not (row[index] is float or row[index] is int) or not is_finite(float(row[index])):
				return
		if GameState.content.get_entry(&"items", StringName(row[1])) == null or row[2] <= 0:
			return
		fresh.append({"id": row[0], "item": StringName(row[1]), "count": row[2], "lane": clampf(float(row[3]), -64.0, 64.0), "y": clampf(float(row[4]), -512.0, 512.0), "until_s": float(row[5]), "owner": row[6], "from_s": float(row[7]), "thrown": row[8]})
	adrift = fresh
	_read_marks(data[1], dropped_at, crossing)
	_read_marks(data[2], sank_at, crossing)
	_read_names(data[3], _fallen, crossing)
	_read_names(data[4], _sunk, crossing)


## coop-reconnect: a rejoined rider's marks follow them.
func rebind(old_peer: int, new_peer: int) -> void:
	for entry: Dictionary in adrift:
		if entry["owner"] == old_peer:
			entry["owner"] = new_peer
	for marks: Dictionary[int, float] in [dropped_at, sank_at]:
		if marks.has(old_peer):
			marks[new_peer] = marks[old_peer]
			marks.erase(old_peer)
	for names: Dictionary[int, StringName] in [_fallen, _sunk]:
		if names.has(old_peer):
			names[new_peer] = names[old_peer]
			names.erase(old_peer)


## The line `peer` reads now in `locale`, or "": what they held went in, or sank, by its name.
func line_for(crossing: Crossing, peer: int, locale: String) -> String:
	var now: float = crossing.elapsed_s
	# bota-algo: of the two the newer one: what they threw over may sink just before they fall in.
	if sank_at.has(peer) and sank_at[peer] > dropped_at.get(peer, -INF) and now >= sank_at[peer] and now < sank_at[peer] + tuning.line_s:
		return _named(crossing, crossing.words.line(crossing.session(), "se_hundio", tuning.sank, locale), _sunk.get(peer, &""), locale)
	if dropped_at.has(peer) and now >= dropped_at[peer] and now < dropped_at[peer] + tuning.line_s:
		if crossing.vessel_of(peer).intact():
			return _named(crossing, CrossingText.pick(tuning.dropped, locale), _fallen.get(peer, &""), locale)
		return _named(crossing, CrossingText.pick(tuning.dropped_dived if CrossingCalls.carrier_lives(crossing) else tuning.dropped_broken, locale), _fallen.get(peer, &""), locale)
	return ""


# `line` with the thing's name at its end, as its reader knows it: "Se lo llevó el mar (Alicate)."
func _named(crossing: Crossing, line: String, id: StringName, locale: String) -> String:
	var called: String = PlantLooks.name_of(id, crossing, locale) if not id.is_empty() else ""
	return line if called.is_empty() else "%s (%s)." % [line.rstrip(".!"), called]


func _read_marks(raw: Variant, into: Dictionary[int, float], crossing: Crossing) -> void:
	if not raw is Dictionary:
		return
	for peer: Variant in raw:
		var at: Variant = raw[peer]
		if peer is int and crossing.peers().has(peer) and (at is float or at is int) and is_finite(float(at)):
			into[peer] = float(at)


# Clients: the item each rider's line names, of the riders and items this peer knows.
func _read_names(raw: Variant, into: Dictionary[int, StringName], crossing: Crossing) -> void:
	if not raw is Dictionary:
		return
	for peer: Variant in raw:
		var id: Variant = raw[peer]
		if peer is int and crossing.peers().has(peer) and (id is StringName or id is String) and GameState.content.has_entry(&"items", StringName(id)):
			into[peer] = StringName(id)


func _sink(crossing: Crossing, entry: Dictionary) -> void:
	adrift.erase(entry)
	sank_at[int(entry["owner"])] = crossing.elapsed_s
	_sunk[int(entry["owner"])] = entry["item"]
	crossing.touch()


func _on_fished(by: Node, point: AdriftPoint) -> void:
	if not is_instance_valid(point) or not is_instance_valid(point.crossing) or not point.crossing.multiplayer.is_server():
		return
	if point.usable_by(by):
		take(point.crossing, point.thing_id, point.crossing.peer_of(by as PlayerBody))
