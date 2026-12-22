extends GutTest
## fruta-roja, with exactly 1 player, offline (no hosting, no port, no second peer): the looks are
## data and the run draws them from its seed (fixed looks first, no two plants of a group alike); the
## session's keeper holds the looks and what the party knows; an unknown plant shows only its look
## (name, icon, a card that tells nothing, an item line that asks) and is never "nothing to do";
## a finished use, a touch that burns, a sale, an IDENTIFY_ITEM effect, the Médico's and the
## ex-militar's sight name a plant; the notice row says it once; the profile keeps it and the host
## brings it back unsaid. The sight check is run by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TILE: float = 16.0
const FRUITS: Array[StringName] = [&"manzanillo", &"noni", &"jaguey", &"guanabana", &"hicaco", &"uva_caleta_unripe"]
const PLANTS: Array[StringName] = [&"guanabana", &"guao", &"hicaco", &"hongo_playa", &"jaguey", &"manzanillo", &"noni", &"tabaco_silvestre", &"uva_caleta_unripe"]

var session: CoopSession
var me: PlayerBody
var keeper: IdentifyKeeper
var tuning: IdentifyTuning = IdentifyTuning.standard()
var _profile_path: String = ""


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.world_state = {"run_seed": 7}
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	keeper = IdentifyKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.draw_looks(true)


func after_each() -> void:
	NetManager.leave()
	if not _profile_path.is_empty() and FileAccess.file_exists(_profile_path):
		DirAccess.remove_absolute(_profile_path)


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _card(id: StringName) -> String:
	var slot: int = _slot_of(id)
	var held: InventorySlot = me.inventory.slots[slot] if slot >= 0 else null
	return ItemCardText.build(_item(id), held, me, load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning, HudText.load_default()).text()


# --- the looks ---------------------------------------------------------------------------------

func test_the_looks_are_data() -> void:
	assert_not_null(tuning, "identify_tuning.tres loads")
	assert_eq(tuning.looks.size(), 15)
	var ids: Array[StringName] = []
	for look: PlantLook in tuning.looks:
		assert_false(look.id in ids, "%s once" % look.id)
		ids.append(look.id)
		assert_not_null(look.sprite, "%s has its icon" % look.id)
		assert_eq(look.sprite.get_size(), Vector2(16, 16), "%s is 16x16" % look.id)
		assert_false(look.name_es.is_empty() or look.name_en.is_empty(), "%s is named in both languages" % look.id)
		assert_ne(look.group, ItemData.IdentifyGroup.NONE, "%s belongs to a group" % look.id)
	assert_eq(tuning.look(&"fruta_verde").group, ItemData.IdentifyGroup.FRUTA, "the manchineel's look is a fruit")
	for group: ItemData.IdentifyGroup in PlantLooks.GROUPS:
		var members: int = PlantLooks.plants().filter(func(item: ItemData) -> bool: return item.identify_group == group).size()
		assert_gt(tuning.looks_of(group).size(), members, "group %d has more looks than plants" % group)


func test_the_nine_plants_play() -> void:
	var ids: Array[StringName] = []
	for item: ItemData in PlantLooks.plants():
		ids.append(item.id)
		assert_true(item.tags.has(DataEnums.ItemTag.UNKNOWN), "%s carries the unknown tag" % item.id)
	assert_eq(ids, PLANTS, "in id order")
	assert_false(PlantLooks.is_plant(_item(&"aloe")), "sábila is always known")
	assert_false(PlantLooks.is_plant(_item(&"coco")))


func test_the_draw_is_the_seeds_and_keeps_a_group_apart() -> void:
	var first: Dictionary[StringName, StringName] = PlantLooks.draw(7)
	assert_eq(first, PlantLooks.draw(7), "same seed, same looks")
	assert_eq(first.size(), PLANTS.size(), "every plant has a look")
	for group: ItemData.IdentifyGroup in PlantLooks.GROUPS:
		var seen: Array[StringName] = []
		for item: ItemData in PlantLooks.plants():
			if item.identify_group != group:
				continue
			var look: PlantLook = tuning.look(first[item.id])
			assert_not_null(look, "%s's look is in the table" % item.id)
			assert_eq(look.group, group, "%s looks like its own group" % item.id)
			assert_false(first[item.id] in seen, "%s shares no look in its group" % item.id)
			seen.append(first[item.id])
	var varied: bool = false
	for run_seed: int in range(1, 30):
		var drawn: Dictionary[StringName, StringName] = PlantLooks.draw(run_seed)
		assert_eq(drawn[&"manzanillo"], &"fruta_verde", "the manchineel is always the green fruit")
		for id: StringName in drawn:
			if id != &"manzanillo":
				assert_ne(drawn[id], &"fruta_verde", "%s never takes the manchineel's look" % id)
		varied = varied or drawn[&"noni"] != first[&"noni"]
	assert_true(varied, "the looks change from run to run")
	assert_eq(PlantLooks.group_seed(7, ItemData.IdentifyGroup.FRUTA), "7|looks|fruta".sha256_text().substr(0, 15).hex_to_int(), "SHA-256 dice")


# --- the keeper and what shows -------------------------------------------------------------------

func test_the_session_keeps_the_runs_looks() -> void:
	assert_not_null(session.get_node_or_null(^"IdentifyKeeper"), "the session makes its keeper")
	assert_eq(keeper.looks, PlantLooks.draw(7), "drawn from the session's run seed")
	assert_true(keeper.known.is_empty(), "nothing known at the start")
	assert_false(keeper.knows(&"noni"))
	assert_true(keeper.knows(&"coco"), "a plain item is always known")


func test_an_unknown_plant_shows_only_its_look() -> void:
	me.inventory.add(&"noni", 2)
	var noni := _item(&"noni")
	var look: PlantLook = keeper.look_of(&"noni")
	assert_not_null(look)
	assert_true(PlantLooks.hides(noni, me))
	assert_eq(PlantLooks.shown_name(noni, me), look.name_es)
	assert_eq(PlantLooks.shown_name(noni, me, "en"), look.name_en)
	assert_eq(PlantLooks.shown_icon(noni, me), look.sprite)
	assert_eq(PlantLooks.name_of(&"noni", session), look.name_es)
	assert_true(keeper.identify(&"noni"))
	assert_false(PlantLooks.hides(noni, me))
	assert_eq(PlantLooks.shown_name(noni, me), noni.name_es, "named: its own name")
	assert_eq(PlantLooks.shown_icon(noni, me), noni.sprite)
	assert_false(PlantLooks.hides(_item(&"coco"), me), "a plain item shows itself")
	var loose := Node.new()
	add_child_autofree(loose)
	assert_false(PlantLooks.hides(_item(&"jaguey"), loose), "under no session every item is itself")


func test_the_card_of_an_unknown_plant_tells_nothing() -> void:
	me.inventory.add(&"manzanillo", 1)
	var card: String = _card(&"manzanillo")
	assert_true(card.begins_with("Fruta verde"), card)
	assert_true(card.contains("Comer: ¿?"), "its verb, what it does unknown: %s" % card)
	assert_true(card.contains("Ni idea de qué es"), "the unknown note")
	# la-ficha-entera: the note itself says "comida o veneno", whole now; the rest must not name either.
	# Where a row breaks depends on the letters, so the rows are joined by one space each.
	var whole: String = " ".join(card.split("\n", false)).replace("   ", " ")
	var rest: String = whole.replace("Ni idea de qué es: comida o veneno", "")
	assert_ne(rest, whole, "the note is whole: %s" % card)
	for word: String in ["Salud", "Sed", "veneno", "manzanita", "Manzanillo"]:
		assert_false(rest.contains(word), "no %s on the card: %s" % [word, card])
	keeper.identify(&"manzanillo")
	var named: String = _card(&"manzanillo")
	assert_true(named.begins_with("Manzanillo"), named)
	assert_true(named.contains("Salud"), "named, it says what it does: %s" % named)
	assert_false(named.contains("Ni idea de qué es"), named)


func test_the_card_of_the_guao_does_not_tell_its_touch() -> void:
	me.inventory.add(&"guao", 1)
	var card: String = _card(&"guao")
	assert_false(card.contains("Ojo al cogerlo") or card.contains("quemadura"), card)


func test_an_unknown_plant_is_never_nothing_to_do() -> void:
	me.inventory.add(&"jaguey", 2)
	for meter: DataEnums.Meter in [DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.HEALTH]:
		me.meters.set_value(meter, 100.0)
	assert_eq(ItemUser.check(me, _slot_of(&"jaguey"), 0), ItemUser.Reason.OK, "eating it is the test")
	keeper.identify(&"jaguey", false)
	assert_eq(ItemUser.check(me, _slot_of(&"jaguey"), 0), ItemUser.Reason.NOTHING_TO_DO, "named, a full belly refuses it")


func test_the_item_line_asks_and_nobody_needs_it_more() -> void:
	var words := HudText.load_default()
	assert_eq(words.line(&"unknown_effect"), "¿Qué hará? Pa' saberlo hay que probar.")
	assert_false(words.line(&"unknown_effect", "en").is_empty())
	assert_false(words.line(&"plant_named").is_empty())


# --- what names a plant ----------------------------------------------------------------------------

func test_a_finished_use_names_it_once_and_says_it() -> void:
	watch_signals(keeper)
	me.inventory.add(&"noni", 2)
	assert_true(ItemUser.use(me, _slot_of(&"noni"), 0))
	assert_true(keeper.knows(&"noni"), "the first bite names it")
	assert_signal_emitted_with_parameters(keeper, "identified", [&"noni", true])
	assert_eq(PlantLooks.shown_name(_item(&"noni"), me), "Noni", "the second shows its name")
	me.meters.set_value(DataEnums.Meter.HUNGER, 50.0)
	assert_true(ItemUser.use(me, _slot_of(&"noni"), 0))
	assert_signal_emit_count(keeper, "identified", 1, "named once")


func test_the_manchineel_named_by_its_poison() -> void:
	me.inventory.add(&"manzanillo", 1)
	var before: float = me.meters.health
	assert_true(ItemUser.use(me, _slot_of(&"manzanillo"), 0))
	assert_true(keeper.knows(&"manzanillo"))
	for i: int in 61:
		me.meters.tick(1.0, me._meter_context())
	assert_gt(before - me.meters.health, 40.0, "its poison takes its health: %s" % me.meters.health)


func test_the_guao_names_itself_with_its_burn() -> void:
	var lying := session.spawn_pickup(&"guao", 1, me.position + Vector2(4.0, 0.0))
	lying.interactable.use(me)
	assert_eq(me.inventory.count_id(&"guao"), 1, "picked up")
	assert_true(me.meters.has_status(DataEnums.Status.SUNBURN), "it burns")
	assert_true(keeper.knows(&"guao"), "the touch names it")


func test_a_plain_pickup_names_nothing() -> void:
	var lying := session.spawn_pickup(&"noni", 1, me.position + Vector2(4.0, 0.0))
	lying.interactable.use(me)
	assert_eq(me.inventory.count_id(&"noni"), 1)
	assert_false(keeper.knows(&"noni"), "picking up a fruit tells nothing")


func test_an_identify_item_effect_names_it() -> void:
	var effect := EffectData.new()
	effect.kind = EffectData.Kind.IDENTIFY_ITEM
	effect.ref_id = &"hongo_playa"
	EffectApplier.apply(effect, me, null)
	assert_true(keeper.knows(&"hongo_playa"))
	assert_true(EffectApplier.INTERPRETED.has(EffectData.Kind.IDENTIFY_ITEM))
	assert_eq(EffectLine.HANDLED, EffectApplier.INTERPRETED, "the effect line knows the same kinds")


func test_the_medico_names_on_sight() -> void:
	me.background_id = &"medico"
	var near := session.spawn_pickup(&"jaguey", 1, me.position + Vector2(2.0 * TILE, 0.0))
	var far := session.spawn_pickup(&"hicaco", 1, me.position + Vector2(6.0 * TILE, 0.0))
	me.inventory.add(&"noni", 1)
	keeper.check_sight()
	assert_true(keeper.knows(&"jaguey"), "within 3 tiles")
	assert_false(keeper.knows(&"hicaco"), "6 tiles off")
	assert_true(keeper.knows(&"noni"), "in their own bag")
	assert_true(is_instance_valid(near) and is_instance_valid(far))


func test_the_ex_militar_knows_the_tobacco_only() -> void:
	me.background_id = &"ex_militar"
	session.spawn_pickup(&"tabaco_silvestre", 1, me.position + Vector2(TILE, 0.0))
	session.spawn_pickup(&"noni", 1, me.position + Vector2(0.0, TILE))
	keeper.check_sight()
	assert_true(keeper.knows(&"tabaco_silvestre"))
	assert_false(keeper.knows(&"noni"))


func test_nobody_else_names_by_sight() -> void:
	me.background_id = &"pescador"
	session.spawn_pickup(&"noni", 1, me.position + Vector2(TILE, 0.0))
	me.inventory.add(&"jaguey", 1)
	keeper.check_sight()
	assert_true(keeper.known.is_empty())


func test_the_sight_check_runs_on_its_own_clock() -> void:
	me.background_id = &"medico"
	me.inventory.add(&"noni", 1)
	keeper.step(0.0)
	assert_true(keeper.knows(&"noni"), "the first step checks")
	me.inventory.add(&"jaguey", 1)
	keeper.step(0.2)
	assert_false(keeper.knows(&"jaguey"), "not before check_s")
	keeper.step(0.31)
	assert_true(keeper.knows(&"jaguey"))


func test_the_medico_carries_the_perk() -> void:
	var medico := GameState.content.get_entry(&"backgrounds", &"medico") as BackgroundData
	assert_true(medico.perks.has(DataEnums.Perk.IDENTIFIES_UNKNOWN_PLANTS))
	assert_eq(_item(&"tabaco_silvestre").identified_on_sight_by, [&"ex_militar"] as Array[StringName])


func test_a_client_side_call_names_nothing() -> void:
	assert_false(keeper.identify(&"coco"), "no plant")
	assert_true(keeper.identify(&"noni"))
	assert_false(keeper.identify(&"noni"), "already known")


# --- said, kept, brought ---------------------------------------------------------------------------

func test_the_notice_line() -> void:
	var look := tuning.look(&"fruta_roja")
	assert_eq(IdentifyWatch.line_for(_item(&"noni"), look, HudText.load_default()), "Fruta roja: ¡era noni!")
	assert_eq(IdentifyWatch.line_for(_item(&"hongo_playa"), tuning.look(&"hongo_blanco"), HudText.load_default(), "en"), "White mushroom: it was beach mushroom!")


func test_the_watch_says_news_and_not_the_carry() -> void:
	var row := (load("res://scenes/ui/hud_notice.tscn") as PackedScene).instantiate() as HudNotice
	add_child_autofree(row)
	var watch := IdentifyWatch.new()
	add_child_autofree(watch)
	watch.bind(session, row)
	keeper.bring(PackedStringArray(["jaguey"]))
	assert_eq(watch.last_line, "", "a profile's plants are not said")
	keeper.identify(&"noni")
	assert_true(watch.last_line.ends_with("¡era noni!"), watch.last_line)


func test_the_profile_keeps_plants_and_the_host_brings_them_back_unsaid() -> void:
	_profile_path = UserTmp.path("test_fruta_roja_perfil.cfg")
	var perfil := Perfil.new(_profile_path)
	assert_eq(perfil.keep_plants(PackedStringArray(["manzanillo", "noni", "noni"])), 2)
	assert_true(perfil.save())
	var read := Perfil.load_from(_profile_path)
	assert_eq(read.plants, PackedStringArray(["manzanillo", "noni"]))
	watch_signals(keeper)
	assert_eq(keeper.bring(PackedStringArray(["manzanillo", "coco", "not_an_item", "noni"])), 2, "plants only")
	assert_true(keeper.knows(&"manzanillo") and keeper.knows(&"noni"))
	assert_signal_emitted_with_parameters(keeper, "identified", [&"noni", false])
	var many := PackedStringArray()
	for i: int in 40:
		many.append("x%d" % i)
	read.keep_plants(many)
	assert_eq(read.plants.size(), Perfil.MAX_PLANTS, "bounded")
