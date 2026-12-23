extends GutTest
## los-recuerdos and la-herencia with a host and a client over ENet on localhost (real shells,
## ShellHarness): the client's profile sends its keepsakes, skill XP, taught recipes and boosts, and the
## host bounds and applies them to the client's player. The harness's shells share one scratch
## profile written for both (each shell has its own), wiped after.

var shells: ShellHarness
var perfil_paths: Array[String] = [Perfil.path_beside(UserTmp.path("test_shell_harness_host.cfg")), Perfil.path_beside(UserTmp.path("test_shell_harness_client1.cfg"))]


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()
	GameState.experiencia_level = 0
	_forget()


func _forget() -> void:
	for perfil_path: String in perfil_paths:
		if FileAccess.file_exists(perfil_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func test_the_host_applies_what_the_clients_profile_carries() -> void:
	for perfil_path: String in perfil_paths:
		_write(perfil_path)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_on_host.keepsake_ids.size() == 2), "the host equips the client's keepsakes")
	assert_eq(papo_on_host.inventory.count_id(&"medalla_caridad"), 1)
	assert_eq(papo_on_host.meters.free_revives, 1)
	assert_almost_eq(papo_on_host.meters.morale_drain_factor, 0.7, 0.0001)
	var practica := Practica.of(papo_on_host)
	assert_eq(practica.xp(DataEnums.Skill.BUILDING), 30, "999 carried is held to level 2 (la-medida)")
	# Re-pinned 2026-12-12 (oficio-cierto): the knot mend carries; an oficio's caulking does not.
	assert_true(Oficio.of(papo_on_host).has_learned(&"raft_amarre"))
	assert_false(Oficio.of(papo_on_host).has_learned(&"raft_calafateo"), "an oficio's recipe is passed over")
	assert_true(await shells.wait(func() -> bool: return papo_on_host.boosts_applied), "and its boosts")
	assert_eq(papo_on_host.inventory.count_id(&"rope"), 1)
	assert_almost_eq(papo_on_host.meters.downed_bonus_s, 20.0, 0.0001, "10 s of Experiencia 2 and 10 s of Aguante")
	var papo_here: PlayerBody = papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return Practica.of(papo_here).xp(DataEnums.Skill.BUILDING) == 30), "the client hears its XP")
	assert_true(await shells.wait(func() -> bool: return papo_here.inventory.count_id(&"foto_familia") == 1), "and sees the photo in its bag")
	assert_eq(GameState.experiencia_level, 2, "the run plays at the host's level")
	assert_eq(papo.session.world_state.get(Experiencia.STATE_KEY), 2, "and the client heard it")
	# la-medalla-avisa: the client's medal stands it up on the host, and only that client is told.
	host.hud.notice.clear()
	papo.hud.notice.clear()
	papo_on_host.meters.harm(500.0, DeathCause.OTHER)
	assert_eq(papo_on_host.meters.health, 30.0)
	assert_true(await shells.wait(func() -> bool: return papo_here.meters.free_revive_spent), "the client hears its medal is spent")
	var saved: String = HudText.load_default().line(&"medal_raised", "es")
	assert_eq(papo.hud.notice.shown_text(), saved, "on its own screen")
	assert_ne(host.hud.notice.shown_text(), saved, "and not on the host's")
	# los-recuerdos-hablan: the same for a keepsake that did its work.
	host.hud.notice.clear()
	papo.hud.notice.clear()
	papo_on_host.hear_keepsake(&"nudo_pescador")
	var held: String = Recuerdos.data(&"nudo_pescador").acted_es
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.has_line(held)), "the client hears its knot held")
	assert_false(host.hud.notice.has_line(held))


func _write(perfil_path: String) -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keepsakes = PackedStringArray(["foto_familia", "medalla_caridad"])
	perfil.chosen_keepsakes = PackedStringArray(["foto_familia", "medalla_caridad"])
	perfil.carried_xp[int(DataEnums.Skill.BUILDING)] = 999
	perfil.taught_recipes = PackedStringArray(["raft_calafateo", "raft_amarre"])
	perfil.experiencia_level = 2
	perfil.boost_ranks = {"soga": 1, "aguante": 1} as Dictionary[String, int]
	perfil.save()
