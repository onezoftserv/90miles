extends Node
## Manual capture for los-recuerdos, la-herencia, los-puntos and la-bitacora: the title screen and
## the Recuerdos page with a staged profile. Needs a real renderer (never headless, never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 640x360 res://tests/manual/capture_recuerdos.tscn -- --out=<dir>
## Saves title.png and recuerdos.png (the staged profile: level 3, five runs, five keepsakes open
## and one chosen, carried skills, points and the log).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_PATH: String = "user://capture_recuerdos_settings.cfg"

var _out_dir: String = "user://"


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
	var saved := GameSettings.new(SETTINGS_PATH)
	saved.name_asked = true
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
	perfil.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = SETTINGS_PATH
	add_child(shell)
	await _frames(20)
	_save("title.png")
	(shell.screen as TitleScreen).buttons()[3].pressed.emit()
	await _frames(20)
	_save("recuerdos.png")
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save(file: String) -> void:
	var image := get_viewport().get_texture().get_image()
	image.save_png(_out_dir.path_join(file))
