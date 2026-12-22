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
const FIN_FRAME: Rect2 = Rect2(0.0, 0.0, 32.0, 16.0)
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
const LOGO_SHARE: float = 0.92
## The title's sea, as its shader names these; one it no longer has is left alone.
const HORIZON: StringName = &"horizon"
const SUN_X: StringName = &"sun_x"
const VIEW_SIZE: StringName = &"view_size"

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
		await _save(await _cover(cover), cover["file"])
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


# A cover of `size` pixels, each picture pixel `pixel` of them wide: the title's evening sea with the sun
# low in the middle, the raft in front of it, a fin behind the raft and the logo above.
func _cover(cover: Dictionary) -> Image:
	var size := Vector2i(int(cover["size"][0]), int(cover["size"][1]))
	var pixel: int = int(cover["pixel"])
	var art := Vector2i(ceili(float(size.x) / pixel), ceili(float(size.y) / pixel))
	var clear: bool = cover.get("clear", false)
	var view := _view(art, clear)
	# Where the sea begins, and what stands on it.
	var sea_y: int = roundi(art.y * float(cover.get("sea", 0.62)))
	var middle: int = roundi(art.x * float(cover.get("middle", 0.5)))
	if not clear:
		view.add_child(_sea(art, sea_y, middle))
	if cover.get("raft", true) and not clear:
		var deck: int = sea_y + roundi(_raft.get_height() * 0.28)
		_put(view, _raft, Vector2i(middle - _raft.get_width() / 2, deck - _raft.get_height()))
		var fin := AtlasTexture.new()
		fin.atlas = FIN
		fin.region = FIN_FRAME
		_put(view, fin.get_image(), Vector2i(middle + int(cover.get("fin", 46)), deck + int(cover.get("fin_y", -4))))
	if cover.get("logo", true):
		var times: int = maxi(1, floori(art.x * float(cover.get("logo_share", LOGO_SHARE)) / _logo.get_width()))
		var logo: Image = _logo.duplicate() as Image
		logo.resize(logo.get_width() * times, logo.get_height() * times, Image.INTERPOLATE_NEAREST)
		var top: int = roundi(art.y * float(cover.get("logo_y", 0.1)))
		if clear:
			top = (art.y - logo.get_height()) / 2
		_put(view, logo, Vector2i(roundi(art.x * float(cover.get("logo_x", 0.5))) - logo.get_width() / 2, top))
	var image: Image = await _taken(view)
	image.resize(art.x * pixel, art.y * pixel, Image.INTERPOLATE_NEAREST)
	return image.get_region(Rect2i(Vector2i((art.x * pixel - size.x) / 2, (art.y * pixel - size.y) / 2), size))


# The title's own sea, laid so its horizon and its sun fall where the cover wants them. It keeps the
# title's height, so the sun keeps its size.
func _sea(art: Vector2i, sea_y: int, middle: int) -> ColorRect:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	var sea := (title.get_node(^"%Sea") as ColorRect).duplicate() as ColorRect
	title.free()
	var laid := Vector2(maxf(VIEW.x, art.x), maxf(VIEW.y, art.y * 1.7))
	sea.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sea.size = laid
	var material := (sea.material as ShaderMaterial).duplicate() as ShaderMaterial
	var names: Array[StringName] = []
	for uniform: Dictionary in material.shader.get_shader_uniform_list():
		names.append(uniform["name"])
	var horizon: float = 0.5
	for pair: Array in [[HORIZON, horizon], [SUN_X, 0.5], [VIEW_SIZE, laid]]:
		if names.has(pair[0]):
			material.set_shader_parameter(pair[0], pair[1])
	sea.material = material
	sea.position = Vector2(roundf(middle - laid.x * 0.5), roundf(sea_y - laid.y * horizon))
	return sea


func _put(view: SubViewport, image: Image, at: Vector2i) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = false
	sprite.position = Vector2(at)
	view.add_child(sprite)


func _view(size: Vector2i, clear: bool) -> SubViewport:
	var view := SubViewport.new()
	view.size = size
	view.transparent_bg = clear
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	return view


func _drawn() -> void:
	for i: int in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _taken(view: SubViewport) -> Image:
	await _drawn()
	var image: Image = view.get_texture().get_image()
	view.queue_free()
	return image
