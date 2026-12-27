class_name CompanionNeed
extends RefCounted
## companion-badge: what a companion needs from the party now, worked out on each peer from the
## state it holds, most urgent first: gone; fled into the water from a squad (tania); an active
## status that keeps it on the island (tomas: he asks to stay); an active status that means it must
## be carried on a crossing and that nothing cures (hasta-en-balsa); an active status an item cures; an active status a night's rest cures
## (yusnavy: his arm); thirst at or under the tuning's line; hunger at or under its line (la-jama);
## health at or under its line; out of its daily pills (alfredo); frightened by a fire at night
## (el-chino); a dry flask (papo); else nothing.

enum Kind {
	NONE,
	GONE,
	CARRY,
	CURE,
	WATER,
	HURT,
	FIRE,
	FLASK,
	## yusnavy: a status that only a night's rest cures (his arm). Appended; ranked after CURE.
	REST,
	## tania: fled into the water from a squad; someone must fetch her. Appended; ranked after GONE.
	FLED,
	## alfredo: out of its daily doses (his pills); the next dawn costs it health. Appended; ranked
	## after HURT.
	DOSE,
	## tomas: asks to stay on the last island; a talk insists he comes. Appended; ranked after FLED.
	STAY,
	## la-jama: hunger at or under the tuning's line. Appended; ranked after WATER, before HURT.
	FOOD,
}


## The need of `state`; `block` is the NPC's companion data (null: no statuses are known).
static func of(state: CompanionState, block: CompanionData, tuning: CompanionBadgeTuning) -> Kind:
	if state == null:
		return Kind.NONE
	if not state.alive:
		return Kind.GONE
	if state.fled:
		return Kind.FLED
	var cure: bool = false
	var rest: bool = false
	for status: CompanionStatusData in active_statuses(state, block):
		if status.stays_behind:
			return Kind.STAY
	for status: CompanionStatusData in active_statuses(state, block):
		# hasta-en-balsa: what cures it is said first; that it cannot swim, its own words and the launch prompt say.
		if status.carried_on_crossings and status.cure_item_ids.is_empty():
			return Kind.CARRY
		cure = cure or not status.cure_item_ids.is_empty()
		rest = rest or status.cured_by_night_rest
	if cure:
		return Kind.CURE
	if rest:
		return Kind.REST
	if state.has_meters and state.thirst <= tuning.thirst_need_at:
		return Kind.WATER
	if state.has_meters and state.hunger <= tuning.hunger_need_at:
		return Kind.FOOD
	if state.has_meters and state.health_share() * 100.0 <= tuning.health_need_at:
		return Kind.HURT
	if state.out_of_doses():
		return Kind.DOSE
	if state.afraid:
		return Kind.FIRE
	if state.flask_empty():
		return Kind.FLASK
	return Kind.NONE


## The definitions of `state`'s active statuses that `block` knows, in the state's order.
static func active_statuses(state: CompanionState, block: CompanionData) -> Array[CompanionStatusData]:
	var active: Array[CompanionStatusData] = []
	if state == null or block == null:
		return active
	for id: StringName in state.statuses:
		for status: CompanionStatusData in block.statuses:
			if status != null and status.id == id:
				active.append(status)
				break
	return active


## The items that cure the first curable active status, or none.
static func cure_items(state: CompanionState, block: CompanionData) -> Array[StringName]:
	for status: CompanionStatusData in active_statuses(state, block):
		if not status.cure_item_ids.is_empty():
			return status.cure_item_ids.duplicate()
	return [] as Array[StringName]


## The badge's need line in `locale`: "Tiene sed", "Pide Sábila" (the cure's item names), "".
static func line(state: CompanionState, block: CompanionData, tuning: CompanionBadgeTuning, locale: String = Habla.locale) -> String:
	match of(state, block, tuning):
		Kind.GONE:
			return tuning.word(&"gone", locale)
		Kind.CARRY:
			return tuning.word(&"carry", locale)
		Kind.CURE:
			var names := PackedStringArray()
			for id: StringName in cure_items(state, block):
				var item_name: String = HudText.item_name(id, locale)
				if not item_name.is_empty():
					names.append(item_name.to_lower())
			return tuning.word(&"cure", locale) % ", ".join(names) if not names.is_empty() else tuning.word(&"hurt", locale)
		Kind.WATER:
			return tuning.word(&"water", locale)
		Kind.FOOD:
			return tuning.word(&"food", locale)
		Kind.HURT:
			return tuning.word(&"hurt", locale)
		Kind.FIRE:
			return tuning.word(&"fire", locale)
		Kind.FLASK:
			return tuning.word(&"flask", locale)
		Kind.REST:
			return tuning.word(&"rest", locale)
		Kind.FLED:
			return tuning.word(&"fled", locale)
		Kind.DOSE:
			return tuning.word(&"dose", locale)
		Kind.STAY:
			return tuning.word(&"stay", locale)
	return ""
