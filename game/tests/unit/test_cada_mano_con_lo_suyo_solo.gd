extends GutTest
## cada-mano-con-lo-suyo (art-pass "Giving is seen") with exactly 1 player, offline (no hosting, no port, no second
## peer): what is given is seen in one place and is the thing that was given: what a companion asked for though it
## came out of the bag, the meat in the mouth of the dog that carries it off, and the arm that starts stretched out.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const YUNIOR: StringName = &"yunior"
const CHARGER: StringName = &"cargador_solar"
const FISH: StringName = &"fish_raw"
const RUN_SEED: int = 7
const STEP_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_cada_mano_con_lo_suyo_solo_settings.cfg")
var shell: GameShell
var me: PlayerBody


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	RunSave.enabled = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))


func _open() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.island.with_creatures = false
	me = shell.session.body(1)
	me.player_input.enabled = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


# Puts one `id` in the bag; the slot it went to.
func _bag(id: StringName) -> int:
	me.inventory.add(id, 1)
	for index: int in me.inventory.slots.size():
		if me.inventory.slots[index].item_id == id:
			return index
	return -1


func _given() -> StringName:
	var gift: Giving.Gift = Giving.of(shell.session).gift_of(1)
	return gift.item_id if gift != null else &""


func test_alone_what_a_companion_asked_for_is_seen_though_it_was_in_the_bag() -> void:
	_open()
	var keeper := NpcKeeper.of(shell.session)
	var talk := keeper.talk_of(YUNIOR)
	assert_eq(talk.quest.item_taken(), CHARGER, "his favour says what it takes")
	keeper.companions._join(YUNIOR, me.global_position + Vector2(16.0, 0.0))
	var mate := keeper.companions.body_of(YUNIOR)
	me.global_position = mate.global_position + Vector2(8.0, 0.0)
	# Known already, so nothing comes before the favour.
	me.held_slot = -1
	mate.interactable.use(me)
	keeper.panel.close()
	assert_eq(_given(), &"", "talk is only talk")
	assert_gt(_bag(CHARGER), -1)
	me.held_slot = _bag(&"machete")
	mate.interactable.use(me)
	keeper.panel.close()
	assert_eq(me.inventory.count_id(CHARGER), 0, "he has it")
	assert_eq(_given(), CHARGER, "and that is what was seen in the hand, not the machete")
	assert_eq(Giving.of(shell.session).gift_of(1).low, false, "he stands")


func test_alone_what_a_companion_asked_for_is_seen_once_when_it_was_in_the_hand() -> void:
	_open()
	var keeper := NpcKeeper.of(shell.session)
	keeper.talk_of(YUNIOR)
	keeper.companions._join(YUNIOR, me.global_position + Vector2(16.0, 0.0))
	var mate := keeper.companions.body_of(YUNIOR)
	me.global_position = mate.global_position + Vector2(8.0, 0.0)
	me.held_slot = _bag(CHARGER)
	mate.interactable.use(me)
	keeper.panel.close()
	assert_eq(me.inventory.count_id(CHARGER), 0)
	assert_eq(_given(), CHARGER)


func test_alone_the_meat_a_wild_dog_carries_off_is_in_its_mouth_and_not_in_the_hand() -> void:
	_open()
	var rig := CreatureRig.make(self)
	var dog := rig.creature(&"perro_jibaro", Vector2i(2, 2))
	me.set_physics_process(false)
	me.global_position = dog.global_position + Vector2(14.0, 0.0)
	me.held_slot = _bag(FISH)
	assert_true(Feeding.feed(dog, me))
	assert_eq(me.inventory.count_id(FISH), 0)
	assert_eq([dog.haul, dog.haul_count], [FISH, 1], "it took it in its mouth")
	assert_eq(_given(), &"", "so the hand holds nothing out")
	# The stray eats it where it stands: that one is seen in the hand, as before.
	var stray := rig.creature(&"stray_dog", Vector2i(2, 6))
	me.global_position = stray.global_position + Vector2(14.0, 0.0)
	me.held_slot = _bag(FISH)
	assert_true(Feeding.feed(stray, me))
	assert_eq(stray.haul_count, 0)
	assert_eq(_given(), FISH)
	assert_true(Giving.of(shell.session).gift_of(1).low, "on a knee beside it")


func test_alone_the_arm_is_out_from_the_first_moment() -> void:
	_open()
	var look := me.get_node(^"Look") as PlayerLook
	look.set_process(false)
	Giving.handed(me, me.global_position + Vector2(14.0, 0.0), &"canned_food")
	var out: int = 0
	var steps: int = roundi(Giving.HANDED_S / STEP_S) - 1
	for i: int in steps:
		look.step(STEP_S)
		if i == 0:
			assert_true(look.hands.offered.visible)
			assert_true(look.hands.offered.reaches(), "out at once")
		if look.hands.offered.reaches():
			out += 1
	assert_gt(out, 0)
	assert_lt(out, steps, "and it comes back on the beat")
