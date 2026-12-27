class_name TradeKeeper
extends NpcRole
## trade (npcs-dialogue "Traders", "Paying with what you hold out", "A gift calms a wary trader"):
## the run's trading. A standing NPC with a TraderData file trades after a talk: the peer that
## talked gets the trade panel, and a choice there is an ask to the host.
## - Host: checks the asker (alive, standing, has met the trader, within reach, not asking faster
##   than the trader's gap), reads the item in their hand from its own copy of their inventory,
##   prices the offer by the trader's wariness, takes the units, hands over the goods (what does
##   not fit lies at the trader's feet, or by the nearest of a camp's people) or applies the favour, counts the stock, and answers the
##   asker alone. A gift takes one unit and calms the trader; so does doing the NPC's favour.
## - Every peer: keeps each trader's wariness and what was sold (`set_state`), which the panel
##   prices by. Nothing is kept between runs.
## There is no group hostility in the game yet, so wariness is scoped to a trader's prices.
## Works the same with exactly one player offline: the ask is a local call.

## Every peer: trader `npc_id`'s wariness or stock changed.
signal state_changed(npc_id: StringName)
## This peer: the host answered its ask (a TradeRules.Answer).
signal answered(npc_id: StringName, answer: int)

const NODE_NAME: StringName = &"Trade"
## The offer index of a gift.
const GIFT: int = -1
## A sanity bound on a host message.
const MAX_OFFERS: int = 32

## This peer's trade panel, or null before `open` and after the HUD goes.
var panel: TradePanel
## This peer: the last answer it was given, or -1.
var last_answer: int = -1
# Every peer: trader id -> wariness and units sold per offer, as the host said.
var _wariness: Dictionary[StringName, float] = {}
var _sold: Dictionary[StringName, PackedInt32Array] = {}
# Host: peer id -> the time of its last ask, on this keeper's own clock.
var _asked_at: Dictionary[int, float] = {}
var _now_s: float = 0.0


func node_name() -> StringName:
	return NODE_NAME


func _physics_process(delta: float) -> void:
	_now_s += delta


## Moves the host's ask clock on by `seconds` (a test).
func advance(seconds: float) -> void:
	_now_s += seconds


## The trader file of NPC `id`, or null.
func trader_of(id: StringName) -> TraderData:
	return TraderData.of(id)


## How wary trader `id` is of the party now, 0..1.
func wariness_of(id: StringName) -> float:
	var trader := trader_of(id)
	return _wariness.get(id, trader.wary_start if trader != null else 0.0)


## How many of trader `id`'s offer `index` the party has taken.
func sold_of(id: StringName, index: int) -> int:
	var sold: PackedInt32Array = _sold.get(id, PackedInt32Array())
	return sold[index] if index >= 0 and index < sold.size() else 0


## The price of trader `id`'s offer `index` now, in trade value.
func price_of(id: StringName, index: int) -> int:
	var trader := trader_of(id)
	if trader == null or index < 0 or index >= trader.offers.size():
		return 0
	return TradeRules.price(trader.offers[index].value, wariness_of(id), trader.wary_markup)


## los-otros-balseros: the goods trader `id` still holds, item id -> units, from its limited offers.
func goods_of(id: StringName) -> Dictionary[StringName, int]:
	var goods: Dictionary[StringName, int] = {}
	var trader := trader_of(id)
	if trader == null:
		return goods
	for index: int in trader.offers.size():
		var offer := trader.offers[index]
		var left: int = 0 if offer.is_favour() else TradeRules.left(offer, sold_of(id, index))
		if left > 0:
			goods[offer.item_id] = goods.get(offer.item_id, 0) + left * offer.count
	return goods


## Host, los-otros-balseros: one more of trader `id`'s offer of `item_id` (a mate brought it in). False
## when it sells no such thing one by one.
func restock(id: StringName, item_id: StringName) -> bool:
	var trader := trader_of(id)
	if trader == null or not is_host():
		return false
	for index: int in trader.offers.size():
		var offer := trader.offers[index]
		if offer.item_id == item_id and offer.count == 1 and offer.stock > 0:
			var sold: PackedInt32Array = _sold.get(id, PackedInt32Array())
			sold.resize(trader.offers.size())
			sold[index] -= 1
			_sold[id] = sold
			_tell(id)
			return true
	return false


## Host, los-otros-balseros: every limited good of trader `id` is gone (robbed).
func sell_out(id: StringName) -> void:
	var trader := trader_of(id)
	if trader == null or not is_host():
		return
	var sold: PackedInt32Array = _sold.get(id, PackedInt32Array())
	sold.resize(trader.offers.size())
	for index: int in trader.offers.size():
		if not trader.offers[index].is_favour():
			sold[index] = maxi(sold[index], trader.offers[index].stock)
	_sold[id] = sold
	_tell(id)


func open(hud: RunHud) -> void:
	panel = TradePanel.new()
	panel.trades = self
	hud.add_child(panel)
	panel.bind(keeper.session, hud)
	hud.follow_list(panel)


# The talk with a trader this peer's player has met ran to its end: the panel opens. la-foto: not
# once the trader's standing figure is gone (Ramón joined the party with that talk).
func talk_finished(id: StringName) -> void:
	var trader := trader_of(id)
	var talk := keeper.talk_of(id)
	if trader == null or talk == null or not keeper.met(id) or panel == null or not is_instance_valid(panel):
		return
	if keeper.body_of(id) == null:
		return
	if keeper.trade_closed(id):
		return
	panel.show_for(talk.npc, trader, keeper.body_of(id))


func npc_placed(id: StringName, _index: int, _cell: Vector2i) -> void:
	if trader_of(id) != null:
		_tell(id)


func favour_done(id: StringName) -> void:
	var trader := trader_of(id)
	if trader == null or not is_host():
		return
	_wariness[id] = clampf(wariness_of(id) - trader.favour_calms, 0.0, 1.0)
	_tell(id)


func tell_joiner(peer_id: int) -> void:
	for id: StringName in _wariness:
		set_state.rpc_id(peer_id, String(id), _wariness[id], _sold.get(id, PackedInt32Array()))


## This peer's player asks trader `id` for offer `index` (GIFT: a gift), holding out `item_id`.
func send_ask(id: StringName, index: int, item_id: StringName) -> void:
	ask.rpc_id(CoopSession.HOST_ID, String(id), index, String(item_id))


## Host, from any peer: its player asks trader `npc_id` for offer `offer_index`, holding out
## `item_id`. The host reads the hand from its own copy and never trusts the count.
@rpc("any_peer", "call_local", "reliable")
func ask(npc_id: String, offer_index: int, item_id: String) -> void:
	if not multiplayer.is_server():
		return
	var peer: int = _sender()
	var id := StringName(npc_id)
	var code: int = _decide(peer, id, offer_index, StringName(item_id))
	if peer == multiplayer.get_unique_id():
		_on_answer(id, code)
	elif session().peer_ids().has(peer) and not session().is_dropped(peer):
		answer.rpc_id(peer, npc_id, code)


# Host: the whole trade. Returns the answer.
func _decide(peer: int, id: StringName, offer_index: int, item_id: StringName) -> TradeRules.Answer:
	var trader := trader_of(id)
	var talk := keeper.talk_of(id)
	var npc_body := keeper.body_of(id)
	var player := session().body(peer)
	if trader == null or talk == null or npc_body == null or not NpcRole.can_act(player) or keeper.trade_closed(id):
		return TradeRules.Answer.NOT_NOW
	if not keeper.has_talked(id, player) or offer_index < GIFT or offer_index >= trader.offers.size():
		return TradeRules.Answer.NOT_NOW
	if NpcBody.gap(npc_body, player.global_position) > trader.reach_tiles * IslandLayout.TILE:
		return TradeRules.Answer.NOT_NOW
	if _asked_at.has(peer) and _now_s - _asked_at[peer] < trader.ask_gap_s:
		return TradeRules.Answer.NOT_NOW
	_asked_at[peer] = _now_s
	var held := NpcRole.held_item(player)
	if held == null or held.id != item_id:
		return TradeRules.Answer.NOT_NOW
	var unit: int = TradeValues.standard().value_of(held)
	if unit <= 0:
		return TradeRules.Answer.NO_VALUE
	if offer_index == GIFT:
		if not player.inventory.take_from_hand(ToolVerbs.held_slot(player), 1):
			return TradeRules.Answer.NOT_NOW
		_wariness[id] = TradeRules.calmed(wariness_of(id), unit, trader.calm_per_value)
		_tell(id)
		return TradeRules.Answer.GIFT
	var offer := trader.offers[offer_index]
	if TradeRules.left(offer, sold_of(id, offer_index)) == 0:
		return TradeRules.Answer.SOLD_OUT
	if gives_nothing(offer, player):
		return TradeRules.Answer.KNOWN
	# The panel says so before it asks. An unknown plant is traded like any other thing, and named by it.
	if TradeRules.is_same(offer, held.id) and not PlantLooks.hides(held, self):
		return TradeRules.Answer.NOT_NOW
	var units: int = TradeRules.units_for(price_of(id, offer_index), unit)
	if not player.inventory.take_from_hand(ToolVerbs.held_slot(player), units):
		return TradeRules.Answer.SHORT
	if offer.is_favour():
		for effect: EffectData in offer.effects:
			EffectApplier.apply(effect, player, player)
	else:
		var left: int = offer.count - player.inventory.add(offer.item_id, offer.count)
		if left > 0:
			session().spawn_pickup(offer.item_id, left, npc_body.hands_over_at(player))
		# fruta-roja (crafting-inventory "What names a plant"): the trader names what he sells.
		IdentifyKeeper.name_for(session(), offer.item_id)
	var sold: PackedInt32Array = _sold.get(id, PackedInt32Array())
	sold.resize(trader.offers.size())
	sold[offer_index] += 1
	_sold[id] = sold
	_tell(id)
	return TradeRules.Answer.OK


## Whether favour `offer` would give `player` nothing: all it does is teach or lend them what they
## know for good. Nothing is taken for it, and their panel dims its row.
static func gives_nothing(offer: TradeOfferData, player: PlayerBody) -> bool:
	var oficio := Oficio.of(player) if player != null else null
	if oficio == null or not offer.is_favour():
		return false
	return offer.effects.all(func(effect: EffectData) -> bool:
		return effect.kind == EffectData.Kind.TEACH_RECIPE and effect.target == EffectData.Target.ACTOR and oficio.knows_for_good(effect.ref_id))


# Host: every peer hears trader `id`'s state.
func _tell(id: StringName) -> void:
	if is_host():
		set_state.rpc(String(id), wariness_of(id), _sold.get(id, PackedInt32Array()))


## Every peer, from the host: trader `npc_id`'s wariness and the units sold of each offer.
@rpc("authority", "call_local", "reliable")
func set_state(npc_id: String, wariness: float, sold: PackedInt32Array) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or trader_of(id) == null or not is_finite(wariness) or sold.size() > MAX_OFFERS:
		return
	_wariness[id] = clampf(wariness, 0.0, 1.0)
	_sold[id] = sold
	state_changed.emit(id)


## The peer that asked, from the host: the answer.
@rpc("authority", "call_remote", "reliable")
func answer(npc_id: String, code: int) -> void:
	if _is_from_host():
		_on_answer(StringName(npc_id), code)


# This peer: the trader answers in their own words, in the panel.
func _on_answer(id: StringName, code: int) -> void:
	last_answer = code
	answered.emit(id, code)
	var talk := keeper.talk_of(id)
	var state: StringName = TradeRules.KNOWN_STATE if code == TradeRules.Answer.KNOWN else TradeRules.ANSWER_STATES.get(code, &"")
	if talk == null or panel == null or not is_instance_valid(panel) or state.is_empty():
		return
	var ids: Array[StringName] = talk.state_lines(state, 0)
	if not ids.is_empty():
		panel.show_answer(DeathLines.text(talk.line(ids[0]), CoopSession.locale_of(session())))
