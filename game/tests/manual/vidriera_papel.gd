class_name VidrieraPapel
extends Node
## la-vidriera: what the release page needs that no take can film: the trailer's captions and the cover.
## Both are made of the game's own pieces as they are today (its theme's fonts; the title's logo, sea and
## raft), so a new logo or a new sea is in the next cover with nothing to change here.
## tools/page/page.py writes the list of papers and runs this with a renderer:
##   godot --path game --rendering-driver opengl3 res://tests/manual/vidriera_papel.tscn -- --papers=/tmp/papers.json
## The list: {"captions": [{"file", "text", "place", "size"}], "covers": [{"file", "size", "pixel", "logo", "raft", ...}]}.
## Manual, never CI. Nothing here ships in a build (export_presets.cfg leaves tests/ out).

const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const FIN: Texture2D = preload("res://assets/art/creatures/reef_shark.png")
# Of the shark, what stands out of the water: the back fin and the tip of the tail.
const FIN_FRAME: Rect2 = Rect2(0.0, 5.0, 32.0, 6.0)
const VIEW: Vector2i = Vector2i(640, 360)
## A caption's letters, the largest that keep it to two lines; its widest line and its distance from the
## picture's edge, in view pixels.
const CAPTION_SIZES: Array[int] = [48, 32]
const CAPTION_LINES: int = 2
const CAPTION_WIDTH: float = 580.0
const CAPTION_MARGIN: float = 26.0
const CAPTION_OUTLINE: int = 8
const INK: Color = Color(0.133, 0.125, 0.204)
const PAPER: Color = Color(1.0, 0.98, 0.93)
## The logo may take this much of a cover's width.
const LOGO_SHARE: float = 0.97
## page.py starts this with that many frames to each second.
const PAINT_FPS: float = 60.0
## A cover's water: the name of its clock, and how many seconds of the title's it goes before coming back.
const SEA_CLOCK: String = "own_clock"
const SEA_GOES_S: float = 2.5
## Where the title's painting has the water's first row and the sun, as its shader names them.
const HORIZON: StringName = &"horizon"
const SUN_X: StringName = &"sun_x"

var _logo: Image = null
var _raft: Image = null


func _ready() -> void:
	_main.call_deferred()


func _main() -> void:
	var path: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--papers="):
			path = arg.trim_prefix("--papers=")
	var papers: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not papers is Dictionary:
		print("VIDRIERA failed no list of papers at '%s'" % path)
		get_tree().quit(1)
		return
	for caption: Dictionary in papers["captions"]:
		await _save(await _caption(caption["text"], caption["place"], int(caption["size"])), caption["file"])
	if not (papers["covers"] as Array).is_empty():
		_logo = await _piece(&"logo")
		_raft = await _piece(&"raft")
	for cover: Dictionary in papers["covers"]:
		var pictures: Array[Image] = await _cover(cover)
		await _save(pictures[0], cover["file"])
		for i: int in pictures.size() if cover.has("frames_file") else 0:
			await _save(pictures[i], String(cover["frames_file"]) % i)
	print("VIDRIERA painted %d" % ((papers["captions"] as Array).size() + (papers["covers"] as Array).size()))
	get_tree().quit()


func _save(image: Image, file: String) -> void:
	var error: Error = image.save_png(file)
	if error != OK:
		print("VIDRIERA failed %s: %s" % [file, error_string(error)])


# A transparent picture of the view with `text` at its `place` (top, middle or low), in letters of `most`
# at the largest.
func _caption(text: String, place: String, most: int) -> Image:
	var label := Label.new()
	label.theme_type_variation = &"TitleLabel"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = CAPTION_WIDTH
	label.size.x = CAPTION_WIDTH
	label.add_theme_color_override(&"font_color", PAPER)
	label.add_theme_color_override(&"font_outline_color", INK)
	label.add_theme_constant_override(&"outline_size", CAPTION_OUTLINE)
	var view := _view(VIEW, true)
	view.add_child(label)
	for font_size: int in CAPTION_SIZES:
		if font_size > most:
			continue
		label.add_theme_font_size_override(&"font_size", font_size)
		await _drawn()
		if label.get_line_count() <= CAPTION_LINES:
			break
	label.reset_size()
	var tall: float = label.get_combined_minimum_size().y
	var y: float = (VIEW.y - tall) * 0.5
	if place == "low":
		y = VIEW.y - tall - CAPTION_MARGIN
	elif place == "top":
		y = CAPTION_MARGIN
	label.position = Vector2(roundf((VIEW.x - CAPTION_WIDTH) * 0.5), roundf(y))
	return await _taken(view)


# The title's `logo` or `raft`, alone, cut to its own pixels and back at one picture pixel each when the
# title shows it larger.
func _piece(kind: StringName) -> Image:
	var view := _view(VIEW, true)
	var title := TITLE_SCENE.instantiate() as TitleScreen
	view.add_child(title)
	await _drawn()
	var wanted: CanvasItem = title.get(kind) as CanvasItem
	for node: Node in title.get_children():
		if node is CanvasItem and node != wanted:
			(node as CanvasItem).visible = false
	var image: Image = await _taken(view)
	image = image.get_region(image.get_used_rect())
	var zoom: int = roundi((wanted as Control).scale.x) if wanted is Control else 1
	if zoom > 1:
		image.resize(ceili(float(image.get_width()) / zoom), ceili(float(image.get_height()) / zoom), Image.INTERPOLATE_NEAREST)
	return image


# A cover of `size` pixels: the title's evening sea, each of its pixels `pixel` wide, the raft in front of
# the sun, a fin behind the raft, and over it the logo, as large as whole pixels let it stand (or just as
# wide as its share, with "logo_fits", where the whole size below is too small to read). One picture,
# or the `frames` of one that moves.
func _cover(cover: Dictionary) -> Array[Image]:
	var size := Vector2i(int(cover["size"][0]), int(cover["size"][1]))
	var images: Array[Image] = []
	if cover.get("clear", false):
		images.append(Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8))
	else:
		images = await _scene(size, cover)
	if cover.get("logo", true):
		var times: int = maxi(1, floori(size.x * float(cover.get("logo_share", LOGO_SHARE)) / _logo.get_width()))
		var logo: Image = _logo.duplicate() as Image
		if cover.get("logo_fits", false):
			# Between two whole sizes: enlarged by whole pixels, and then brought down to the width it has.
			times = 8
		logo.resize(logo.get_width() * times, logo.get_height() * times, Image.INTERPOLATE_NEAREST)
		if cover.get("logo_fits", false):
			var wide: float = size.x * float(cover.get("logo_share", LOGO_SHARE))
			logo.resize(roundi(wide), roundi(wide * _logo.get_height() / _logo.get_width()), Image.INTERPOLATE_LANCZOS)
		var top: int = roundi(size.y * float(cover.get("logo_y", 0.06)))
		if cover.get("clear", false):
			top = (size.y - logo.get_height()) / 2
		var left: int = roundi(size.x * float(cover.get("logo_x", 0.5))) - logo.get_width() / 2
		for image: Image in images:
			image.blend_rect(logo, Rect2i(Vector2i.ZERO, logo.get_size()), Vector2i(left, top))
	return images


# The sea of a cover, with the raft and the fin on it. When it moves, the raft rides the swell, the fin goes
# by and comes round again, and the water goes and comes back, so the last frame leads into the first.
func _scene(size: Vector2i, cover: Dictionary) -> Array[Image]:
	var pixel: int = int(cover["pixel"])
	var art := Vector2i(ceili(float(size.x) / pixel), ceili(float(size.y) / pixel))
	var view := _view(art, false)
	# Where the sea begins, and what stands on it.
	var sea_y: int = roundi(art.y * float(cover.get("sea", 0.62)))
	var middle: int = roundi(art.x * float(cover.get("middle", 0.5)))
	var sea := _sea(art, sea_y, middle + int(cover.get("sun", 0)))
	view.add_child(sea)
	var raft: Sprite2D = null
	var fin_sprite: Sprite2D = null
	if cover.get("raft", true):
		var deck: int = sea_y + roundi(_raft.get_height() * 0.28)
		raft = _put(view, _raft, Vector2i(middle - _raft.get_width() / 2, deck - _raft.get_height()))
		var fin := AtlasTexture.new()
		fin.atlas = FIN
		fin.region = FIN_FRAME
		fin_sprite = _put(view, fin.get_image(), Vector2i(middle + int(cover.get("fin", 46)), deck + int(cover.get("fin_y", 3))))
	var frames: int = int(cover.get("frames", 1))
	var raft_y: float = raft.position.y if raft != null else 0.0
	var fin_x: float = fin_sprite.position.x if fin_sprite != null else 0.0
	var images: Array[Image] = []
	for i: int in frames:
		var share: float = float(i) / frames
		(sea.material as ShaderMaterial).set_shader_parameter(SEA_CLOCK, SEA_GOES_S * (0.5 - 0.5 * cos(share * TAU)))
		if frames > 1 and raft != null:
			raft.position.y = raft_y + roundf(sin(share * TAU * 2.0))
			fin_sprite.position.x = roundf(wrapf(fin_x + share * (art.x + FIN_FRAME.size.x), -FIN_FRAME.size.x, art.x))
		await _drawn(3 if i == 0 else roundi(PAINT_FPS / float(cover["fps"])))
		var image: Image = view.get_texture().get_image()
		image.convert(Image.FORMAT_RGBA8)
		image.resize(art.x * pixel, art.y * pixel, Image.INTERPOLATE_NEAREST)
		images.append(image.get_region(Rect2i(Vector2i((art.x * pixel - size.x) / 2, (art.y * pixel - size.y) / 2), size)))
	view.queue_free()
	return images


# The title's own evening, at its own size, laid so the water begins at `sea_y` and the sun goes down
# `sun` px to the right of the raft, or as near as the painting reaches: the shore of Havana is on its left.
func _sea(art: Vector2i, sea_y: int, sun: int) -> ColorRect:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	var sea := (title.get_node(^"%Sea") as ColorRect).duplicate() as ColorRect
	title.free()
	var painted := sea.material.duplicate() as ShaderMaterial
	# The title's own water, moved by our clock and not by the engine's.
	var by_clock := Shader.new()
	by_clock.code = painted.shader.code.replace("shader_type canvas_item;", "shader_type canvas_item;\nuniform float %s = 0.0;" % SEA_CLOCK).replace("TIME", SEA_CLOCK)
	painted.shader = by_clock
	# The clouds stand still, so a cover is the same each time and one that moves can go round.
	painted.set_shader_parameter(&"cloud_pace", 0.0)
	sea.material = painted
	sea.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sea.size = VIEW
	var left: float = clampf(sun - float(painted.get_shader_parameter(SUN_X)), art.x - VIEW.x, 0.0)
	sea.position = Vector2(roundf(left), sea_y - float(painted.get_shader_parameter(HORIZON)))
	return sea


func _put(view: SubViewport, image: Image, at: Vector2i) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = false
	sprite.position = Vector2(at)
	view.add_child(sprite)
	return sprite


func _view(size: Vector2i, clear: bool) -> SubViewport:
	var view := SubViewport.new()
	view.size = size
	view.transparent_bg = clear
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	return view


func _drawn(frames: int = 3) -> void:
	for i: int in frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _taken(view: SubViewport) -> Image:
	await _drawn()
	var image: Image = view.get_texture().get_image()
	view.queue_free()
	return image
