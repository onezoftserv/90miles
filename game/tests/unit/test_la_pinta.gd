extends GutTest
## la-pinta (specs/ui-shell "Tu pinta", specs/art-pass "A picked look"): the pinta string's rules,
## the setting, the window, and the look a body with a pinta is drawn in.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0)]
const TIMEOUT_S: float = 5.0

var settings_path: String = UserTmp.path("test_la_pinta.cfg")
var net: NetHarness = null


func after_each() -> void:
	Habla.set_locale("es")
	if net != null:
		net.teardown()
		net = null
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func test_a_pinta_is_three_parts_from_the_lists_or_nothing() -> void:
	assert_eq(Pinta.make(&"body_woman", 1, &"hair_3"), "body_woman:1:hair_3")
	assert_eq(Pinta.checked("body_woman:1:hair_3"), "body_woman:1:hair_3")
	for bad: String in ["", "body_woman:3:hair_3", "body_woman:-1:hair_3", "body_dog:0:hair_0", "body_man:0:hair_papo", "body_man:0", "body_man:x:hair_0", "body_man:0:hair_0::extra", "body_man:0:outfit_uniform"]:
		assert_eq(Pinta.checked(bad), "", bad)
	assert_eq(Pinta.body_of("body_woman:2:hair_7"), &"body_woman")
	assert_eq(Pinta.skin_of("body_woman:2:hair_7"), 2)
	assert_eq(Pinta.hair_of("body_woman:2:hair_7"), &"hair_7")
	assert_eq(Pinta.hair_of("nonsense"), &"")


func test_the_companions_heads_stay_theirs() -> void:
	for own: StringName in [&"hair_papo", &"hair_dayana", &"hair_el_chino", &"hair_cap"]:
		assert_false(Pinta.HAIRS.has(own), own)
	assert_eq(Pinta.checked("body_man:0:hair_papo"), "")


func test_each_row_steps_round_its_list() -> void:
	var pinta := Pinta.make(&"body_man", 2, &"hair_7")
	assert_eq(Pinta.stepped(pinta, 0, 1), "body_woman:2:hair_7")
	assert_eq(Pinta.stepped(pinta, 1, 1), "body_man:0:hair_7", "past moreno back to claro")
	assert_eq(Pinta.stepped(pinta, 2, 1), "body_man:2:hair_0", "past the last back to the first")
	assert_eq(Pinta.stepped(pinta, 2, -1), "body_man:2:hair_6")


func test_a_pinta_changes_body_skin_and_hair_and_the_cut_of_the_clothes() -> void:
	var base := BodyArt.standard().look_for_slot(0)
	var look := Pinta.apply(base, "body_woman:0:hair_5")
	assert_ne(look, base, "a new look; the slot's is never changed")
	assert_eq(look.body_id, &"body_woman")
	assert_eq(look.skin_row, 0)
	assert_eq(look.hair_id, &"hair_5")
	assert_eq(look.outfit_id, &"outfit_tee_saya", "the same clothes in a woman's cut (se-ve-el-cambio)")
	assert_eq(Pinta.apply(base, "body_man:0:hair_5").outfit_id, base.outfit_id, "a man keeps the seat's")
	assert_eq(Pinta.apply(base, ""), base, "no pinta: the slot's own look")
	assert_eq(Pinta.from_look(base), Pinta.make(base.body_id, base.skin_row, base.hair_id))
	var composed := LookComposer.compose(look)
	assert_not_null(composed.frames)
	assert_eq(composed.fallbacks.size(), 0, "every part exists")


func test_every_pinta_composes_with_no_missing_part() -> void:
	var base := BodyArt.standard().look_for_slot(0)
	for body: StringName in Pinta.BODIES:
		for hair: StringName in Pinta.HAIRS:
			var composed := LookComposer.compose(Pinta.apply(base, Pinta.make(body, 1, hair)))
			assert_eq(composed.fallbacks.size(), 0, "%s %s" % [body, hair])


func test_words_read_in_the_players_language() -> void:
	var pinta := "body_woman:1:hair_7"
	assert_eq(Pinta.words(pinta), PackedStringArray(["Mujer", "Trigueño", "Peinado 8"]))
	assert_eq(Pinta.words("body_man:0:hair_2")[2], "Peinado 3")
	Habla.set_locale("en")
	assert_eq(Pinta.words(pinta), PackedStringArray(["Woman", "Olive", "Hairstyle 8"]))


func test_the_setting_is_the_usual_look_on_a_fresh_install_and_is_checked() -> void:
	var fresh := GameSettings.load_from(settings_path)
	assert_eq(fresh.pinta, "")
	fresh.pinta = "body_woman:2:hair_1"
	fresh.save()
	assert_eq(GameSettings.load_from(settings_path).pinta, "body_woman:2:hair_1")
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("player", "pinta", "body_man:9:hair_1")
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).pinta, "", "a broken pinta reads as the usual look")


func test_the_window_steps_saves_and_goes_back_to_the_usual_look() -> void:
	var screen := (load("res://scenes/shell/pinta_screen.tscn") as PackedScene).instantiate() as PintaScreen
	add_child_autofree(screen)
	var settings := GameSettings.new(settings_path)
	screen.ask(settings)
	watch_signals(screen)
	assert_true(screen.slot_button.disabled, "already the usual look")
	var start: String = screen.shown_pinta()
	screen.step(0, 1)
	assert_eq(settings.pinta, "body_woman:2:hair_6", "%s, the other body with its usual hair (se-ve-el-cambio)" % start)
	assert_signal_emitted_with_parameters(screen, "changed", [settings.pinta])
	assert_eq(GameSettings.load_from(settings_path).pinta, settings.pinta, "saved at once")
	assert_false(screen.slot_button.disabled)
	assert_eq(screen.preview.sprite_frames, LookComposer.compose(Pinta.apply(BodyArt.standard().look_for_slot(0), settings.pinta)).frames, "the figure shows it")
	screen.use_slot_look()
	assert_eq(settings.pinta, "")
	assert_eq(GameSettings.load_from(settings_path).pinta, "")


func test_a_client_picks_in_the_lobby_and_every_peer_draws_it() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(func(session: CoopSession) -> void:
		session.spawn_points = SPAWNS.duplicate()
		session.local_name = "Yuni"
		session.local_pinta = "body_woman:0:hair_4", true, true)
	var papo := await net.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	var papo_id: int = net.peer_id(papo)
	assert_eq(host.pinta_of(papo_id), "", "joined with the usual look")
	papo.change_pinta("body_man:1:hair_7")
	assert_true(await wait_until(func() -> bool: return host.pinta_of(papo_id) == "body_man:1:hair_7", TIMEOUT_S), "the lobby change reaches the host")
	assert_true(host.begin_run())
	assert_true(await wait_until(func() -> bool: return papo.peer_ids().size() == 2, TIMEOUT_S))
	for session: CoopSession in [host, papo]:
		assert_eq(session.body(1).pinta, "body_woman:0:hair_4", "the host's look on every peer")
		assert_eq(session.body(papo_id).pinta, "body_man:1:hair_7", "the client's look on every peer")
	var look := host.body(papo_id).get_node(^"Look") as PlayerLook
	assert_not_null(look)
	look.step(0.0)
	assert_eq(look.look_data.hair_id, &"hair_7", "drawn with its hair")
	assert_eq(look.look_data.skin_row, 1)
	host.change_pinta("body_man:0:hair_0")
	assert_eq(host.pinta_of(1), "body_woman:0:hair_4", "in the run the look is fixed")
