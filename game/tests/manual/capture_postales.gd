extends Node
## las-postales: takes the postcard of each cay that "Lo visto" shows, from the game itself: plays the real shell
## solo, lands it on the cay, takes the player out of the picture and saves what stands around a place of it, one
## screen pixel to a world pixel, in the master palette's colours. It needs a renderer, so not --headless:
##   xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 \
##       res://tests/manual/capture_postales.tscn -- --out=res://assets/art/postales [--only=sandbar,storm_family.hotel]
## Then import twice. A new cay needs its line in SHOTS, and its picture in resources/postales.tres.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PALETTE: Texture2D = preload("res://assets/art/palette/master_palette.png")
## Frames for the ground and the looks to be drawn.
const DRAW_FRAMES: int = 60
const SETTLE_FRAMES: int = 90
const SEED: int = 7

## The picture's own size: PhotoMount's 284 x 128 without its edge.
const PICTURE: Vector2i = Vector2i(282, 126)
const HUE_WEIGHT: float = 1.6
## What only the player sees: what they say, and the marks of their apuntes.
const NOT_THERE: PackedStringArray = ["SpeechBubble", "ApuntesKeeper"]

## The second of the day of them all: noon, whose light is the palette's own.
const NOON: float = 120.0

## A cay's id on the page (VitrinaArt.cay_id): the island it is asked for at, and the cell in the middle of the
## picture, on the island this SEED makes.
const SHOTS: Dictionary[String, Array] = {
	"sandbar": [1, Vector2(52.0, 13.0)],
	"sandbar.gemelos": [1, Vector2(33.5, 34.3)],
	"coast_cay": [2, Vector2(62.0, 35.0)],
	"coast_cay.caserio": [2, Vector2(62.0, 28.0)],
	"reef_traps": [3, Vector2(60.0, 51.0)],
	"reef_traps.hoyo": [3, Vector2(84.0, 39.5)],
	"mangrove_maze": [3, Vector2(56.0, 49.5)],
	"mangrove_maze.rio": [3, Vector2(83.0, 41.0)],
	"rock_colony": [3, Vector2(46.0, 56.5)],
	"rock_colony.cantera": [3, Vector2(41.5, 31.0)],
	"lighthouse_caridad": [4, Vector2(39.0, 11.5)],
	"lighthouse_caridad.apagado": [4, Vector2(39.0, 16.0)],
	"storm_family": [5, Vector2(31.0, 21.5)],
	"storm_family.hotel": [5, Vector2(33.0, 69.5)],
	"wreck_freighter": [5, Vector2(69.0, 27.0)],
	"wreck_freighter.yates": [5, Vector2(65.5, 13.0)],
	"final_sandbar": [6, Vector2(21.0, 23.0)],
	"final_sandbar.boya": [6, Vector2(32.0, 24.5)],
}

var out: String = "user://"
var only: PackedStringArray = PackedStringArray()
var raw: bool = false


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=").split(",", false)
		elif arg == "--raw":
			raw = true
	_main.call_deferred()


func _main() -> void:
	var path: String = "user://capture_postales_%d.cfg" % OS.get_process_id()
	var config := ConfigFile.new()
	config.set_value("player", "name_asked", true)
	config.set_value("display", "fullscreen", false)
	config.save(path)
	for id: String in SHOTS:
		if only.is_empty() or only.has(id):
			await _take(id, path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	get_tree().quit()


func _take(id: String, settings: String) -> void:
	var shot: Array = SHOTS[id]
	var name_parts: PackedStringArray = id.split(LoVisto.VARIANT_MARK)
	ChainVariants.pin(StringName(name_parts[0]), StringName(name_parts[1]) if name_parts.size() > 1 else &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings
	shell.seed_source = func() -> int: return SEED
	add_child(shell)
	await _wait(5)
	(shell.screen as TitleScreen).solo_requested.emit()
	await _wait(20)
	shell.travel.call(&"_relocate", StringName(name_parts[0]), shot[0])
	await _wait(DRAW_FRAMES)
	WeatherManager.stop()
	WeatherManager.sky.start_at(NOON)
	shell.session.body(1).hide()
	for kind: String in NOT_THERE:
		for node: Node in shell.find_children("*", kind, true, false):
			node.set(&"modulate", Color.TRANSPARENT)
	await _wait(SETTLE_FRAMES)
	var view := SubViewport.new()
	view.size = PICTURE
	view.world_2d = shell.world_viewport.world_2d
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var camera := Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	camera.position = (((shot[1] as Vector2) + Vector2(0.5, 0.5)) * IslandLayout.TILE - Vector2(PICTURE) * 0.5).round()
	view.add_child(camera)
	camera.make_current()
	await _wait(DRAW_FRAMES)
	await RenderingServer.frame_post_draw
	var picture: Image = view.get_texture().get_image()
	if raw:
		picture.save_png(out.path_join(file_of(id).replace(".png", "_raw.png")))
	var file: String = out.path_join(file_of(id))
	var failed: Error = in_palette(picture).save_png(file)
	if failed == OK:
		print("POSTAL ", id)
	else:
		push_error("POSTAL %s: not saved to %s (%s)" % [id, file, error_string(failed)])
	view.queue_free()
	shell.queue_free()
	await _wait(5)


## The file of a cay's postcard.
static func file_of(id: String) -> String:
	return "%s.png" % id.replace(LoVisto.VARIANT_MARK, "_")


## `picture` with each colour changed for the nearest of the master palette, opaque.
static func in_palette(picture: Image) -> Image:
	var colours: Dictionary[Color, Vector3] = {}
	var row: Image = PALETTE.get_image()
	for x: int in row.get_width():
		colours[row.get_pixel(x, 0)] = _as_seen(row.get_pixel(x, 0))
	var nearest: Dictionary[Color, Color] = {}
	var made: Image = Image.create_empty(picture.get_width(), picture.get_height(), false, Image.FORMAT_RGB8)
	for y: int in picture.get_height():
		for x: int in picture.get_width():
			var seen := Color(picture.get_pixel(x, y), 1.0)
			if not nearest.has(seen):
				nearest[seen] = _nearest(_as_seen(seen), colours)
			made.set_pixel(x, y, nearest[seen])
	return made


# A wrong hue shows more than a wrong light: a shadow on the sand stays sand.
static func _nearest(seen: Vector3, colours: Dictionary[Color, Vector3]) -> Color:
	var best: Color = Color.BLACK
	var least: float = INF
	for colour: Color in colours:
		var off: Vector3 = (colours[colour] - seen) * Vector3(1.0, HUE_WEIGHT, HUE_WEIGHT)
		if off.length_squared() < least:
			least = off.length_squared()
			best = colour
	return best


# A colour as the eye tells it apart from others (Oklab: light, green to red, blue to yellow).
static func _as_seen(colour: Color) -> Vector3:
	var light: Color = colour.srgb_to_linear()
	var l: float = pow(0.4122 * light.r + 0.5363 * light.g + 0.0514 * light.b, 1.0 / 3.0)
	var m: float = pow(0.2119 * light.r + 0.6807 * light.g + 0.1074 * light.b, 1.0 / 3.0)
	var s: float = pow(0.0883 * light.r + 0.2817 * light.g + 0.6299 * light.b, 1.0 / 3.0)
	return Vector3(0.2105 * l + 0.7936 * m - 0.0041 * s, 1.978 * l - 2.4286 * m + 0.4506 * s, 0.0259 * l + 0.7828 * m - 0.8087 * s)


func _wait(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
