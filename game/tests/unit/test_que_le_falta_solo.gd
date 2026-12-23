extends GutTest
## que-le-falta with exactly 1 player, offline: a use that waits for something else in the bag names it, the
## sail board says it waits for the breeze, and no item of the game answers a bare "Ahora no se puede".

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")

var session: CoopSession
var body: PlayerBody
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)


func after_each() -> void:
	NetManager.leave()


## What the strip answers to the use key with one `id` alone in the bag; "" when it may be used.
func _answer(id: StringName, also: Array[StringName] = []) -> String:
	for i: int in body.inventory.slots.size():
		body.inventory.take_whole(i)
	body.inventory.add(id, 1)
	for other: StringName in also:
		body.inventory.add(other, 1)
	var plan := UsePlan.choose(body, 0, session)
	var reason: ItemUser.Reason = hud.strip.use_reason(plan, 0)
	return "" if reason == ItemUser.Reason.OK else hud.strip.refusal_line(reason, 0, plan.use_index, plan.target)


func test_the_sugar_asks_for_its_cup_of_water() -> void:
	assert_eq(_answer(&"azucar"), "Te falta: vaso de agua de lluvia.")
	assert_eq(_answer(&"azucar", [&"rain_cup"] as Array[StringName]), "", "and with it, it is stirred")


func test_the_salt_names_every_catch_it_keeps() -> void:
	assert_eq(_answer(&"salt"), "Te falta: pescado crudo, o langosta, o cangrejo crudo.")


func test_the_drum_names_only_what_is_still_missing() -> void:
	assert_eq(_answer(&"bidon"), "Te falta: chismosa seca, o madera de la costa y trapo.")
	assert_eq(_answer(&"bidon", [&"cloth"] as Array[StringName]), "Te falta: chismosa seca, o madera de la costa.")


func test_the_sail_board_waits_for_the_breeze() -> void:
	assert_string_contains(_answer(&"tabla_vela"), "brisa")
	# Where the island has no way out for a board, there is nothing to wait for.
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	assert_eq(_answer(&"tabla_vela"), "Aquí eso no sirve de na'.")
	routes.offered.append(GameState.content.get_entry(&"routes", &"tabla") as RouteData)
	assert_string_contains(_answer(&"tabla_vela"), "brisa")


func test_no_item_answers_a_bare_not_now() -> void:
	var bare: PackedStringArray = []
	var not_now: String = hud.strip.text.refusal(&"not_now", Habla.locale)
	for id: StringName in GameState.content.list_ids(&"items"):
		if _answer(id) == not_now:
			bare.append(String(id))
	assert_eq(bare, PackedStringArray(), "each says what it waits for")


# --- a use that leaves the island ---

func test_a_use_that_leaves_the_island_says_so_and_is_held() -> void:
	var said: Dictionary[StringName, String] = {&"binoculars": "Irse a nado", &"tabla_vela": "Zarpar"}
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		for use: ItemUseData in item.uses:
			if not use.effects.any(func(effect: EffectData) -> bool: return effect.kind == EffectData.Kind.START_ROUTE):
				continue
			assert_eq(hud.strip.text.slot_use_verb(use, null, "es"), said.get(id, "?"), "%s says where it takes you" % id)
			assert_gte(use.time_s, 1.0, "%s: it takes time, so a slip can be stopped" % id)
			said.erase(id)
	assert_eq(said.size(), 0, "both")


# --- the soaked manual ---

func test_the_manual_says_what_it_is_and_what_it_lacks() -> void:
	var built := IslandLayout.build(COAST_CAY)
	session.terrain = built.terrain
	var keeper := ManualPuzzle.new()
	keeper.name = ManualPuzzle.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 99)
	assert_eq(keeper.pages.size(), 3)
	keeper.stand.interacted.emit(body)
	assert_eq(_note(), "Un manual de nudos hecho sopa. Le faltan 3 hojas: el viento las regó por el cayo.")
	keeper.pages[1].interacted.emit(body)
	assert_eq(_note(), "Una hoja de un manual de nudos, mojá pero se lee. Faltan 2.")
	keeper.pages[0].interacted.emit(body)
	assert_eq(_note(), "Una hoja de un manual de nudos, mojá pero se lee. Falta una na' más.")
	keeper.stand.interacted.emit(body)
	assert_string_contains(_note(), "Le falta una hoja na' más")
	keeper.pages[2].interacted.emit(body)
	assert_string_contains(_note(), "Era la última hoja.", "and it says where to go with them")
	assert_eq(keeper.sent_count, 0, "alone nothing is sent")


func _note() -> String:
	for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
		var note := node as NoteLabel
		if note != null and note.session == session and note.visible:
			return note.label.text
	return ""
