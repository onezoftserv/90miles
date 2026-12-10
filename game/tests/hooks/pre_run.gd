extends GutHookScript
## GUT pre-run hook (la-cruz, 2026-12-10): every shell a test starts keeps its profile beside its
## scratch settings file, and every suite's scratch file is in one folder (UserTmp), so they share
## one profile. A lone player who dies on land leaves a cross in it (la-cruz), which the next
## suite's run then stood on its sandbar: a sign under whatever that suite was measuring. So each
## test starts with no profile; a suite that needs one writes it inside the test.


func run() -> void:
	gut.start_test.connect(_forget_profile)


func _forget_profile(_test_name: Variant = null) -> void:
	var path: String = UserTmp.own_root().path_join(Perfil.FILE_NAME)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
