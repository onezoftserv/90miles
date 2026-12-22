extends GutTest
## pelos-ganados: the hairs and hats an install wins, 1 player offline: a hat put on in a run is Tu
## pinta's from the run's end on, a lifetime count wins the others, only what is won is offered, the
## secret cay's hat is never hinted at, and a won head is drawn whole on both bodies.

var settings_path: String = UserTmp.path("test_pelos_ganados.cfg")


func before_each() -> void:
	_wipe()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	Habla.set_locale("es")
	_wipe()


func _wipe() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _perfil() -> Perfil:
	return Perfil.load_from(Perfil.path_beside(settings_path))


func test_each_head_to_win_is_whole_named_and_composes_on_both_bodies() -> void:
	assert_gte(Pinta.won_parts().size(), 5)
	var base := BodyArt.standard().look_for_slot(0)
	for part: LookPart in Pinta.won_parts():
		assert_eq(part.problems(), PackedStringArray(), part.id)
		assert_eq(part.figure, &"", "%s fits every player's body" % part.id)
		assert_false(part.name_es.is_empty() or part.name_en.is_empty(), part.id)
		assert_lte(part.name_es.length(), 20, "%s fits its row" % part.id)
		assert_true(part.won_by_item.is_empty() or GameState.content.has_entry(&"items", part.won_by_item), "%s names a real item" % part.id)
		for body: StringName in Pinta.BODIES:
			var pinta: String = Pinta.make(body, 1, part.id)
			assert_eq(Pinta.checked(pinta), pinta, "the host takes it")
			assert_lte(pinta.length(), Pinta.MAX_LENGTH)
			assert_eq(LookComposer.compose(Pinta.apply(base, pinta)).fallbacks.size(), 0, pinta)


func test_only_what_is_won_is_offered_and_the_words_name_it() -> void:
	var perfil := _perfil()
	assert_eq(Estrenos.offered(perfil), Pinta.HAIRS, "a fresh install: the eight")
	perfil.looks.append("hair_yarey")
	assert_true(perfil.save())
	var again := _perfil()
	assert_eq(again.looks, PackedStringArray(["hair_yarey"]), "kept by the install")
	var hairs := Estrenos.offered(again)
	assert_eq(hairs.size(), 9)
	var worn: String = Pinta.stepped("body_man:0:hair_7", 2, 1, hairs)
	assert_eq(worn, "body_man:0:hair_yarey", "after the eighth")
	assert_eq(Pinta.stepped(worn, 2, 1, hairs), "body_man:0:hair_0", "and round")
	assert_eq(Pinta.stepped(worn, 1, 1, hairs), "body_man:1:hair_yarey", "another row keeps it")
	assert_eq(Pinta.words(worn)[2], "Sombrero de yarey")
	Habla.set_locale("en")
	assert_eq(Pinta.words(worn)[2], "Yarey hat")


func test_the_counts_win_the_others_once() -> void:
	var perfil := _perfil()
	var none: Dictionary[StringName, bool] = {}
	assert_eq(Estrenos.newly_won(perfil, none).size(), 0)
	perfil.landings = 1
	perfil.runs = 5
	perfil.add_count(Perfil.STOOD_UP_COUNT, 3)
	var ids: Array[StringName] = []
	for part: LookPart in Estrenos.newly_won(perfil, none):
		ids.append(part.id)
	assert_eq(ids, [&"hair_barba", &"hair_espendru", &"hair_gorra_roja"] as Array[StringName])
	assert_eq(Estrenos.newly_won(perfil, none).size(), 0, "never twice")


func test_the_window_says_there_is_something_to_win_but_never_the_secret_hat() -> void:
	var perfil := _perfil()
	assert_true(Estrenos.left_to_win(perfil))
	for part: LookPart in Pinta.won_parts():
		if part.id != &"hair_cinta_roja":
			perfil.looks.append(String(part.id))
	assert_false(Estrenos.left_to_win(perfil), "with only the secret one left nothing is said")
	perfil.save()
	var screen := (load("res://scenes/shell/pinta_screen.tscn") as PackedScene).instantiate() as PintaScreen
	add_child_autofree(screen)
	var settings := GameSettings.new(settings_path)
	screen.ask(settings)
	assert_false(screen.note.text.contains(PintaScreen.TO_WIN_NOTE))
	for i: int in Estrenos.offered(perfil).size():
		screen.step(2, 1)
		assert_ne(Pinta.hair_of(settings.pinta), &"hair_cinta_roja")


func test_solo_a_hat_put_on_in_a_run_is_won_when_it_ends() -> void:
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(2)
	var body := shell.session.body(CoopSession.HOST_ID)
	PeopleRig.empty_hands(body)
	body.inventory.add(&"straw_hat", 1)
	var slot: int = body.inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == &"straw_hat")
	var flag: StringName = Pinta.worn_flag(&"straw_hat")
	assert_false(shell.session.run_record.has_flag(flag), "in the bag it wins nothing")
	assert_true(ItemUser.use(body, slot, 0, null))
	assert_true(shell.session.run_record.has_flag(flag))
	var summary := RunSummary.new()
	summary.flags = shell.session.run_record.flags.duplicate()
	RecuerdosKeeper.of(shell.session).close_run(summary)
	assert_eq(summary.prize_names(RunPrize.Kind.LOOK), ["Sombrero de yarey"] as Array[String], "the summary names it")
	assert_true(Estrenos.offered(_perfil()).has(&"hair_yarey"), "Tu pinta offers it from now on")
