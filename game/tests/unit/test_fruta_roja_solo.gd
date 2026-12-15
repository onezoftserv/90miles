extends GutTest
## fruta-roja with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on the real sandbar: the island grows its unknown plants, each showing only its run's look
## on the ground and in its prompt; in the bag the strip slot, the card and the item line show the
## look and ask; the first bite names it for good (the notice row says so, the strip and the card
## turn to the real thing); the profile keeps it and the next run starts knowing it, unsaid. A Médico
## names a plant lying nearby by sight.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NONI: StringName = &"noni"
const TILE: float = 16.0
const SIGHT_WAIT_S: float = 2.0

var settings_path: String = UserTmp.path("test_fruta_roja_solo_settings.cfg")


func before_each() -> void:
	_forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(background: StringName) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	_hold(shell)
	return shell


func _hold(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false


# A second run from the title, in the same shell.
func _again(shell: GameShell) -> void:
	shell.back_to_title()
	(shell.screen as TitleScreen).solo_requested.emit()
	_hold(shell)


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# The unknown plants lying on the island.
func _lying(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var lying := node as WorldItem
		if lying != null and not lying.is_queued_for_deletion() and PlantLooks.is_plant(_item(lying.item_id)):
			found.append(lying)
	return found


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_solo_a_plant_shows_its_look_until_a_bite_names_it_and_the_next_run_knows_it() -> void:
	var shell := _shell(&"pescador")
	await wait_process_frames(2)
	var session: CoopSession = shell.session
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var body := session.body(1)
	var names := IdentifyKeeper.find(session)
	assert_not_null(names, "the session keeps the identify game")
	if names == null:
		return
	assert_eq(names.looks, PlantLooks.draw(7), "the looks are the run seed's")
	# The sandbar grows its plants; each shows only its look, on the ground and in its prompt.
	var lying := _lying(shell)
	# dunas-largas: a paraje may hold an unknown plant of its own (the monte's wild tobacco), laid as
	# one of the dressed layout's pick-ups; the island grows 3 or 4 more on cells no pick-up takes.
	var taken: Dictionary[Vector2i, bool] = {}
	for pickup: Dictionary in shell.island.built.pickups:
		taken[pickup["cell"]] = true
	var grown: Array[WorldItem] = lying.filter(func(plant: WorldItem) -> bool: return not taken.has(Vector2i(floori(plant.position.x / TILE), floori(plant.position.y / TILE))))
	assert_between(grown.size(), 3, 4, "the sandbar grows 3 or 4 unknown plants")
	for plant: WorldItem in lying:
		var look: PlantLook = names.look_of(plant.item_id)
		assert_not_null(look, "%s has a look" % plant.item_id)
		if look == null:
			continue
		assert_eq(plant.prompt_target(body, "es"), look.name_es, "%s's prompt names its look" % plant.item_id)
		assert_eq((plant.look as WorldItemLook).icon.texture, look.sprite, "%s lies drawn as its look" % plant.item_id)
	# In the bag: the strip, the card and the item line show the look and ask.
	var noni_look: PlantLook = names.look_of(NONI)
	assert_false(names.knows(NONI), "nothing named at the start")
	body.inventory.add(NONI, 2)
	var slot: int = _slot_of(body, NONI)
	var strip: InventoryStrip = shell.hud.strip
	strip.select(slot)
	await wait_process_frames(1)
	assert_eq(strip.slot_view(slot).icon.texture, noni_look.sprite, "the strip shows the look")
	var card: String = strip.card_text(slot).text()
	assert_true(card.begins_with(noni_look.name_es), card)
	assert_true(card.contains("Comer: ¿?"), "the card asks: %s" % card)
	assert_false(card.contains("Noni"), "and does not name it: %s" % card)
	assert_true(strip.item_line.text.begins_with(noni_look.name_es), "the item line names the look: %s" % strip.item_line.text)
	assert_eq(strip.notice.rest_text(), "¿Qué hará? Pa' saberlo hay que probar.", "and asks what it does")
	# The first bite names it for the party, and the notice row says so.
	body.meters.set_value(DataEnums.Meter.HUNGER, 50.0)
	session.use_item(slot, 0, 0)
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(NONI), 1, "one eaten")
	assert_true(names.knows(NONI), "the bite names it")
	var said: String = "%s: ¡era noni!" % noni_look.name_es
	assert_eq(shell.hud.identify_watch.last_line, said)
	assert_true(shell.hud.notice.has_line(said), "on the notice row")
	assert_eq(strip.slot_view(slot).icon.texture, _item(NONI).sprite, "the strip shows the noni")
	assert_true(strip.card_text(slot).text().begins_with("Noni"), "the card names it")
	# The run ends: the profile keeps it, and the next run starts knowing it, unsaid.
	LibretaKeeper.of(session).close_run(RunSummary.new())
	assert_true(Perfil.load_from(Perfil.path_beside(settings_path)).plants.has("noni"), "the profile keeps it")
	_again(shell)
	await wait_process_frames(2)
	var next := IdentifyKeeper.find(shell.session)
	assert_not_null(next)
	if next == null:
		return
	assert_ne(next, names, "a new run, a new keeper")
	assert_true(next.knows(NONI), "the next run starts knowing it")
	assert_eq(shell.hud.identify_watch.last_line, "", "and nobody says it again")
	assert_eq(PlantLooks.shown_name(_item(NONI), shell.session.body(1)), "Noni")


func test_solo_a_named_plant_stays_named_on_the_next_island() -> void:
	var shell := _shell(&"pescador")
	await wait_process_frames(2)
	var session: CoopSession = shell.session
	var names := IdentifyKeeper.find(session)
	assert_not_null(names)
	if names == null:
		return
	var looks_before: Dictionary[StringName, StringName] = names.looks.duplicate()
	assert_true(names.identify(NONI), "the noni is named on the sandbar")
	var heard: Array[StringName] = []
	names.identified.connect(func(item_id: StringName, _said: bool) -> void: heard.append(item_id))
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(3)
	assert_eq(shell.travel.island.layout.id, &"coast_cay", "the party crossed to the coast cay")
	assert_eq(IdentifyKeeper.find(session), names, "the identify game crosses with the party")
	assert_true(names.knows(NONI), "the noni is still named")
	assert_eq(names.looks, looks_before, "the run's looks stay")
	assert_eq(PlantLooks.shown_name(_item(NONI), session.body(1)), "Noni")
	assert_true(names.identify(&"guanabana"), "a plant named on the next island")
	assert_eq(heard, [&"guanabana"] as Array[StringName], "is heard as before")
	assert_eq(shell.hud.identify_watch.last_line, "%s: ¡era guanábana!" % names.look_of(&"guanabana").name_es, "and said on the notice row")


func test_solo_a_medico_names_a_plant_on_the_way() -> void:
	var shell := _shell(&"medico")
	await wait_process_frames(2)
	var session: CoopSession = shell.session
	var body := session.body(1)
	assert_eq(body.background_id, &"medico", "a Médico")
	var names := IdentifyKeeper.find(session)
	var target: WorldItem = null
	for plant: WorldItem in _lying(shell):
		if not names.knows(plant.item_id):
			target = plant
			break
	assert_not_null(target, "a plant not named yet")
	if target == null:
		return
	body.global_position = target.global_position + Vector2(TILE * 2.0, 0.0)
	var seen := func() -> bool: return names.knows(target.item_id)
	assert_true(await wait_until(seen, SIGHT_WAIT_S), "walking by, the Médico names it")
	assert_true(shell.hud.identify_watch.last_line.ends_with("!"), "and says so: %s" % shell.hud.identify_watch.last_line)
	assert_eq(target.prompt_target(body, "es"), _item(target.item_id).name_es, "it lies there by its name")
