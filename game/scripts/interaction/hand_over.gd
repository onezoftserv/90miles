class_name HandOver
extends RefCounted
## coop-hands "Hand-over" and "Who needs it more": the rules of giving one unit of an item to a
## teammate, and of the nudge on a drink or a meal a teammate needs more. Pure and static: the HUD
## runs them on the state its peer sees and the host runs them again before it moves anything
## (`CoopSession.give_for`), so both reach the same answer from the same state. Solo has no
## teammate: `receiver` and `needier` are null and nothing shows or changes.

## Why a hand-over would be refused, or OK. NO_RECEIVER: no standing teammate in reach (solo
## always). KEEPSAKE: a keepsake stays with its owner. FULL and TOO_HEAVY are the receiver's.
enum Reason {
	OK,
	EMPTY,
	NO_RECEIVER,
	DOWN,
	AT_SEA,
	OUT_OF_REACH,
	KEEPSAKE,
	FULL,
	TOO_HEAVY,
}

## The refusal line (HudText.refusals) for each reason that has one; the receiver's take their name.
const REFUSAL_KEYS: Dictionary[Reason, StringName] = {
	Reason.EMPTY: &"empty",
	Reason.DOWN: &"down",
	Reason.AT_SEA: &"at_sea",
	Reason.KEEPSAKE: &"give_keepsake",
	Reason.FULL: &"give_full",
	Reason.TOO_HEAVY: &"give_heavy",
}
const NOT_NOW_KEY: StringName = &"not_now"
## The longest a drink may take and still be drunk from the giver's hand: a cup, never a coconut to crack.
const SIP_MAX_S: float = 1.0


## Whether `other` can be handed something: in play and on their feet (not dead, downed, in a last
## stand, captive or waiting on the next shore). lo-que-dice-la-regla: nor somebody whose game was cut off: they lie
## there, down, with no hands to take it, and what they had would go into a bag that nobody opens.
static func can_receive(other: PlayerBody) -> bool:
	if other == null or other.left_island or other.captive or other.taken or _cut_off(other):
		return false
	return not (other.meters.dead or other.meters.downed or other.meters.last_stand)


# Whether `other`'s game was cut off and their body waits for it (every peer is told).
static func _cut_off(other: PlayerBody) -> bool:
	return other.net != null and other.net.net_dropped


## The nearest teammate of `session` within 1 tile of `body` who can receive, or null (always
## null with no session or no other player).
static func receiver(body: PlayerBody, session: CoopSession) -> PlayerBody:
	if body == null or session == null:
		return null
	var best: PlayerBody = null
	var best_px: float = INF
	for peer_id: int in session.peer_ids():
		var other := session.body(peer_id)
		if other == body or not can_receive(other):
			continue
		var distance_px: float = body.global_position.distance_to(other.global_position)
		if distance_px <= InteractionPicker.REACH_PX and distance_px < best_px:
			best = other
			best_px = distance_px
	return best


## Why `giver` may not hand one unit of slot `slot` to `to` now, or OK. `departed`: the giver
## rides a crossing (nothing changes hands at sea, as nothing is used there). `reach_px`: how far apart
## the two may stand (a throw, `Toss`, reaches farther than an arm).
static func check(giver: PlayerBody, slot: int, to: PlayerBody, departed: bool, reach_px: float = PlayerBody.HOLD_REACH_PX) -> Reason:
	if giver == null or giver.meters.dead or giver.meters.downed or giver.meters.last_stand or giver.captive:
		return Reason.DOWN
	if departed:
		return Reason.AT_SEA
	var item := ItemUser.item_at(giver, slot)
	if item == null:
		return Reason.EMPTY
	if to == null or to == giver or not can_receive(to):
		return Reason.NO_RECEIVER
	if giver.global_position.distance_to(to.global_position) > reach_px:
		return Reason.OUT_OF_REACH
	if item.tags.has(DataEnums.ItemTag.KEEPSAKE):
		return Reason.KEEPSAKE
	if drinks_now(giver, slot, to):
		return Reason.OK
	match to.inventory.room_for(giver.inventory.slots[slot].item_id):
		Inventory.Room.ROOM_OK:
			return Reason.OK
		Inventory.Room.TOO_HEAVY:
			return Reason.TOO_HEAVY
	return Reason.FULL


## la-cama-de-verdad: whether `to`, thirsty and with no room for the cup in slot `slot`, drinks it from `giver`'s hand
## instead of being refused it, as somebody with a full bag does at a well (BagRoom.sip). sin-llamada: thirsty enough
## for all of it: a friend at 98 swallowed the last cup you wanted them to carry.
static func drinks_now(giver: PlayerBody, slot: int, to: PlayerBody) -> bool:
	var item := ItemUser.item_at(giver, slot)
	if item == null or to == null or not giver.inventory.slots[slot].bundle.is_empty() or to.inventory.room_for(item.id) == Inventory.Room.ROOM_OK:
		return false
	var drink: ItemUseData = BagRoom.sip_of(item.id, to)
	if drink == null or drink.time_s > SIP_MAX_S:
		return false
	var quenches: float = 0.0
	for effect: EffectData in drink.effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.THIRST:
			quenches += effect.amount
	return quenches > 0.0 and to.meters.thirst + quenches <= SurvivalMeters.MAX_VALUE


## Host: `to` drinks what `drinks_now` says. The item's id, or &"" when nothing was drunk.
static func sip(giver: PlayerBody, slot: int, to: PlayerBody) -> StringName:
	if not drinks_now(giver, slot, to):
		return &""
	var id: StringName = giver.inventory.slots[slot].item_id
	if not BagRoom.sip(id, to):
		return &""
	giver.inventory.spend_use(slot)
	return id


## Host: moves one unit of `giver`'s slot `slot` to `to`. Returns the item's id, or &"" when
## nothing moved. The caller has run `check`.
static func give(giver: PlayerBody, slot: int, to: PlayerBody) -> StringName:
	var item := ItemUser.item_at(giver, slot)
	if item == null or to == null:
		return &""
	return item.id if giver.inventory.hand_unit(slot, to.inventory) else &""


## The refusal line for `reason`, naming the receiver where the line does.
static func refusal_line(reason: Reason, receiver_name: String, words: HudText, locale: String = Habla.locale) -> String:
	var line: String = words.refusal(REFUSAL_KEYS.get(reason, NOT_NOW_KEY), locale)
	return line % receiver_name if line.contains("%s") else line


## coop-hands "Who needs it more": the teammate a drink or a meal would serve better than `body`,
## or null. `action` goes on `body` and raises thirst or hunger at once; `body`'s own meter is over
## the tuning's `nudge_own_above`, and the teammate (alive and in play, standing or downed) is
## within `nudge_radius_tiles` with that meter under `nudge_teammate_below`: the neediest one.
## Nothing is refused: the HUD only says so.
static func needier(body: PlayerBody, action: ItemUseData, session: CoopSession, tuning: PartyTuning) -> PlayerBody:
	if body == null or action == null or session == null or tuning == null:
		return null
	var best: PlayerBody = null
	var best_value: float = INF
	for meter: DataEnums.Meter in [DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER]:
		if not raises(action, meter) or body.meters.value(meter) <= tuning.nudge_own_above:
			continue
		for peer_id: int in session.peer_ids():
			var other := session.body(peer_id)
			if other == null or other == body or other.meters.dead or other.left_island or other.taken or _cut_off(other):
				continue
			if body.global_position.distance_to(other.global_position) > tuning.nudge_radius_tiles * PlayerBody.TILE_SIZE:
				continue
			var value: float = other.meters.value(meter)
			if value < tuning.nudge_teammate_below and value < best_value:
				best = other
				best_value = value
	return best


## Whether `action` puts `meter` up at once.
static func raises(action: ItemUseData, meter: DataEnums.Meter) -> bool:
	for effect: EffectData in action.effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == meter and effect.amount > 0.0 and effect.delay_s <= 0.0 and effect.duration_s <= 0.0:
			return true
	return false
