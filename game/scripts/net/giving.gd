class_name Giving
extends Node
## se-te-ve-en-el-cuerpo (art-pass "Giving is seen"): who holds something out to somebody else, on every peer. The
## hold itself runs on the giver's own screen (InventoryStrip) and reaches the host only when it is done, so the giver's
## peer says when one begins and ends and the host tells the others. What is handed to an animal (at a press) or to a
## companion (at the end of its short hold) the host tells once it is given, and it is seen for a moment. A child of the
## session under the same name on every peer. Drawing only: nothing here gives anything. Solo: a companion or an animal
## is all there is to give to.

const NODE_NAME: StringName = &"Giving"
## No hold is longer than this: one whose end was never told (its giver dropped) is over then.
const LONGEST_S: float = 6.0
## How long what is handed to an animal or a companion is seen held out.
const HANDED_S: float = 0.6
const MAX_ID: int = 64
## The host's place for a player is a moment behind or ahead of their own.
const SLACK_PX: float = 8.0
## Host: one player begins no two holds sooner than this after each other, so nobody floods the others with them. One
## that comes sooner waits, and is told then if it still lasts.
const EVERY_S: float = 0.15


## What one player holds out: to a player, or to what stands at `at`.
class Gift:
	extends RefCounted
	var item: ItemData = null
	var item_id: StringName = &""
	var to_peer: int = 0
	var to: PlayerBody = null
	var at: Vector2 = Vector2.ZERO
	## Whether whoever takes it is on the ground, so the giver goes down on a knee.
	var low: bool = false
	var left_s: float = 0.0

	## Where it goes to now.
	func place() -> Vector2:
		return to.global_position + DragLook.off_of(to) if is_instance_valid(to) else at


var session: CoopSession = null
var _gifts: Dictionary[int, Gift] = {}
var _began_at_s: Dictionary[int, float] = {}
# Host: the holds that came too soon, by who holds: (slot, whom to).
var _too_soon: Dictionary[int, Vector2i] = {}


static func of(run_session: CoopSession) -> Giving:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as Giving
	if keeper == null:
		keeper = Giving.new()
		keeper.name = NODE_NAME
		keeper.session = run_session
		run_session.add_child(keeper)
	return keeper


## What `body` holds out now, or null.
static func by(body: PlayerBody) -> Gift:
	var run_session := CoopSession.of(body)
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as Giving if run_session != null else null
	return keeper.gift_of(run_session.peer_of(body)) if keeper != null and not keeper._gifts.is_empty() else null


func gift_of(peer: int) -> Gift:
	return _gifts.get(peer)


func _process(delta: float) -> void:
	for peer: int in _gifts.keys():
		var gift: Gift = _gifts[peer]
		gift.left_s -= delta
		if gift.left_s <= 0.0 or session.body(peer) == null or (gift.to_peer != 0 and not is_instance_valid(gift.to)):
			_gifts.erase(peer)
	for peer: int in _too_soon.keys():
		if session.clock.call() - _began_at_s.get(peer, -INF) >= EVERY_S:
			var waited: Vector2i = _too_soon[peer]
			_too_soon.erase(peer)
			_tell(peer, waited.x, waited.y)


## This peer's player begins to hold what is in their `slot` out to `to_peer`'s; seen here at once.
func offer(slot: int, to_peer: int) -> void:
	var own: int = multiplayer.get_unique_id()
	_show(own, to_peer, _offered(own, slot, to_peer))
	request_offer.rpc_id(CoopSession.HOST_ID, slot, to_peer)


## They let go of it, or it is given.
func withdraw() -> void:
	_gifts.erase(multiplayer.get_unique_id())
	request_offer.rpc_id(CoopSession.HOST_ID, -1, 0)


## Host: `giver` handed one `item_id` to whom or what stands at `at`, `low` when that is an animal.
static func handed(giver: PlayerBody, at: Vector2, item_id: StringName, low: bool = false) -> void:
	var keeper: Giving = of(CoopSession.of(giver))
	if keeper != null and keeper.is_inside_tree() and keeper.multiplayer.is_server():
		keeper.show_handed.rpc(keeper.session.peer_of(giver), at, String(item_id), low)


@rpc("any_peer", "call_local", "reliable")
func request_offer(slot: int, to_peer: int) -> void:
	if not multiplayer.is_server():
		return
	var peer: int = multiplayer.get_remote_sender_id()
	peer = peer if peer != 0 else multiplayer.get_unique_id()
	_too_soon.erase(peer)
	_tell(peer, slot, to_peer)


# Host: everybody hears what `peer` holds out now to `to_peer`'s from `slot`, or that it is nothing.
func _tell(peer: int, slot: int, to_peer: int) -> void:
	var item_id: StringName = _offered(peer, slot, to_peer)
	var gift: Gift = gift_of(peer)
	var told: bool = gift != null and gift.item_id == item_id and gift.to_peer == to_peer if not item_id.is_empty() else gift == null
	# The host's own is on its screen already, and the others have not heard of it.
	if peer != multiplayer.get_unique_id() and told:
		return
	if not item_id.is_empty():
		var now_s: float = session.clock.call()
		if now_s - _began_at_s.get(peer, -INF) < EVERY_S:
			_too_soon[peer] = Vector2i(slot, to_peer)
			return
		_began_at_s[peer] = now_s
	show_offer.rpc(peer, to_peer if not item_id.is_empty() else 0, String(item_id))


## Every peer: `peer` holds `item_id` out to `to_peer`, or nothing any more.
@rpc("authority", "call_local", "reliable")
func show_offer(peer: int, to_peer: int, item_id: String) -> void:
	# Its own player's screen knows first, and may have let go since.
	if peer != multiplayer.get_unique_id() and item_id.length() <= MAX_ID:
		_show(peer, to_peer, StringName(item_id))


@rpc("authority", "call_local", "reliable")
func show_handed(peer: int, at: Vector2, item_id: String, low: bool) -> void:
	if item_id.length() > MAX_ID or not at.is_finite():
		return
	_gifts.erase(peer)
	var gift := _gift(StringName(item_id), HANDED_S)
	gift.at = at
	gift.low = low
	_gifts[peer] = gift


# What `peer`'s player would hold out to `to_peer`'s from `slot`: nothing (&"") when either is not there for it.
func _offered(peer: int, slot: int, to_peer: int) -> StringName:
	var giver := session.body(peer)
	var to := session.body(to_peer)
	if giver == null or to == null or giver == to or slot < 0 or slot >= giver.inventory.slots.size():
		return &""
	if giver.downed or giver.captive or giver.global_position.distance_to(to.global_position) > PlayerBody.HOLD_REACH_PX + SLACK_PX:
		return &""
	var stack: InventorySlot = giver.inventory.slots[slot]
	return stack.item_id if stack.count > 0 else &""


func _show(peer: int, to_peer: int, item_id: StringName) -> void:
	_gifts.erase(peer)
	var to := session.body(to_peer)
	if item_id.is_empty() or to == null:
		return
	var gift := _gift(item_id, LONGEST_S)
	gift.to_peer = to_peer
	gift.to = to
	gift.low = to.downed
	_gifts[peer] = gift


func _gift(item_id: StringName, seconds: float) -> Gift:
	var gift := Gift.new()
	gift.item_id = item_id
	gift.item = GameState.content.get_entry(&"items", item_id) as ItemData if GameState.content != null else null
	gift.left_s = seconds
	return gift
