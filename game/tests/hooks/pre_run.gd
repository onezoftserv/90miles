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
##
## los-gemelos (2026-12-14): island 1 may be the sandbar's twin bars (a variant drawn on about one run
## seed in three), and every shell test starts on island 1. So every test starts on the crescent: the
## sandbar's standard is pinned when each script starts and again after each test ends (after its
## after_each, so a test that unpins everything still leaves the next one on the crescent). GUT runs
## before_each before start_test, so a test that wants the twin bars pins them in its before_each
## (ChainVariants.pin(&"sandbar", &"gemelos")). ChainVariants.pick_layout honours the pin too: a test
## that searches the natural draw unpins the sandbar first. The pin holds a copy of the sandbar made
## under another id as well (IslandLayoutData.variant_owner): many suites build one to offer a route.
##
## el-hoyo-azul (2026-12-15): the reef (islands 3 to 5 of the main path) may be the blue hole, drawn on
## about one reef in three, with no cave and a hole cut in the land; run seed 1 draws it at island 4.
## Suites pick their reefs by run seed and read the standard reef's text, cave and shape, so the reef's
## standard is held the same way as the crescent. A test that wants the hole pins it in its
## before_each (ChainVariants.pin(&"reef_traps", &"hoyo")); a test of the natural draw unpins the reef
## alone (ChainVariants.unpin(&"reef_traps")), so the sandbar stays the crescent.
##
## los-yates (2026-12-22): the shipwreck reef (island 5) may be the yacht graveyard, drawn on about one in
## three, with no freighter. Its suites read the hull, its galley and its rats, so its standard is held the
## same way: a test that wants the yachts pins them (ChainVariants.pin(&"wreck_freighter", &"yates")), one of
## the natural draw unpins the chain alone.
##
## la-balsa-en-la-sala (2026-12-15): the fishing village's middle house may hold the living-room raft,
## a set piece rolled from the run seed on about three villages in five; a shell test's fixed run seed
## can land on it, and suites count the village's houses and pick-ups as drawn. So no set piece stands
## unless a test pins it: SetPieceSites.hold_off() when each script starts and after each test ends. A
## test that wants the piece pins it in its before_each (SetPieceSites.pin(&"balsa_en_la_sala", true));
## a test of the natural roll calls SetPieceSites.unpin_all().
##
## la-gente-del-cayo (2026-12-22): la señora del cayo stands on half the sandbars, by a palm, and suites
## count that island's people and use its palms. So nobody whose rule is `rolled` stands unless a test
## pins them in its before_each (NpcPlacement.pin(&"senora_del_cayo", true)); a test of the natural roll
## calls NpcPlacement.unpin_all().
##
## otra-conga (2026-12-27): the sounds belong to an autoload, so the music of a shell that one script closed goes out over
## seconds of the next one, whose tests may count seconds of their own much faster than that: the losing tune, which waits
## for a band on its way out, never came. So every script starts in silence.

const DICE_SEED: int = 90
const CRESCENT_OWNER: StringName = &"sandbar"
const REEF: StringName = &"reef_traps"
const WRECK: StringName = &"wreck_freighter"


func run() -> void:
	gut.start_test.connect(_forget_profile)
	gut.start_script.connect(_fix_dice)
	gut.start_test.connect(_fix_dice)
	gut.end_test.connect(_fix_dice)
	gut.start_script.connect(_hold_crescent)
	gut.end_test.connect(_hold_crescent)
	gut.start_script.connect(_hush)


func _forget_profile(_test_name: Variant = null) -> void:
	var path: String = UserTmp.own_root().path_join(Perfil.FILE_NAME)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fix_dice(_what: Variant = null) -> void:
	seed(DICE_SEED)


func _hold_crescent(_what: Variant = null) -> void:
	ChainVariants.pin(CRESCENT_OWNER, &"")
	ChainVariants.pin(REEF, &"")
	ChainVariants.pin(WRECK, &"")
	SetPieceSites.hold_off()
	NpcPlacement.hold_off()


func _hush(_script: Variant = null) -> void:
	AudioManager.stop_loops()
