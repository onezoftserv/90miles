extends SceneTree
## se-ve-que-abre: makes the game ready in the order a phone does, on another thread behind its first picture, and says
## which scenes came out empty. test_se_ve_que_abre runs it, because the order is a program's own:
##   godot --headless --path game -s res://tests/manual/as_phone.gd -- --as-phone


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var service := (load("res://scripts/autoload/net_manager.gd") as GDScript).resource_path
	print("AS PHONE before the door: the island read %s (%s)" % [ResourceLoader.has_cached("res://scenes/net/coop_session.gd"), service.get_file()])
	ResourceLoader.load_threaded_request(PhoneDoor.GAME, "PackedScene")
	while ResourceLoader.load_threaded_get_status(PhoneDoor.GAME) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await process_frame
	var game := ResourceLoader.load_threaded_get(PhoneDoor.GAME) as PackedScene
	print("AS PHONE the frame is whole: %s" % (game != null and game.get_state().get_node_count() > 0))
	print("AS PHONE empty: [%s]" % ", ".join(WholeScenes.empty()))
	quit()
