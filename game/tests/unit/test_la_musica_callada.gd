extends GutTest
## la-musica-callada, solo (no peer at all): a loop plays a copy of its bank stream with no resource
## path, made once per id, so a loop still stopping as the game quits holds nothing in the resource
## cache (the title music's "1 resources still in use at exit").

const MANAGER_SCRIPT: GDScript = preload("res://scripts/autoload/audio_manager.gd")

var manager: Node
var real: SoundBank


func before_each() -> void:
	real = load(SoundBank.STANDARD_PATH) as SoundBank
	manager = MANAGER_SCRIPT.new()
	manager.bank = real
	add_child_autofree(manager)


func test_the_title_music_plays_a_copy_outside_the_cache() -> void:
	var source: AudioStream = real.entry(real.title_music).stream
	assert_false(source.resource_path.is_empty(), "the bank's stream is the cached file")
	manager.set_loop_level(real.title_music, 1.0)
	var player: AudioStreamPlayer = manager.loop_player(real.title_music)
	assert_not_null(player)
	assert_true(player.stream.resource_path.is_empty(), "the player's stream has no path")
	assert_eq(player.stream.get_class(), source.get_class())
	assert_almost_eq(player.stream.get_length(), source.get_length(), 0.001, "the same music")


func test_the_copy_is_made_once_per_loop() -> void:
	manager.set_loop_level(&"sea", 1.0)
	var first: AudioStream = manager.loop_player(&"sea").stream
	manager.stop_loops()
	manager.set_loop_level(&"sea", 1.0)
	assert_same(manager.loop_player(&"sea").stream, first)


func test_at_exit_every_loop_is_stopped_and_freed() -> void:
	manager.set_loop_level(real.title_music, 1.0)
	var player: AudioStreamPlayer = manager.loop_player(real.title_music)
	remove_child(manager)
	assert_false(is_instance_valid(player), "freed as the manager left the tree")
	add_child(manager)
