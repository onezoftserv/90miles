extends GutTest
## cada-cosa-su-nombre: points are points, the level is the sea's help, and each is called the same on the summary
## and on the Recuerdos page; a full bank says so, and with every boost bought the points name what they buy. With
## exactly 1 player, offline.

const RECUERDOS: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")

var perfil_path: String = UserTmp.path("test_cada_cosa_su_nombre.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


# A profile with every boost bought and `points` in the bank.
func _veteran(points: int) -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	perfil.puntos = points
	perfil.runs = 5
	perfil.landings = 4
	return perfil


func _told(perfil: Perfil, earned: int) -> RunSummary:
	var made := RunSummary.new()
	made.points_earned = earned
	made.count_points(perfil)
	return made


func _page(perfil: Perfil) -> RecuerdosScreen:
	var page := RECUERDOS.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	return page


## A first landing pays 6 points and leaves the level at 0: nothing on either page calls both by one name.
func test_solo_points_and_the_seas_help_have_a_name_each() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 2
	perfil.landings = 1
	perfil.puntos = 6
	var made := _told(perfil, 6)
	made.experiencia_before = 2
	made.experiencia_after = 0
	made.has_landed = true
	var said: String = "\n".join(SummaryScreen.won_lines(made))
	assert_string_contains(said, "Puntos: +6 (tienes 6). Gástalos en Recuerdos.")
	assert_string_contains(said, "Ayuda del mar: 0 (antes 2). Llegaste")
	var page := _page(perfil)
	assert_eq(page.points.text, "Puntos: 6")
	assert_string_starts_with(page.level.text, "Ayuda del mar: 0 de 8.")
	for words: String in [said, page.level.text, page.points.text]:
		assert_false("xperiencia" in words, words)
		assert_false("Nivel" in words, words)


## A first run that ends on the first island banks one point, and the cheapest boost costs two.
func test_solo_points_that_buy_nothing_yet_are_saved_up() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 1
	perfil.puntos = 1
	assert_false(Puntos.can_spend(perfil))
	assert_string_contains(SummaryScreen.points_line(_told(perfil, 1)), "Puntos: +1 (tienes 1). Ve juntando: en Recuerdos lo más barato vale 2.")
	perfil.puntos = 2
	assert_string_contains(SummaryScreen.points_line(_told(perfil, 1)), "Gástalos en Recuerdos.")
	for boost: StringName in [&"aguante", &"pomo", &"soga"] as Array[StringName]:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	assert_string_contains(SummaryScreen.points_line(_told(perfil, 1)), "lo más barato vale %d." % Puntos.tuning().cost[&"cuero"])


## With every boost bought it is the raft's prices that count, and a boost given back is weighed against them.
func test_solo_points_that_name_no_raft_yet_are_saved_up_too() -> void:
	var perfil := _veteran(2)
	perfil.raft_wares.append(String(LaBalsa.wares().names[0].id))
	assert_false(RaftShop.can_start(perfil), "the page is not new")
	assert_string_ends_with(SummaryScreen.points_line(_told(perfil, 2)), "Puntos: +2 (tienes 2). Ve juntando: en Recuerdos lo más barato vale 3.")
	assert_eq(_page(perfil).points.text, "Puntos: 2. Ve juntando pa' la balsa.")
	perfil.puntos = 3
	assert_string_ends_with(SummaryScreen.points_line(_told(perfil, 2)), "Gástalos en Recuerdos.")
	assert_eq(_page(perfil).points.text, "Puntos: 3. Gástalos en la balsa.")
	perfil.boost_ranks.erase("chispa")
	assert_gt(Puntos.tuning().cost[&"chispa"], 3)
	assert_eq(Puntos.cheapest(perfil), 3, "a name costs less than the boost given back")
	assert_eq(RaftShop.cheapest(null), 0)
	for ware: RaftWare in LaBalsa.wares().all():
		perfil.raft_wares.append(String(ware.id))
	assert_eq(RaftShop.cheapest(perfil), 0, "nothing left there")


func test_solo_a_player_who_landed_is_not_told_the_sea_has_not_eased_yet() -> void:
	assert_string_contains(RecuerdosScreen.easing_text(0), "El mar todavía no te afloja nada.")
	assert_eq(RecuerdosScreen.easing_text(0, true), "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles. Si lo dejas a medias, se queda igual. En partida ajena cuenta la ayuda de quien hospeda.")
	var perfil := _veteran(0)
	assert_false("todavía" in _page(perfil).level.text)


func test_solo_with_every_boost_bought_the_summary_still_says_what_came_in() -> void:
	var made := _told(_veteran(9), 6)
	var said: String = SummaryScreen.points_line(made)
	assert_string_starts_with(said, "Puntos: +6 (tienes 9). Te alcanza pa' ponerle a la balsa «")
	assert_eq(SummaryScreen.mark_of(said, made), &"points")


func test_solo_a_full_bank_says_so_and_names_what_it_buys() -> void:
	var full: int = Puntos.tuning().max_banked
	var perfil := _veteran(full)
	assert_string_starts_with(SummaryScreen.points_line(_told(perfil, 3)), "Puntos: +3 (tienes %d y no caben más). Te alcanza" % full)
	assert_string_starts_with(SummaryScreen.points_line(_told(perfil, 0)), "Puntos: tienes %d y no caben más. Te alcanza" % full)
	assert_eq(_page(perfil).points.text, "Puntos: %d. No caben más: gástalos en la balsa." % full)
	perfil.boost_ranks.clear()
	assert_eq(_page(perfil).points.text, "Puntos: %d. No caben más." % full)
	Habla.set_locale("en")
	perfil = _veteran(full)
	assert_string_contains(SummaryScreen.points_line(_told(perfil, 0)), "no room for more. That's enough to name your raft \"")


## Another name each run, always one the bank pays for, and never one already bought.
func test_solo_the_name_is_one_they_can_buy_tonight() -> void:
	var perfil := _veteran(3)
	var names: Array[RaftWare] = LaBalsa.wares().names
	var said: Dictionary[String, bool] = {}
	for i: int in names.size():
		perfil.runs = i
		said[RaftShop.name_in_reach(perfil)] = true
	assert_eq(said.size(), names.size())
	perfil.raft_wares.append(String(names[0].id))
	for i: int in names.size():
		perfil.runs = i
		assert_ne(RaftShop.name_in_reach(perfil), names[0].name_es)
	perfil.raft_wares.clear()
	perfil.puntos = 1
	assert_eq(RaftShop.name_in_reach(perfil), "")
	assert_eq(SummaryScreen.points_line(_told(perfil, 1)), "Puntos: +1 (tienes 1). " + SummaryScreen.POINTS_RAFT)
	perfil.boost_ranks.clear()
	perfil.puntos = 9
	assert_eq(RaftShop.name_in_reach(perfil), "", "the raft's page is closed while a boost is left")


## Back from Recuerdos: what is left, and the raft no more once something was bought for it.
func test_solo_back_from_buying_a_name() -> void:
	var perfil := _veteran(9)
	var made := _told(perfil, 6)
	assert_true(RaftShop.press(perfil, LaBalsa.wares().names[0].id))
	made.count_points_left(perfil)
	assert_eq(SummaryScreen.points_line(made), "Puntos: te quedan %d." % perfil.puntos)


func test_solo_what_was_learned_is_said_in_whole_words() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 3
	perfil.carried_xp[int(DataEnums.Skill.BUILDING)] = 100000
	var page := _page(perfil)
	assert_string_contains(page.record.text, "Lo aprendido: Construcción ")
