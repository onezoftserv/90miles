extends GutTest
## la-firma ("Player identity"): each install keeps a random player id and a key of its own across launches;
## malformed ones are replaced; loading never writes a file. The key signs a host's question and nothing that
## leaves this computer lets anybody else sign one. Offline, one player.

var settings_path: String = UserTmp.path("test_player_identity_settings.cfg")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")


func after_each() -> void:
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_a_new_identity_is_random_hex() -> void:
	var first := PlayerIdentity.create()
	var second := PlayerIdentity.create()
	assert_true(PlayerIdentity.is_hex(first.id, PlayerIdentity.ID_LENGTH), "32 hex characters")
	assert_true(PlayerIdentity.is_hex(first.key, PlayerIdentity.KEY_LENGTH), "64 hex characters")
	assert_true(first.is_valid())
	assert_ne(first.id, second.id)
	assert_ne(first.key, second.key)
	assert_ne(first.id, first.key.left(PlayerIdentity.ID_LENGTH), "the key is not derived from the id")


func test_the_form_is_checked() -> void:
	assert_false(PlayerIdentity.is_hex("", 32))
	assert_false(PlayerIdentity.is_hex("0123456789abcdef0123456789abcde", 32), "one short")
	assert_false(PlayerIdentity.is_hex("0123456789abcdef0123456789abcdeg", 32), "not hex")
	assert_false(PlayerIdentity.is_hex("0123456789ABCDEF0123456789ABCDEF", 32), "lowercase only")
	assert_true(PlayerIdentity.is_hex("0123456789abcdef0123456789abcdef", 32))
	assert_false(PlayerIdentity.from("abc", "def").is_valid())


func test_what_a_host_sees_is_not_the_key() -> void:
	var papo := PlayerIdentity.create()
	assert_true(PlayerIdentity.is_public_key(papo.public_key()), "a point of the curve")
	assert_eq(papo.public_key(), PlayerIdentity.from(papo.id, papo.key).public_key(), "the same one every time")
	assert_ne(papo.public_key(), PlayerIdentity.create().public_key())
	assert_false(papo.public_key().hex_encode().contains(papo.key), "the half that may be seen")
	assert_eq(papo.proof().size(), 32, "SHA-256")
	assert_eq(papo.proof(), PlayerIdentity.proof_of(papo.public_key()))
	assert_eq(PlayerIdentity.from("abc", "def").public_key(), PackedByteArray(), "no key, no public half")


## A key published with its public half (RFC 6979, A.2.5): Godot reads the forms the game writes a key in, and says
## so on the day it stops.
func test_a_published_key_has_its_published_half() -> void:
	var known := PlayerIdentity.from(PlayerIdentity.create().id, "c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721")
	assert_true(known.is_valid())
	assert_eq(known.public_key().hex_encode(), "0460fed4ba255a9d31c961eb74c6356d68c049b8923b61fa6ce669622e60f29fb67903fe1008b8bc99a41ae9e95628bc64f2f1b20c2d7e9f5177a3c294d4462299")


func test_what_is_no_key() -> void:
	for bad: String in ["", "0".repeat(64), "f".repeat(64), "ab".repeat(31), "AB".repeat(32), "zz".repeat(32)]:
		assert_false(PlayerIdentity.is_key(bad), bad)
	for i: int in 50:
		var made := PlayerIdentity.create()
		assert_true(PlayerIdentity.is_key(made.key) and PlayerIdentity.is_public_key(made.public_key()))


func test_an_answer_is_good_for_one_question_one_player_and_one_key() -> void:
	var papo := PlayerIdentity.create()
	var chino := PlayerIdentity.create()
	var question := PlayerIdentity.new_question()
	assert_eq(question.size(), PlayerIdentity.QUESTION_BYTES)
	assert_ne(question, PlayerIdentity.new_question(), "never the same one")
	var signature := papo.answer(question)
	assert_true(PlayerIdentity.is_answer(signature, question, papo.id, papo.public_key()))
	assert_false(PlayerIdentity.is_answer(signature, PlayerIdentity.new_question(), papo.id, papo.public_key()), "an answer heard before")
	assert_false(PlayerIdentity.is_answer(signature, question, chino.id, papo.public_key()), "for another player")
	assert_false(PlayerIdentity.is_answer(signature, question, papo.id, chino.public_key()), "with another key")
	assert_false(PlayerIdentity.is_answer(chino.answer(question), question, papo.id, papo.public_key()), "somebody else's answer")


func test_what_is_no_answer() -> void:
	var papo := PlayerIdentity.create()
	var question := PlayerIdentity.new_question()
	var signature := papo.answer(question)
	var spoiled := signature.duplicate()
	spoiled[spoiled.size() - 1] ^= 1
	for bad: PackedByteArray in [PackedByteArray(), spoiled, signature.slice(1), PlayerIdentity.new_question(), signature + signature]:
		assert_false(PlayerIdentity.is_answer(bad, question, papo.id, papo.public_key()))
	assert_false(PlayerIdentity.is_answer(signature, question, papo.id, PackedByteArray()), "no key")
	assert_eq(papo.answer(PackedByteArray()), PackedByteArray(), "only our own kind of question is signed")
	assert_eq(papo.answer("mil gracias".to_utf8_buffer()), PackedByteArray())
	assert_eq(PlayerIdentity.from(papo.id, "def").answer(question), PackedByteArray(), "nothing to sign with")


func test_an_install_keeps_its_player_id() -> void:
	var first := GameSettings.load_from(settings_path)
	assert_true(first.identity.is_valid(), "made on first launch")
	assert_false(first.identity_stored, "not saved yet")
	assert_eq(first.save(), OK)
	assert_true(first.identity_stored)
	var again := GameSettings.load_from(settings_path)
	assert_eq(again.identity.id, first.identity.id, "the same id on the next launch")
	assert_eq(again.identity.key, first.identity.key)
	assert_true(again.identity_stored)


func test_a_malformed_identity_is_replaced() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "id", "not-an-id")
	config.set_value("player", "key", 42)
	config.save(settings_path)
	var settings := GameSettings.load_from(settings_path)
	assert_true(settings.identity.is_valid())
	assert_ne(settings.identity.id, "not-an-id")
	assert_false(settings.identity_stored)


func test_a_spoiled_key_makes_somebody_new() -> void:
	var before := PlayerIdentity.create()
	var config := ConfigFile.new()
	config.set_value("player", "id", before.id)
	config.set_value("player", "key", "z" + before.key.substr(1))
	config.save(settings_path)
	var settings := GameSettings.load_from(settings_path)
	assert_true(settings.identity.is_valid())
	assert_ne(settings.identity.id, before.id, "nobody who knew it would know it by another key")
	assert_eq(settings.save(), OK)
	assert_eq(GameSettings.load_from(settings_path).identity.id, settings.identity.id)


## A key that is not kept is nobody's tomorrow.
func test_a_disk_that_keeps_nothing() -> void:
	var config := ConfigFile.new()
	var id: String = PlayerIdentity.create().id
	config.set_value("player", "id", id)
	config.save(settings_path)
	var settings := GameSettings.load_from(settings_path)
	settings.path = UserTmp.path("no_hay_tal_cosa").path_join("settings.cfg")
	var shown := settings.identity_at_a_door()
	assert_true(shown.is_valid())
	assert_ne(shown.id, id, "what is theirs waits for a key that lasts")
	assert_same(settings.identity_at_a_door(), shown, "the same one all evening, to come back to their body")
	settings.path = settings_path
	assert_eq(settings.save(), OK, "the disk is well again")
	assert_same(settings.identity_at_a_door(), shown, "and that evening they are still who came in")
	var next_time := GameSettings.load_from(settings_path)
	assert_eq(next_time.identity_at_a_door().id, id, "the next time they are themselves")
	assert_eq(next_time.identity_at_a_door().key, settings.identity.key, "with the key that was kept")


func test_who_played_before_la_firma_is_the_same_player_with_a_key() -> void:
	var before := PlayerIdentity.create()
	var config := ConfigFile.new()
	config.set_value("player", "id", before.id)
	config.set_value("player", "secret", "ab".repeat(32))
	config.set_value("player", "name", "Papo")
	config.save(settings_path)
	var settings := GameSettings.load_from(settings_path)
	assert_eq(settings.identity.id, before.id, "whoever they were in every run kept")
	assert_true(settings.identity.is_valid())
	assert_false(settings.identity_stored, "so the game saves the key at once")
	assert_eq(settings.save(), OK)
	var again := GameSettings.load_from(settings_path)
	assert_eq([again.identity.id, again.identity.key, again.identity_stored], [before.id, settings.identity.key, true])
	assert_eq(again.player_name, "Papo")


## A window opened on a file with no key, and another one that changes an option in it meanwhile without giving it one.
func test_the_key_goes_in_a_file_that_moved_meanwhile() -> void:
	var config := ConfigFile.new()
	var id: String = PlayerIdentity.create().id
	config.set_value("player", "id", id)
	config.save(settings_path)
	var settings := GameSettings.load_from(settings_path)
	config.set_value("display", "fullscreen", true)
	SafeConfig.save(config, settings_path, GameSettings._is_ours, "otra")
	assert_eq(settings.save(), OK)
	var kept := GameSettings.load_from(settings_path)
	assert_true(kept.fullscreen)
	assert_eq([kept.identity.id, kept.identity.key], [id, settings.identity.key])


func test_two_copies_opened_at_once_end_with_one_key() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "id", PlayerIdentity.create().id)
	config.save(settings_path)
	var one := GameSettings.load_from(settings_path)
	var other := GameSettings.load_from(settings_path)
	assert_ne(one.identity.key, other.identity.key)
	one.save()
	other.save()
	assert_eq(other.identity.key, one.identity.key, "the first to save has it")
	assert_eq(GameSettings.load_from(settings_path).identity.key, one.identity.key)


func test_loading_writes_nothing() -> void:
	GameSettings.load_from(settings_path)
	assert_false(FileAccess.file_exists(settings_path), "load_from never creates the file")


func test_the_shell_saves_a_new_identity_at_once() -> void:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	assert_true(FileAccess.file_exists(settings_path), "saved on the first launch")
	assert_eq(GameSettings.load_from(settings_path).identity.id, shell.settings.identity.id)
