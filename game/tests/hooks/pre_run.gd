extends GutHookScript
## GUT pre-run hook (la-cruz, 2026-12-10): every shell a test starts keeps its profile beside its
## scratch settings file, and every suite's scratch file is in one folder (UserTmp), so they share
## one profile. A lone player who dies on land leaves a cross in it (la-cruz), which the next
## suite's run then stood on its sandbar: a sign under whatever that suite was measuring. So each
## test starts with no profile; a suite that needs one writes it inside the test.
##
## los-parajes (2026-12-12): the sandbar and the coast cay are dressed from the run seed, and a shell
## rolls its run seed with the global generator (GameShell._roll_seed) unless the test sets
## seed_source. So every script and every test starts with the global generator in the same state:
## a test that does not choose a seed lands on the same dressed sandbar on every run, on every
## machine, instead of a new one each time.

const DICE_SEED: int = 90


func run() -> void:
	gut.start_test.connect(_forget_profile)
	gut.start_script.connect(_fix_dice)
	gut.start_test.connect(_fix_dice)
	gut.end_test.connect(_fix_dice)


func _forget_profile(_test_name: Variant = null) -> void:
	var path: String = UserTmp.own_root().path_join(Perfil.FILE_NAME)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fix_dice(_what: Variant = null) -> void:
	seed(DICE_SEED)
