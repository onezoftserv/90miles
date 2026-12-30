class_name ItemUser
extends RefCounted
## Uses an item from a slot (crafting-inventory "Using items"): checks every condition of the
## ItemUseData, applies its effects in order, spends a use. A failed check changes nothing.
## The use's time_s is for whoever drives the action (the UI holds the button); the effects
## here apply at once, on the host.

## Why a use would be refused (inventory-hud design D5), shared by the host and the HUD. The
## item's own reasons follow `use`'s checks in their order (EMPTY, NO_USE, NOT_TARGETABLE,
## TARGET_DEAD, NOT_DOWNED_TARGET, CONDITION, then NOTHING_TO_DO); the acting player's are DOWN,
## AT_SEA and OUT_OF_REACH. lo-armado-cumple: a flare that would fall in the water (FLARE_LOST) or where
## as many burn already as may (FLARES_ENOUGH), and a lamp set down in the water (LIGHT_WATER). OK:
## nothing stands in the way. NOTHING_TO_DO (damage-feedback,
## crafting-inventory "A use that changes nothing is refused"): no effect would change anything for
## whoever it goes on (UseOutcome.changes_nothing) and the item leaves no remainder.
enum Reason {
	OK,
	EMPTY,
	NO_USE,
	NOT_TARGETABLE,
	TARGET_DEAD,
	NOT_DOWNED_TARGET,
	CONDITION,
	DOWN,
	AT_SEA,
	OUT_OF_REACH,
	NOTHING_TO_DO,
	FLARE_LOST,
	FLARES_ENOUGH,
	LIGHT_WATER,
}


## Returns whether the use happened. `target` is a teammate for a can_target_others use; null
## means the user themself. A use that revives needs a target who is downed or in a last stand.
static func use(actor: PlayerBody, slot_index: int, use_index: int, target: PlayerBody = null) -> bool:
	if check(actor, slot_index, use_index, target) != Reason.OK:
		return false
	var slot := actor.inventory.slots[slot_index]
	var item := item_at(actor, slot_index)
	# salpreso: food that is pasado or podrido gives less, and podrido harms.
	var action: ItemUseData = Spoilage.action_for(item.uses[use_index], Spoilage.state(item, slot))
	var subject: PlayerBody = target if target != null else actor
	# jaba-amarra: opening a sealed bundle brings out what fits; the bundle goes when it is empty.
	if Jaba.opens(action):
		return Jaba.open(actor.inventory, slot_index) > 0
	# equipment: putting an item on or taking it off spends nothing and has no effects of its own.
	if Equipo.wears(action):
		var done: bool = Equipo.toggle(actor.inventory, slot_index)
		_note_worn(actor, slot_index)
		return done
	# la-leccion: holding Caridad's charts up to the night sky spends nothing and has no effects of its
	# own; her lesson's role, listening to the session, opens the sky for the user (or says why not).
	if looks_up(action):
		var session := CoopSession.of(actor)
		if session != null:
			session.looked_up.emit(actor)
		return true
	# el-diario-y-el-sobre: reading a found text spends nothing and has no effects of its own; the
	# run's reading (Lectura), listening to the session, picks its pages, gives the first read's Ánimo
	# and shows the pages to the reader alone.
	if reads_text(action, item):
		var reading_session := CoopSession.of(actor)
		if reading_session != null:
			reading_session.text_read.emit(actor, item.id)
			Fechorias.tally(actor, Fechorias.Deed.READ)
		return true
	# el-domino: dealing the dominoes spends nothing and has no effects of its own; the island's game,
	# listening to the session, seats the table round the dealer (or says why not).
	if deals(action):
		var dealing_session := CoopSession.of(actor)
		if dealing_session != null:
			dealing_session.dealt.emit(actor)
		return true
	_spend_consumed_tools(action, actor)
	# la-practica: a medicine gives more health in practised hands, a medicine used is Medicina
	# practice, and so is standing someone up.
	var medicine: bool = item.tags.has(DataEnums.ItemTag.MEDICINE)
	var was_down: bool = subject.meters.downed or subject.meters.last_stand
	# efecto-entero: each roll group of the use is rolled once (the beach mushroom: visions or a meal).
	for effect: EffectData in EffectApplier.rolled(action.effects, actor, item.id):
		EffectApplier.apply(_practised(effect, actor) if medicine else effect, actor, subject, item.id)
	if action_revives(action) and was_down and not (subject.meters.downed or subject.meters.last_stand or subject.meters.dead):
		Practica.award(actor, DataEnums.Skill.MEDICINE, PracticaTuning.REVIVE)
		# los-nombretes: whoever drinks in their own last stand picked nobody up.
		if subject != actor:
			Fechorias.tally(actor, Fechorias.Deed.RAISED)
	elif medicine:
		Practica.award(actor, DataEnums.Skill.MEDICINE, PracticaTuning.HEAL)
	if action.action == ItemUseData.UseAction.EAT:
		Fechorias.tally(subject, Fechorias.Deed.ATE)
	if action.spends_use and item.durability > 0:
		actor.inventory.spend_use(actor.inventory.slots.find(slot))
	elif action.spends_use:
		# lo-de-la-mano: the stack that was used, never a fresher one of the same item elsewhere.
		actor.inventory.take_from_slot(actor.inventory.slots.find(slot), 1)
	# fruta-roja (crafting-inventory "What names a plant"): a finished use of an unknown plant names
	# it for the party.
	if PlantLooks.is_plant(item):
		IdentifyKeeper.name_for(actor, item.id)
	return true


## la-leccion: whether `action` is held up to the night sky (LOOK_UP: Caridad's charts).
static func looks_up(action: ItemUseData) -> bool:
	return action != null and action.action == ItemUseData.UseAction.LOOK_UP


## el-domino: whether `action` deals the dominoes (DEAL).
static func deals(action: ItemUseData) -> bool:
	return action != null and action.action == ItemUseData.UseAction.DEAL


## el-cofre-del-capitan: whether `action` lays something in the sun to charge (CHARGE: the solar charger).
static func charges(action: ItemUseData) -> bool:
	return action != null and action.action == ItemUseData.UseAction.CHARGE


## el-diario-y-el-sobre: whether `action` of `item` reads a found text (a READ use of a TextData).
static func reads_text(action: ItemUseData, item: ItemData) -> bool:
	return action != null and item is TextData and action.action == ItemUseData.UseAction.READ


## Why `use` would refuse this use, or OK: `use`'s own checks, in its order (the slot and its
## item, the use, who it may go on, a dead subject, a reviving use on someone standing, then the
## use's conditions). It changes nothing, so the HUD runs it on the state its peer sees.
static func check(actor: PlayerBody, slot_index: int, use_index: int, target: PlayerBody = null) -> Reason:
	var item := item_at(actor, slot_index)
	if item == null:
		return Reason.EMPTY
	if use_index < 0 or use_index >= item.uses.size():
		return Reason.NO_USE
	var action: ItemUseData = item.uses[use_index]
	var subject: PlayerBody = target if target != null else actor
	if subject != actor and not action.can_target_others:
		return Reason.NOT_TARGETABLE
	if subject.meters.dead:
		return Reason.TARGET_DEAD
	if action_revives(action) and not (subject.meters.downed or subject.meters.last_stand):
		return Reason.NOT_DOWNED_TARGET
	if not ConditionCheck.all_hold(action.conditions, actor) or _clouded(action, actor) != null:
		return Reason.CONDITION
	# jaba-amarra: a bundle opens only while something inside has somewhere to go.
	if Jaba.opens(action):
		return Reason.OK if actor.inventory.bundle_room(slot_index) > 0 else Reason.NOTHING_TO_DO
	# equipment: only an item with an equip slot is put on (and taking it off always changes it).
	if Equipo.wears(action):
		# el-cinto: a belt whose pockets hold what fits nowhere else stays on.
		if actor.inventory.pockets_full(slot_index):
			return Reason.NOTHING_TO_DO
		return Reason.OK if item.equip_slot != ItemData.EquipSlot.NONE else Reason.NOTHING_TO_DO
	# el-diario-y-el-sobre: a found text with pages can always be read again; one with none shows nothing.
	if reads_text(action, item):
		return Reason.OK if not (item as TextData).entries.is_empty() else Reason.NOTHING_TO_DO
	# lo-armado-cumple: a light that would go nowhere stays in the hand.
	var light: Reason = light_reason(action, actor)
	if light != Reason.OK:
		return light
	# An item that leaves a remainder (a conch's horn) always gives something. fruta-roja: an unknown
	# plant the party does not know is never "nothing to do": eating it is the test, and a refusal
	# at full meters would tell a safe fruit from the manchineel.
	if not actor.inventory.leaves_remainder(item) and not PlantLooks.hides(item, actor) and UseOutcome.changes_nothing(action, actor, target):
		return Reason.NOTHING_TO_DO
	return Reason.OK


## lo-armado-cumple: why the light `action` throws or sets down would go nowhere from where `actor` stands
## now (LightKeeper.decoy_reason), or OK: also for a use with no light in it.
static func light_reason(action: ItemUseData, actor: PlayerBody) -> Reason:
	for effect: EffectData in action.effects:
		if effect.kind != EffectData.Kind.DECOY:
			continue
		var reason: Reason = LightKeeper.decoy_reason(effect, actor)
		if reason != Reason.OK:
			return reason
	return Reason.OK


## The first condition of the use at `slot_index`/`use_index` that does not hold for `actor`
## (what a CONDITION refusal is about), or null.
static func failed_condition(actor: PlayerBody, slot_index: int, use_index: int) -> ConditionData:
	var item := item_at(actor, slot_index)
	if item == null or use_index < 0 or use_index >= item.uses.size():
		return null
	var failing: ConditionData = ConditionCheck.first_failing(item.uses[use_index].conditions, actor)
	return failing if failing != null else _clouded(item.uses[use_index], actor)


# lo-que-dice-la-regla: under a norte's grey sky there is no sun to charge by, as there is none for a still, though the
# weather is still a calm one: the clear sky that `action` asks for, or null when it asks for none or has it.
static func _clouded(action: ItemUseData, actor: PlayerBody) -> ConditionData:
	if not charges(action) or actor == null or not actor.is_inside_tree():
		return null
	var session: CoopSession = CoopSession.of(actor)
	if session == null or session.sky == null or not NorteTuning.standard().clouds(session.sky.norte):
		return null
	for condition: ConditionData in action.conditions:
		if condition.kind == ConditionData.Kind.WEATHER_IS_CLEAR and not condition.negate:
			return condition
	return null


## The item in `actor`'s slot `slot_index`, or null for an empty or missing slot.
static func item_at(actor: PlayerBody, slot_index: int) -> ItemData:
	if actor == null or slot_index < 0 or slot_index >= actor.inventory.slots.size():
		return null
	var slot := actor.inventory.slots[slot_index]
	return actor.inventory.item_for(slot.item_id) if not slot.is_empty() else null


## Whether the use at `slot_index`/`use_index` of `actor`'s inventory stands someone up.
static func revives(actor: PlayerBody, slot_index: int, use_index: int) -> bool:
	var item := item_at(actor, slot_index)
	if item == null or use_index < 0 or use_index >= item.uses.size():
		return false
	return action_revives(item.uses[use_index])


## Whether `action` stands someone up (it has a REVIVE effect).
static func action_revives(action: ItemUseData) -> bool:
	for effect: EffectData in action.effects:
		if effect.kind == EffectData.Kind.REVIVE:
			return true
	return false


# la-practica: `effect` as `actor`'s Medicina gives it: a health gain grows by the level's share (a
# copy; the item's file is never changed), anything else is the effect itself.
static func _practised(effect: EffectData, actor: PlayerBody) -> EffectData:
	var factor: float = Practica.healing_factor(actor)
	if factor == 1.0 or effect.kind != EffectData.Kind.METER_ADD or effect.meter != DataEnums.Meter.HEALTH or effect.amount <= 0.0:
		return effect
	var grown := effect.duplicate() as EffectData
	grown.amount = effect.amount * factor
	return grown


## lo-que-dice-la-tarjeta (crafting-inventory "What opens a can"): the use of `item` on oneself that shows
## what opens it, when none can be had without a tool (the can); null when one asks for no tool (a coconut
## is cracked on a rock) and for no item. The pot and a companion's meal ask for what the hand does.
static func opened_use(item: ItemData) -> ItemUseData:
	var opened: ItemUseData = null
	for action: ItemUseData in item.uses if item != null else ([] as Array[ItemUseData]):
		if action == null or action.can_target_others:
			continue
		if not action.conditions.any(_asks_for_a_tool):
			return null
		if opened == null:
			opened = action
	return opened


## The tool `actor` is missing to open `item`, or NONE: they carry one, or it takes none.
static func missing_opener(item: ItemData, actor: PlayerBody) -> DataEnums.Capability:
	var opened: ItemUseData = opened_use(item)
	if opened == null or actor == null:
		return DataEnums.Capability.NONE
	for condition: ConditionData in opened.conditions:
		if _asks_for_a_tool(condition) and actor.inventory.capability_slot(condition.capability) < 0:
			return condition.capability
	return DataEnums.Capability.NONE


## Host: one unit (one use of an item with uses) leaves slot `index` of `actor`'s bag for the pot or for
## a companion to eat, as if `actor` had it: what opens it wears, and what it leaves (the empty can, the
## conch's shell) is theirs, unless `leaves` is false (the pot can still give the can back). Returns
## whether it left.
static func hand_over_one(actor: PlayerBody, index: int, leaves: bool = true) -> bool:
	var item := item_at(actor, index)
	if item == null or missing_opener(item, actor) != DataEnums.Capability.NONE:
		return false
	var opened: ItemUseData = opened_use(item)
	if opened != null:
		_spend_consumed_tools(opened, actor)
	if item.durability <= 0:
		return actor.inventory.take_from_slot(index, 1) == 1
	actor.inventory.spend_use(index, leaves)
	return true


static func _asks_for_a_tool(condition: ConditionData) -> bool:
	return condition != null and condition.kind == ConditionData.Kind.HAS_CAPABILITY and not condition.negate


# A HAS_CAPABILITY condition with consume spends one use of the tool that satisfied it.
static func _spend_consumed_tools(action: ItemUseData, actor: PlayerBody) -> void:
	for condition: ConditionData in action.conditions:
		if _asks_for_a_tool(condition) and condition.consume:
			actor.inventory.spend_use(actor.inventory.capability_slot(condition.capability))


# pelos-ganados, host: the run remembers each item anyone of the party put on, by a flag every peer holds.
static func _note_worn(actor: PlayerBody, slot_index: int) -> void:
	var slot := actor.inventory.slots[slot_index]
	var session := CoopSession.of(actor)
	if session != null and not slot.is_empty() and slot.worn:
		session.run_record.set_flag(Pinta.worn_flag(slot.item_id))
