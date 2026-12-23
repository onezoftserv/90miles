extends Node
## Manual check for art-balsa (art review findings 4 and 5), run windowed or under Xvfb (it needs a
## real renderer, so never headless and never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 res://tests/manual/capture_art_balsa.tscn -- --out=<dir>
## A solo run through the game shell. Writes <dir>/title_0.png and title_1.png (the title screen in
## both bob frames), raft_beached.png (the sandbar's raft built with every fitting, cropped round it
## and enlarged), then launches it and writes sea_set.png, sea_furled.png and sea_ripped.png (the
## raft at sea with its fittings and the tarp sail in each state, cropped and enlarged). Each crop
## also comes as <name>_view.png, the whole 640x360 view.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_PATH: String = "user://capture_art_balsa.cfg"
const SETTLE_FRAMES: int = 30
const PLAN_S: float = 600.0
const DAYLIGHT_AFTER_S: float = 60.0
## The crop round the raft, in view pixels, and how much it is enlarged.
const CROP_PX: Vector2i = Vector2i(160, 120)
const ZOOM: int = 4
## Where the player stands from the beached raft for its shot.
const BESIDE_PX: Vector2 = Vector2(56.0, -48.0)
const FITTINGS: Array[StringName] = [&"raft_toldo", &"raft_defensas", &"raft_clavazon", &"raft_tanque", &"raft_relleno", &"raft_vela"]

var _out_dir: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
	if _out_dir.is_empty():
		push_error("capture_art_balsa: pass --out=<dir>")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	WeatherManager.stop()
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 2)
	config.set_value("display", "pixel_filter", 0)
	config.save(SETTINGS_PATH)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = SETTINGS_PATH
	add_child(shell)
	await _frames(SETTLE_FRAMES)
	var title := _find_title(shell)
	if title != null:
		# Called by name so the same script frames the title before it had a raft.
		title.set_process(false)
		if title.has_method(&"raft_frame"):
			title.call(&"raft_frame", 0)
		await _frames(3)
		_save_view("title_0")
		if title.has_method(&"raft_frame"):
			title.call(&"raft_frame", 1)
		await _frames(3)
		_save_view("title_1")
	shell.start_solo()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + DAYLIGHT_AFTER_S)
	var session := shell.session
	var body := session.body(1)
	body.player_input.enabled = false
	var raft: Raft = await _build_raft(session)
	if raft == null:
		push_error("capture_art_balsa: no raft was built")
		get_tree().quit(1)
		return
	raft.fittings = FITTINGS.duplicate()
	# The camera follows the player: stand them up and to the side so the raft sits below the
	# opening text.
	var site_at := body.global_position
	body.global_position = raft.global_position + BESIDE_PX
	await _frames(SETTLE_FRAMES * 2)
	_save_crop("raft_beached", raft.get_global_transform_with_canvas() * (raft.get_node(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook).position)
	for boat: Creature in LaunchSight.boats_of(session):
		boat.get_parent().remove_child(boat)
		boat.queue_free()
	body.global_position = site_at
	await _frames(5)
	if not session.start_route_for(1, &"raft"):
		push_error("capture_art_balsa: the raft did not leave")
		get_tree().quit(1)
		return
	var crossing := session.get_node_or_null(NodePath(Crossing.node_name_for(0))) as Crossing
	if crossing == null:
		push_error("capture_art_balsa: no crossing")
		get_tree().quit(1)
		return
	crossing.plan = CrossingPlan.create(PLAN_S)
	await _frames(SETTLE_FRAMES * 2)
	var deck := crossing.get_global_transform_with_canvas() * crossing.deck_center()
	if crossing.sail == null or crossing.sail.state == CrossingSail.State.NONE:
		push_warning("capture_art_balsa: the crossing has no sail")
	_save_crop("sea_set", deck)
	if crossing.sail != null:
		crossing.sail.state = CrossingSail.State.FURLED
		await _frames(SETTLE_FRAMES)
		_save_crop("sea_furled", deck)
		crossing.sail.state = CrossingSail.State.RIPPED
		await _frames(SETTLE_FRAMES)
		_save_crop("sea_ripped", deck)
	get_tree().quit()


func _find_title(root: Node) -> TitleScreen:
	if root is TitleScreen:
		return root as TitleScreen
	for child: Node in root.get_children():
		var found := _find_title(child)
		if found != null:
			return found
	return null


# Builds the raft at the sandbar's site with the solo player's materials.
func _build_raft(session: CoopSession) -> Raft:
	var site := session.get_node_or_null(^"RaftSite") as BuildSite
	if site == null:
		return null
	var builder := session.body(1)
	builder.global_position = site.global_position
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	await _frames(5)
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		if node is Raft:
			return node as Raft
	return null


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _view() -> Image:
	return get_viewport().get_texture().get_image()


func _save_view(capture: String) -> void:
	var path := _out_dir.path_join(capture + ".png")
	print("capture_art_balsa: %s (%s)" % [path, error_string(_view().save_png(path))])


# Saves the whole view and a crop round `screen` (view pixels) enlarged.
func _save_crop(capture: String, screen: Vector2) -> void:
	var view := _view()
	_save_view(capture + "_view")
	var scale := float(view.get_width()) / float(get_viewport().get_visible_rect().size.x)
	var size := Vector2i(Vector2(CROP_PX) * scale)
	var at := Vector2i(screen * scale) - size / 2
	at = at.clamp(Vector2i.ZERO, Vector2i(view.get_width(), view.get_height()) - size)
	var crop := view.get_region(Rect2i(at, size))
	crop.resize(CROP_PX.x * ZOOM, CROP_PX.y * ZOOM, Image.INTERPOLATE_NEAREST)
	var path := _out_dir.path_join(capture + ".png")
	print("capture_art_balsa: %s (%s)" % [path, error_string(crop.save_png(path))])
