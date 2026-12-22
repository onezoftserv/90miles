extends GutTest
## tool-verbs (player-movement "The tool in hand", inventory-hud "The prompt names the tool's
## verb"), with exactly 1 player, offline: the item in the selected slot decides the verb, the hold
## and the wear of an interaction, from the rows of tool_verbs.tres; with nothing that fits in hand
## the target's own verb stays as it was.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const C := DataEnums.Capability
const FRAME_S: float = 1.0 / 60.0

var session: CoopSession
var me: PlayerBody
var words: HudText


func before_each() -> void:
	NetManager.start_solo()
	words = HudText.load_default()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	me.meters.energy = 80.0


func after_each() -> void:
	NetManager.leave()


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _take_in_hand(item_id: StringName) -> int:
	me.inventory.add(item_id, 1)
	me.held_slot = _slot_of(item_id)
	return me.held_slot


func _palm(coconuts: int) -> Palm:
	var palm := PALM_SCENE.instantiate() as Palm
	palm.coconuts = coconuts
	var cost := EffectData.new()
	cost.meter = DataEnums.Meter.ENERGY
	cost.amount = -5.0
	palm.climb_effects = [cost] as Array[EffectData]
	session.add_child(palm)
	palm.position = me.position + Vector2(8.0, 0.0)
	return palm


func _lying(item_id: StringName, hold_s: float) -> WorldItem:
	var item := ITEM_SCENE.instantiate() as WorldItem
	item.item_id = item_id
	item.harvest_hold_s = hold_s
	session.add_child(item)
	item.position = me.position + Vector2(-8.0, 0.0)
	return item


func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(FRAME_S)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	me.advance(FRAME_S)


func _head(on: Interactable, locale: String = "es") -> String:
	return InteractPrompt.head_text(on, me, "E", words, locale)


# --- the table ----------------------------------------------------------------------------------

func test_the_table_ships_and_every_row_can_be_shown_and_done() -> void:
	var table := ToolVerbTable.standard()
	assert_gt(table.verbs.size(), 0)
	var kinds: Array[StringName] = []
	for verb: ToolVerb in table.verbs:
		assert_ne(verb.capability, C.NONE, "a row names what the tool must do")
		assert_false(verb.target_kind.is_empty())
		assert_true(verb.hold_time_s >= 0.0 or (verb.hold_factor > 0.0 and verb.hold_factor < 1.0), "a tool is quicker than hands")
		# A row that does another job (dig, knock down) wears; one that only makes the same job
		# quicker (prying a pick-up out; la-trocha-y-el-alicate: the pliers' repairs) never does.
		assert_eq(verb.wear, 0 if verb.target_kind in [&"harvest", &"repair"] else 1, String(verb.target_kind))
		if not verb.prompt_id.is_empty():
			assert_false(words.prompt_verb(verb.prompt_id, "es").is_empty(), "%s in Spanish" % verb.prompt_id)
			assert_false(words.prompt_verb(verb.prompt_id, "en").is_empty(), "%s in English" % verb.prompt_id)
		if not kinds.has(verb.target_kind):
			kinds.append(verb.target_kind)
		var carried: bool = false
		for id: StringName in GameState.content.list_ids(&"items"):
			var item := GameState.content.get_entry(&"items", id) as ItemData
			if item != null and item.capabilities.has(verb.capability):
				carried = true
		assert_true(carried, "some shipped item gives %s" % C.keys()[verb.capability])
	for kind: StringName in [&"buried_cache", &"palm", &"harvest", &"nail_plate", &"repair"]:
		assert_true(kinds.has(kind), String(kind))


func test_the_first_row_that_fits_wins_and_a_kind_with_no_row_takes_no_tool() -> void:
	var table := ToolVerbTable.new()
	var slow := ToolVerb.new()
	slow.target_kind = &"cosa"
	slow.capability = C.DIG
	slow.hold_time_s = 3.0
	var fast := ToolVerb.new()
	fast.target_kind = &"cosa"
	fast.capability = C.BURY_STASH
	fast.hold_time_s = 1.0
	table.verbs = [slow, fast] as Array[ToolVerb]
	_take_in_hand(&"shovel_oar")
	assert_eq(ToolVerbs.verb_for(&"cosa", 5.0, me, table), slow)
	assert_null(ToolVerbs.verb_for(&"otra", 5.0, me, table))
	assert_null(ToolVerbs.verb_for(&"", 5.0, me, table))


# --- the hand -----------------------------------------------------------------------------------

func test_a_body_with_no_strip_has_nothing_in_hand() -> void:
	me.inventory.add(&"machete", 1)
	assert_eq(me.held_slot, -1)
	assert_null(ToolVerbs.held_item(me))
	me.held_slot = 5
	assert_null(ToolVerbs.held_item(me), "an empty slot is no tool")
	me.held_slot = 99
	assert_null(ToolVerbs.held_item(me), "nor a slot that is not there")


func test_solo_the_strips_selection_is_the_hand_and_the_host_hears_it() -> void:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	me.inventory.add(&"coco", 1)
	me.inventory.add(&"machete", 1)
	hud.strip.select(_slot_of(&"machete"))
	hud.strip._process(FRAME_S)
	assert_eq(me.held_slot, _slot_of(&"machete"))
	assert_eq(ToolVerbs.held_item(me).id, &"machete")
	hud.strip.select(_slot_of(&"coco"))
	hud.strip._process(FRAME_S)
	assert_eq(ToolVerbs.held_item(me).id, &"coco")


func test_the_host_drops_a_slot_that_is_not_there() -> void:
	session.request_hold(3)
	assert_eq(me.held_slot, 3)
	session.request_hold(999)
	assert_eq(me.held_slot, 3)
	session.request_hold(-7)
	assert_eq(me.held_slot, 3)
	session.request_hold(-1)
	assert_eq(me.held_slot, -1, "-1 puts the tool away")


# --- the palm: the machete knocks the coconut down ----------------------------------------------

func test_solo_bare_handed_the_palm_is_climbed_as_before() -> void:
	var palm := _palm(2)
	assert_eq(_head(palm.interactable), "[E] Trepar la mata de coco")
	assert_eq(palm.interactable.hold_time_for(me), 2.0)
	_hold(2.0)
	assert_eq(me.inventory.count_id(&"coco"), 1)
	assert_almost_eq(me.meters.energy, 75.0, 0.5, "the climb costs")


func test_solo_the_machete_knocks_a_coconut_down_in_half_the_time_for_no_energy() -> void:
	var slot: int = _take_in_hand(&"machete")
	var uses: int = me.inventory.slots[slot].uses_left
	var palm := _palm(2)
	assert_eq(_head(palm.interactable), "[E] Tumbar coco de la mata")
	assert_eq(_head(palm.interactable, "en"), "[E] Knock a coconut off the palm")
	assert_eq(palm.interactable.hold_time_for(me), 1.0)
	var energy: float = me.meters.energy
	_hold(0.9)
	assert_eq(me.inventory.count_id(&"coco"), 0, "not before the hold")
	_hold(1.0)
	assert_eq(me.inventory.count_id(&"coco"), 1)
	assert_eq(palm.coconuts, 1)
	assert_almost_eq(me.meters.energy, energy, 0.5, "nobody climbed")
	assert_eq(me.inventory.slots[slot].uses_left, uses - 1, "the machete wears")


func test_solo_a_carried_machete_that_is_not_in_hand_changes_nothing() -> void:
	me.inventory.add(&"coco", 1)
	me.inventory.add(&"machete", 1)
	me.held_slot = _slot_of(&"coco")
	var palm := _palm(1)
	assert_eq(_head(palm.interactable), "[E] Trepar la mata de coco")
	assert_eq(palm.interactable.hold_time_for(me), 2.0)


# --- a pick-up that is work to get: the blade pries it out --------------------------------------

func test_solo_the_knife_halves_a_harvest_hold_and_does_not_wear() -> void:
	var slot: int = _take_in_hand(&"knife")
	var uses: int = me.inventory.slots[slot].uses_left
	var rope := _lying(&"rope", 4.0)
	assert_eq(_head(rope.interactable), "[E] Sacar Soga")
	assert_eq(rope.interactable.hold_time_for(me), 2.0)
	_hold(2.0)
	assert_eq(me.inventory.count_id(&"rope"), 1)
	assert_eq(me.inventory.slots[slot].uses_left, uses, "prying only makes the same job quicker: the item in hand never wears by surprise")


func test_solo_bare_handed_a_harvest_takes_its_whole_hold() -> void:
	var rope := _lying(&"rope", 4.0)
	assert_eq(_head(rope.interactable), "[E] Recoger Soga")
	_hold(2.0)
	assert_eq(me.inventory.count_id(&"rope"), 0)
	_hold(4.0)
	assert_eq(me.inventory.count_id(&"rope"), 1)


func test_solo_a_plain_pick_up_never_uses_the_tool() -> void:
	var slot: int = _take_in_hand(&"knife")
	var uses: int = me.inventory.slots[slot].uses_left
	var rope := _lying(&"rope", 0.0)
	assert_eq(_head(rope.interactable), "[E] Recoger Soga", "nothing to speed up, so the verb stays")
	assert_eq(rope.interactable.hold_time_for(me), 0.0)
	_hold(0.1)
	assert_eq(me.inventory.count_id(&"rope"), 1)
	assert_eq(me.inventory.slots[slot].uses_left, uses, "and the knife is not worn")


func test_a_tool_on_its_last_use_goes_and_the_verb_still_lands() -> void:
	var slot: int = _take_in_hand(&"machete")
	me.inventory.slots[slot].uses_left = 1
	var palm := _palm(1)
	_hold(1.0)
	assert_eq(me.inventory.count_id(&"coco"), 1)
	assert_eq(palm.coconuts, 0)
	assert_eq(me.inventory.count_id(&"machete"), 0, "the machete gave out on that swing")
	assert_null(ToolVerbs.held_item(me))
