extends SceneTree
## las-cuentas-claras: writes the game's credits (res://assets/art/credits.tres) as a plain text in both languages to
## the file named after `--`, for the copy handed to players.


func _init() -> void:
	var credits: ArtCredits = load(ArtCredits.STANDARD_PATH) as ArtCredits
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string(credits.as_text())
	file.close()
	quit()
