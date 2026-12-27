extends Node
## Manual capture for los-recuerdos, la-herencia, los-puntos and la-bitacora: the title screen and
## the Recuerdos page with a staged profile. Needs a real renderer (never headless, never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 640x360 res://tests/manual/capture_recuerdos.tscn -- --out=<dir>
##   [--locale=en] [--large]
## Saves title.png and recuerdos.png (the staged profile: level 3, five runs, five keepsakes open
## and one chosen, carried skills, points and the log), closed.png and boost.png (a closed keepsake and a boost
## under the focus), finales.png and finales_unread.png, seen.png, seen_unseen.png, seen_way.png, seen_way_unseen.png,
## seen_person.png and seen_person_unmet.png (the other sides), balsa_closed.png, balsa.png and balsa_flag.png (the raft's, before and after every boost is bought), and
## empty.png (a new player's page).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_PATH: String = "user://capture_recuerdos_settings.cfg"

var _out_dir: String = "user://"


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
	var saved := GameSettings.new(SETTINGS_PATH)
	saved.name_asked = true
	saved.language = "en" if OS.get_cmdline_user_args().has("--locale=en") else "es"
	saved.text_size = Letra.Size.LARGE if OS.get_cmdline_user_args().has("--large") else Letra.Size.NORMAL
	saved.save()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(SETTINGS_PATH)))
	var perfil := Perfil.load_from(Perfil.path_beside(SETTINGS_PATH))
	perfil.experiencia_level = 3
	for i: int in 5:
		perfil.keep_run(i == 3, [2, 3, 4, 6, 3][i])
		perfil.log_run([2, 3, 4, 6, 3][i], [1, 2, 3, 4, 2][i], i == 3, ["Sed", "Tiburón", "Se ahogó", "", "Guardacostas"][i])
	perfil.experiencia_level = 3
	perfil.keepsakes = PackedStringArray(["casete_son", "foto_familia", "medalla_caridad", "llave_almendron", "pedazo_mapa"])
	perfil.chosen_keepsakes = PackedStringArray(["medalla_caridad"])
	perfil.carried_xp = {2: 30, 1: 12} as Dictionary[int, int]
	perfil.taught_recipes = PackedStringArray(["raft_calafateo"])
	perfil.puntos = 7
	perfil.boost_ranks = {"aguante": 1} as Dictionary[String, int]
	perfil.endings = PackedStringArray(["ending_solo", "ending_todos"])
	for key: String in ["sandbar", "coast_cay", "reef_traps", "lighthouse_caridad"]:
		perfil.add_count(Perfil.ISLE_COUNT % key)
	for key: String in ["raft", "turtle", "dolphins"]:
		perfil.add_count(Perfil.ROUTE_COUNT % key)
	for key: String in ["el_loco", "tomas", "ramon", "caridad"]:
		perfil.add_count(Conocidos.COUNT_KEY % key, 3)
	perfil.add_count(Perfil.NPC_LANDED_COUNT % "tomas")
	perfil.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = SETTINGS_PATH
	add_child(shell)
	await _frames(20)
	_save("title.png")
	(shell.screen as TitleScreen).buttons()[3].pressed.emit()
	await _frames(20)
	_save("recuerdos.png")
	var page := shell.screen as RecuerdosScreen
	await _look_at(page.buttons()[1], "closed.png")
	await _look_at(page.boost_buttons()[1], "boost.png")
	page.show_side(RecuerdosScreen.PageSide.ENDINGS)
	for i: int in page.ending_ids.size():
		if perfil.endings.has(String(page.ending_ids[i])):
			await _look_at(page.ending_buttons()[i], "finales.png")
		elif i == page.ending_ids.size() - 1:
			await _look_at(page.ending_buttons()[i], "finales_unread.png")
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	await _look_at(page.seen_page.buttons()[0], "seen.png")
	await _look_at(page.seen_page.buttons()[1], "seen_unseen.png")
	for i: int in page.seen_page.sights.size():
		if page.seen_page.sights[i].keys.has("route_turtle"):
			await _look_at(page.seen_page.buttons()[i], "seen_way.png")
	await _look_at(page.seen_page.buttons()[LoVisto.isles().size() + LoVisto.ways().size() - 2], "seen_way_unseen.png")
	for i: int in page.seen_page.sights.size():
		var person: StringName = page.seen_page.sights[i].npc
		if person == &"tomas" or person == &"mirta":
			await _look_at(page.seen_page.buttons()[i], "seen_person.png" if person == &"tomas" else "seen_person_unmet.png")
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	await _look_at(page.raft_page.buttons()[0], "balsa_closed.png")
	for boost: StringName in Puntos.tuning().boosts:
		page.perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank.get(boost, 1)
	RaftShop.press(page.perfil, &"name_reina")
	page.show_side(RecuerdosScreen.PageSide.KEEPSAKES)
	await _frames(5)
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	await _look_at(page.raft_page.buttons()[0], "balsa.png")
	await _look_at(page.raft_page.buttons()[-2], "balsa_flag.png")
	page.show_side(RecuerdosScreen.PageSide.KEEPSAKES)
	page.show_profile(Perfil.load_from("user://nobody_recuerdos.cfg"))
	await _frames(20)
	_save("empty.png")
	get_tree().quit()


func _look_at(button: Button, file: String) -> void:
	button.grab_focus()
	await _frames(20)
	_save(file)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save(file: String) -> void:
	var image := get_viewport().get_texture().get_image()
	image.save_png(_out_dir.path_join(file))
