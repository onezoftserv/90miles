extends "res://tests/manual/run_bot_movie.gd"
## el-ingles-al-dia: plays a run-bot run in one language, looks at every label the screen draws and writes
## down each text with where it was and what is wrong with it: a line in the other language, rows cut, an
## end trimmed, part of it off the view or hidden by a box that clips. It draws nothing and needs no
## window. From the repository root, one run (seed 2 takes about three minutes):
##   godot --headless --path game --fixed-fps 30 res://tests/manual/label_watch.tscn -- \
##     --seed=2 --policy=attentive --party=1 --every=0.5 --lang=en --out=/tmp/labels.json
## `--look=body_woman:1:hair_6` plays it as a woman (mijo-y-mija). The file is {text: {"place": path's end, "bad": [what is wrong]}}. A text inside a scroll is never
## "hidden": the player scrolls to it.

const LOOK_EVERY_FRAMES: int = 2
## At most this many different faults are kept for one text.
const MAX_FAULTS: int = 4
const SLACK_PX: float = 1.0

var watch: LanguageWatch
var texts: Dictionary[String, Dictionary] = {}
var out_path: String = "user://labels.json"
var _frames: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_path = arg.trim_prefix("--out=")
	super()
	watch = LanguageWatch.made(language)
	tree_exiting.connect(_write)


func _process(_delta: float) -> void:
	_frames += 1
	if _frames % LOOK_EVERY_FRAMES == 0:
		_look(get_tree().root, false)


# `in_world` is inside a SubViewport: a sign or a name tag there leaves the picture as the camera moves.
func _look(from: Node, in_world: bool) -> void:
	if from is CanvasItem and not (from as CanvasItem).visible:
		return
	if from is CanvasLayer and not (from as CanvasLayer).visible:
		return
	var world: bool = in_world or from is SubViewport
	var text: String = LanguageWatch.shown_text(from)
	if not text.strip_edges().is_empty():
		_keep(from as Control, text, world)
	for child: Node in from.get_children(true):
		_look(child, world)


func _keep(drawn: Control, text: String, in_world: bool) -> void:
	if not texts.has(text):
		texts[text] = {"place": "/".join(String(drawn.get_path()).split("/").slice(-3)), "bad": []}
	var found := PackedStringArray()
	for row: String in text.split("\n", false):
		if watch.is_wrong(row.strip_edges()):
			found.append("the other language")
		# mijo-y-mija: "{mojao|mojá}" reached the screen unread.
		if row.contains("|"):
			found.append("a mark")
	if drawn is Label and drawn.is_visible_in_tree() and drawn.modulate.a > 0.1:
		found.append_array(_cuts(drawn as Label, text, in_world))
	var kept: Array = texts[text]["bad"]
	for fault: String in found:
		if not kept.has(fault) and kept.size() < MAX_FAULTS:
			kept.append(fault)


func _cuts(label: Label, text: String, in_world: bool) -> PackedStringArray:
	var found := PackedStringArray()
	if label.visible_characters < 0 and label.get_line_count() > label.get_visible_line_count():
		found.append("%d rows of %d" % [label.get_visible_line_count(), label.get_line_count()])
	var drawn := Rect2(Vector2.ZERO, label.size)
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		var wide: float = _text_width(label, text)
		if wide > label.size.x + SLACK_PX:
			if label.clip_text or label.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
				found.append("trimmed")
		elif label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			# A title's box is wider than its words: only the words have to be on the view.
			drawn = Rect2((label.size.x - wide) / 2.0, 0.0, wide, label.size.y)
	if in_world:
		return found
	var box: Control = _clip_of(label)
	if box is ScrollContainer:
		return found
	var rect: Rect2 = label.get_global_transform_with_canvas() * drawn
	var view: Rect2 = label.get_viewport_rect()
	if view.intersects(rect) and not view.grow(SLACK_PX).encloses(rect):
		found.append("off the view: %s" % rect)
	if box != null and not box.get_global_rect().grow(SLACK_PX).encloses(label.get_global_rect()):
		found.append("hidden by %s" % box.name)
	return found


static func _text_width(label: Label, text: String) -> float:
	var settings: LabelSettings = label.label_settings
	var font: Font = settings.font if settings != null and settings.font != null else label.get_theme_font(&"font")
	var font_size: int = settings.font_size if settings != null else label.get_theme_font_size(&"font_size")
	return font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x if font != null else 0.0


# The nearest box over `label` that clips what it holds, or null.
static func _clip_of(label: Label) -> Control:
	var at: Control = label.get_parent() as Control
	while at != null:
		if at.clip_contents:
			return at
		at = at.get_parent() as Control
	return null


func _write() -> void:
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		push_error("label_watch: cannot write %s" % out_path)
		return
	file.store_string(JSON.stringify(texts, "\t", false))
	file.close()
	print("LABELS %d texts, %d with a fault, in %s" % [texts.size(), texts.values().filter(func(row: Dictionary) -> bool: return not (row["bad"] as Array).is_empty()).size(), out_path])
