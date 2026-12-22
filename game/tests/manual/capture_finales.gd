extends Node
## A maker's check: every ending's picture in one sheet, two across, so a house or a palm that
## changed size is seen in all of them at once.
##
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path game --rendering-driver opengl3 --audio-driver Dummy \
##       --resolution 640x360 res://tests/manual/capture_finales.tscn -- [--players=1] [--lost=papo,yunior] [--out=user://]
##
## `players` is the party that landed, `lost` the companions it lost (cada-cosa-que-queda: each leaves a
## chair, and on it what they left). Nothing here ships: tests/ never enters an export.

const PICTURE: Vector2i = Vector2i(320, 192)
const ACROSS: int = 2
const SETTLE_FRAMES: int = 20


func _ready() -> void:
	var options: Dictionary[String, String] = {"players": "1", "lost": "", "out": "user://"}
	for argument: String in OS.get_cmdline_user_args():
		for key: String in options:
			if argument.begins_with("--%s=" % key):
				options[key] = argument.get_slice("=", 1)
	var shots: Array[SubViewport] = []
	for ending: int in EndingScene.IDS:
		var art: EndingArtData = EndingArtData.of(ending)
		if art == null:
			continue
		var view := SubViewport.new()
		view.size = PICTURE
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		add_child(view)
		var picture := EndingPicture.new()
		picture.build(art, _run_of(ending, int(options["players"]), options["lost"].split(",", false)), GameState.content)
		view.add_child(picture)
		shots.append(view)
	for frame: int in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var sheet := Image.create(PICTURE.x * ACROSS, PICTURE.y * ceili(shots.size() / float(ACROSS)), false, Image.FORMAT_RGBA8)
	for index: int in shots.size():
		var shot: Image = shots[index].get_texture().get_image()
		shot.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, PICTURE), Vector2i(index % ACROSS, index / ACROSS) * PICTURE)
	var path: String = options["out"].path_join("finales_%s.png" % options["players"])
	print("capture_finales: %s %s" % [path, error_string(sheet.save_png(path))])
	get_tree().quit()


func _run_of(ending: int, players: int, lost: PackedStringArray) -> RunSummary:
	var run := RunSummary.new()
	run.ending_id = ending
	run.landed = ending != DataEnums.Ending.DEVUELTO
	for peer: int in range(1, players + 1):
		run.entries.append({"name": "P%d" % peer, "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": peer, "route": "Balsa", "route_id": &"raft"})
		run.looks[peer] = {"slot": (peer - 1) % NetPeers.MAX_PLAYERS, "pinta": ""}
	for npc: String in lost:
		run.companion_fates[StringName(npc)] = EndingRoleData.NpcEndState.DIED
	return run
