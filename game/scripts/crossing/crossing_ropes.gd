class_name CrossingRopes
extends RefCounted
## jalen-parejo (crossing "The raft's ropes"): the ropes that hold a shared deck together, one near each
## corner. They leave the island slack. A rider aboard holds interact at one to pull it, and it comes
## tight in `alone_s`, or in `together_s` with a second pair of hands on it; what was pulled stays pulled.
## Each tight rope takes a share off the next hit on the raft, and that hit leaves them all slack. So
## after every blow there is work for free hands, and it goes nearly three times as fast in company.
## The host decides who pulls and what a hit takes; clients hold what it sent ("ropes" in the play
## state) and draw the pulling on between messages.

var tuning: RopesTuning = RopesTuning.standard()
## How tight each rope is, 0 (slack) to 1 (tight).
var pulled: PackedFloat32Array = PackedFloat32Array()
## Host: peer -> the rope they pull.
var hands: Dictionary[int, int] = {}
## The hits the ropes took something off, and the crossing time of the last one (-1 with none).
var held: int = 0
var held_at_s: float = -1.0

var _points: Array[RopePoint] = []


func _init() -> void:
	pulled.resize(tuning.spots.size())


## Every peer: the ropes of a shared deck; a board has none.
func setup(crossing: Crossing) -> void:
	if crossing.is_board_route() or not crossing.integrity.has_integrity():
		return
	for index: int in tuning.spots.size():
		var point := RopePoint.new()
		point.crossing = crossing
		point.ropes = self
		point.index = index
		point.priority = tuning.priority
		point.position = spot_of(crossing, index)
		point.interacted.connect(_on_pressed.bind(point))
		crossing.add_child(point)
		_points.append(point)


func spot_of(crossing: Crossing, index: int) -> Vector2:
	return crossing.deck_center() + tuning.spots[index] * Crossing.TILE_PX


func is_tight(index: int) -> bool:
	return index >= 0 and index < pulled.size() and pulled[index] >= 1.0


func tight_count() -> int:
	var count: int = 0
	for index: int in pulled.size():
		if is_tight(index):
			count += 1
	return count


## Whether there is a rope to pull on this crossing now.
func any_slack(crossing: Crossing) -> bool:
	return not _points.is_empty() and crossing.integrity.intact() and tight_count() < pulled.size()


func hands_on(index: int) -> int:
	return hands.values().count(index)


## Host: `peer` takes hold of rope `index`.
func pull(crossing: Crossing, peer: int, index: int) -> void:
	if not any_slack(crossing) or is_tight(index) or index < 0 or index >= pulled.size() or crossing.rider_state(peer) != Crossing.Rider.ABOARD:
		return
	hands[peer] = index
	crossing.touch()


## Host: `peer` lets go.
func let_go(crossing: Crossing, peer: int) -> void:
	if hands.erase(peer):
		crossing.touch()


## Host: one step. A rider pulls only while aboard, with interact still held, within reach of the rope and
## connected.
func step(crossing: Crossing, delta: float) -> void:
	if hands.is_empty():
		return
	var session := crossing.session()
	for peer: int in hands.keys():
		var body := crossing.body_of(peer)
		if body == null or crossing.rider_state(peer) != Crossing.Rider.ABOARD or not body.intent.interact_held \
				or (session != null and session.is_dropped(peer)) \
				or body.global_position.distance_to(spot_of(crossing, hands[peer])) > PlayerBody.HOLD_REACH_PX:
			let_go(crossing, peer)
	grow(delta)
	for peer: int in hands.keys():
		if is_tight(hands[peer]):
			Fechorias.tally(crossing.body_of(peer), Fechorias.Deed.ROPED)
			let_go(crossing, peer)


## Every peer: the pulled ropes come tighter.
func grow(delta: float) -> void:
	for index: int in pulled.size():
		var count: int = hands_on(index)
		if count > 0:
			pulled[index] = minf(pulled[index] + delta / maxf(tuning.alone_s if count == 1 else tuning.together_s, 0.01), 1.0)


## Host: a hit of `amount` reaches the raft: what is left of it once the tight ropes have taken their
## share. Any hit leaves the tight ones slack.
func take(crossing: Crossing, amount: float) -> float:
	var tight: int = tight_count()
	if tight == 0 or amount <= 0.0:
		return amount
	for index: int in pulled.size():
		if is_tight(index):
			pulled[index] = 0.0
	held += 1
	held_at_s = crossing.elapsed_s
	crossing.touch()
	return amount * maxf(1.0 - tuning.hold_share * tight, 0.0)


## A broken raft's ropes hold nothing.
func fall_slack() -> void:
	pulled.fill(0.0)
	hands.clear()


## What the row says for a while after the ropes took part of a hit, or "".
func line_for(crossing: Crossing, locale: String) -> String:
	if held <= 0 or crossing.elapsed_s >= held_at_s + tuning.line_s or not crossing.integrity.intact():
		return ""
	var lines: PackedStringArray = tuning.held_en if locale.begins_with("en") else tuning.held_es
	if lines.is_empty():
		return ""
	return lines[posmod(crossing.words.chosen(crossing.session(), "sogas", lines.size(), held - 1), lines.size())]


## The play state's "ropes": how tight each is, who pulls which, the hits held and when the last was.
func to_array() -> Array:
	var pulling: Dictionary = {}
	pulling.merge(hands)
	return [Array(pulled), pulling, held, held_at_s]


## Clients: the host's state; malformed data changes nothing.
func read(data: Variant, crossing: Crossing) -> void:
	if not data is Array or (data as Array).size() != 4 or not data[0] is Array or (data[0] as Array).size() != pulled.size() \
			or not data[1] is Dictionary or not data[2] is int or data[2] < 0 or not data[3] is float or not is_finite(data[3]):
		return
	var tight: PackedFloat32Array = []
	for raw: Variant in data[0]:
		if not raw is float or not is_finite(raw):
			return
		tight.append(clampf(raw, 0.0, 1.0))
	var pulling: Dictionary[int, int] = {}
	for peer: Variant in data[1]:
		var index: Variant = data[1][peer]
		if not peer is int or not crossing.peers().has(peer) or not index is int or index < 0 or index >= pulled.size():
			return
		pulling[peer] = index
	pulled = tight
	hands = pulling
	held = data[2]
	held_at_s = data[3]


## coop-reconnect: a rejoined rider's hands follow them.
func rebind(old_peer: int, new_peer: int) -> void:
	if hands.has(old_peer):
		hands[new_peer] = hands[old_peer]
		hands.erase(old_peer)


func _on_pressed(by: Node, point: RopePoint) -> void:
	if not is_instance_valid(point) or not is_instance_valid(point.crossing) or not point.crossing.multiplayer.is_server():
		return
	if point.usable_by(by):
		pull(point.crossing, point.crossing.peer_of(by as PlayerBody), point.index)
