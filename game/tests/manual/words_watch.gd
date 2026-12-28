extends "res://tests/manual/run_bot_movie.gd"
## una-vuelta-mas: plays a run-bot run and looks for words over words: two texts drawn one on the other, a text that a
## box drawn after it cuts in two (a box that hides a text whole is a window in front of it, and is right), and a text
## in the world that the picture's edge cuts. It knows labels, the names beside the arrows and the plates of friends'
## phrases for texts, and windows, bubbles, bosses' bars, plain colours and arrows for boxes; not the words of buttons.
## It looks once each drawn picture, `--every` seconds of the run apart: with 0.5 it can miss what lasts less than
## half a second, and a pair of three looks can last a second and a half. But what moves finds its place a picture or two
## late whatever `--every` is, a blink in play: a finer run (0.1) tells that from what stays. Several pairs of the same
## pieces are one.
## With a window it keeps a picture of a pair that lasted three looks in a row (`--shoot=1`: one), up to MAX_SHOTS
## pairs: that of its longest time, at its last look. With friends (`--party=4`) the HUD is a host's, with their window
## and their marks.
## From the repository root:
##   xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 \
##     --fixed-fps 30 res://tests/manual/words_watch.tscn -- --seed=2 --policy=attentive --party=1 --every=0.5 \
##     --lang=en [--large] [--calls=6] --out=<dir>
## It writes <dir>/words.json, {"<upper> / <lower>": {"looks", "longest", "upper", "lower", ...}}, the pairs that
## last longest first; `longest` counts looks in a row and `seconds` is what they are of the run. Two name tags
## that meet are two people who meet: read the list, it does not judge. The mark over a sleeper is left out: its
## keeper stands still in this film (KEEP_PAUSED). With `--calls=6` a friend says a phrase of the wheel each 6 s of the
## run (bots do not), and it prints how many looks each was read over them, on a plate, and nowhere.

const LOOK_EVERY_FRAMES: int = 1
## A text's rows are taller than its letters: this much of a row, above and below, is air.
const AIR_PX: float = 2.0
## Texts and boxes fainter than this are on their way in or out.
const SEEN: float = 0.45
## A plain colour as thick as this hides what is under it.
const COVERS: float = 0.9
const MAX_SHOTS: int = 80
const EVERYWHERE: Rect2 = Rect2(-10000.0, -10000.0, 20000.0, 20000.0)

## Seconds of the run between two phrases of the wheel, or 0 for none.
var calls_s: float = 0.0
## A pair is worth a picture once it has lasted this many looks (`--shoot=1`: at the first).
var shoot_at: int = 3
var pairs: Dictionary[String, Dictionary] = {}
var out_path: String = "user://words"
var _frames: int = 0
var _index: int = 0
var _hud: RunHud = null
var _words: Array[Dictionary] = []
var _boxes: Array[Dictionary] = []
var _shots: int = 0
var _calls: int = 0
var _lost: int = 0
var _told: Dictionary[String, int] = {"over them": 0, "on a plate": 0, "nowhere": 0}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_path = arg.trim_prefix("--out=")
		elif arg.begins_with("--shoot="):
			shoot_at = int(arg.trim_prefix("--shoot="))
		elif arg.begins_with("--calls="):
			calls_s = float(arg.trim_prefix("--calls="))
	DirAccess.make_dir_recursive_absolute(out_path)
	super()
	tree_exiting.connect(_write)
	# Once the picture is drawn: before that the HUD has not found its places yet, and nobody sees it.
	RenderingServer.frame_post_draw.connect(_on_drawn)


# The bots play in one offline session, and the shell would give it the HUD of somebody who plays alone.
func _on_node_added(node: Node) -> void:
	super(node)
	if node is RunHud and party > 1:
		var hosting := ENetMultiplayerPeer.new()
		if hosting.create_server(0, 1) == OK:
			multiplayer.multiplayer_peer = hosting
			_play_offline.call_deferred(hosting)


func _play_offline(hosting: ENetMultiplayerPeer) -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	hosting.close()


func _on_drawn() -> void:
	_frames += 1
	_keep_time()
	if _frames % LOOK_EVERY_FRAMES != 0:
		return
	_words.clear()
	_boxes.clear()
	_index = 0
	_look(get_tree().root, false, 0, 1.0, EVERYWHERE)
	_judge()
	if calls_s > 0.0 and _hud != null and is_instance_valid(_hud) and is_instance_valid(_hud.session):
		_count_calls(_hud)
		if _frames % maxi(roundi(calls_s / every_s), 1) == 0:
			_call_out(_hud.session)


# Bubbles, what rises over a body and the dark between two places go by the player's own clock (EarClock), which takes the film's haste for a
# party that sleeps: one drawn picture was a thirtieth of a second to them, and they stayed up for many times their time.
func _keep_time() -> void:
	var missed_s: float = every_s - 1.0 / MOVIE_FPS
	if missed_s <= 0.0:
		return
	for node: Node in get_tree().get_nodes_in_group(SpeechBubble.GROUP):
		var bubble := node as SpeechBubble
		if bubble != null:
			bubble._age_s += missed_s
			bubble._left_s -= missed_s
			if bubble._cut_s > 0.0:
				bubble._cut_s += missed_s
	for fade: Node in get_tree().root.find_children("ScreenFade", "ScreenFade", true, false):
		(fade as ScreenFade).advance(missed_s)
	# What rises over a body stayed up while the body walked away from it, and was written on whoever it met.
	if _hud != null and is_instance_valid(_hud):
		for followed: ChangeFloats._Followed in _hud.floats._bodies.values():
			_hud.floats._move(followed, missed_s)
		_age_motions(_hud, missed_s)


# A window that steps out of another's way is there in four pictures of sixty a second, which here were over a second.
func _age_motions(from: Node, missed_s: float) -> void:
	for node: Node in from.get_children(true):
		if node is HudPop or node is HudGhost:
			node.call(&"_process", missed_s)
		else:
			_age_motions(node, missed_s)


# The next friend says the next phrase of the wheel.
func _call_out(session: CoopSession) -> void:
	var friends: Array[int] = []
	for peer: int in session.peer_ids():
		if peer != _hud.local_peer:
			friends.append(peer)
	if friends.is_empty():
		return
	session.show_quick_chat.rpc(friends[_calls % friends.size()], _calls % QuickChatPhrases.SLOTS)
	_calls += 1


# Where the phrases that are up now can be read.
func _count_calls(hud: RunHud) -> void:
	for shout: PartyMarks.Shout in hud.party_marks.shouts if hud.party_marks != null else []:
		if shout.marks_spot:
			continue
		var bubble: SpeechBubble = shout.bubble if is_instance_valid(shout.bubble) else null
		if shout.plate.has_area():
			_told["on a plate"] += 1
		elif bubble != null and bubble.visible and not bubble.tucked:
			_told["over them"] += 1
		elif bubble != null or shout.tucked:
			_told["nowhere"] += 1
			if _lost != shout.get_instance_id():
				_lost = shout.get_instance_id()
				print("WORDS nowhere at look %d: %s, from %s" % [_frames, shout.text, shout.point])


# `inside`: what the lists that scroll leave to be seen of what they hold.
func _look(from: Node, in_world: bool, layer: int, seen: float, inside: Rect2) -> void:
	if from is CanvasLayer:
		if not (from as CanvasLayer).visible:
			return
		layer = (from as CanvasLayer).layer
		if from is BossBar and (from as BossBar).drawn_rect().has_area():
			_boxes.append({"order": 1000000000 + (layer + 100) * 1000000, "rect": (from as BossBar).drawn_rect(), "what": "BossBar", "node": from, "in_world": false})
	var item := from as CanvasItem
	if item != null:
		if not item.visible:
			return
		seen *= item.modulate.a
		_index += 1
		if seen * item.self_modulate.a >= SEEN:
			var words: int = _words.size()
			var boxes: int = _boxes.size()
			_note(item, in_world, layer)
			for noted: Dictionary in _words.slice(words) + _boxes.slice(boxes):
				noted["rect"] = (noted["rect"] as Rect2).intersection(inside)
				noted["in_world"] = in_world
		var holder := item as Control
		if holder != null and holder.clip_contents:
			inside = inside.intersection(_on_view(holder, Rect2(Vector2.ZERO, holder.size), in_world))
	if from is RunHud:
		_hud = from as RunHud
	for child: Node in from.get_children(true):
		_look(child, in_world or from is SubViewport, layer, seen, inside)


func _note(item: CanvasItem, in_world: bool, layer: int) -> void:
	var order: int = (0 if in_world else 1000000000) + (layer + 100) * 1000000 + item.z_index * 100000 + _index
	var label := item as Label
	if label != null and label.name != RestKeeper.MARK_NAME and not label.text.strip_edges().is_empty() and label.visible_characters != 0:
		_words.append({"order": order, "rect": _on_view(label, _letters(label), in_world), "what": _name_of(label), "text": label.atr(label.text), "node": label})
	elif item is PanelContainer or item is Panel:
		var plate: StyleBox = (item as Control).get_theme_stylebox(&"panel")
		if plate is StyleBoxEmpty or (plate is StyleBoxFlat and (plate as StyleBoxFlat).bg_color.a < SEEN):
			return
		_boxes.append({"order": order, "rect": _on_view(item as Control, Rect2(Vector2.ZERO, (item as Control).size), in_world), "what": _name_of(item), "node": item})
	elif item is ColorRect:
		# The black between two places; a shader's own rect lets the picture through.
		if item.material == null and item.modulate.a * (item as ColorRect).color.a >= COVERS:
			_boxes.append({"order": order, "rect": _on_view(item as Control, Rect2(Vector2.ZERO, (item as Control).size), in_world), "what": _name_of(item), "node": item})
	elif item is TeammatePointers:
		for mark: TeammatePointers.Mark in (item as TeammatePointers).pointers():
			_boxes.append({"order": order, "rect": mark.rect, "what": "TeammatePointers", "node": item})
			if mark.name_rect.has_area():
				_words.append({"order": order, "rect": mark.name_rect.grow(-AIR_PX), "what": "TeammatePointers/Name", "text": mark.player_name, "node": item})
	elif item is SpeechBubble:
		var bubble := item as SpeechBubble
		if bubble.label != null and not bubble.label.text.is_empty():
			_boxes.append({"order": order, "rect": _on_view(bubble, bubble._plate(), in_world), "what": "SpeechBubble", "node": item})
	elif item is SiteArrow:
		if (item as SiteArrow).shown():
			_boxes.append({"order": order, "rect": (item as SiteArrow).arrow_rect(), "what": "SiteArrow", "node": item})
	elif item is EdgeSign:
		var whole: Rect2 = (item as SmokeSigns).smoke_rect() if item is SmokeSigns else (item as InlandSign).rag_rect()
		if whole.has_area():
			_boxes.append({"order": order, "rect": EdgeSign.window_in(whole), "what": "EdgeSign", "node": item})
	elif item is PartyMarks:
		for plate: Rect2 in (item as PartyMarks).plate_rects():
			_words.append({"order": order, "rect": plate.grow(-AIR_PX), "what": "PartyMarks", "text": "(a friend's mark)", "node": item})


# The letters of a text in its own pixels: a title's box is wider than its words.
static func _letters(label: Label) -> Rect2:
	var settings: LabelSettings = label.label_settings
	var font: Font = settings.font if settings != null and settings.font != null else label.get_theme_font(&"font")
	var font_size: int = settings.font_size if settings != null else label.get_theme_font_size(&"font_size")
	var wide: float = label.size.x
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF or label.get_line_count() == 1:
		wide = minf(wide, font.get_multiline_string_size(label.atr(label.text), HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x)
	var tall: float = minf(label.size.y, float(label.get_line_count() * label.get_line_height()))
	var at := Vector2.ZERO
	match label.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_CENTER: at.x = (label.size.x - wide) / 2.0
		HORIZONTAL_ALIGNMENT_RIGHT: at.x = label.size.x - wide
	match label.vertical_alignment:
		VERTICAL_ALIGNMENT_CENTER: at.y = (label.size.y - tall) / 2.0
		VERTICAL_ALIGNMENT_BOTTOM: at.y = label.size.y - tall
	return Rect2(at, Vector2(wide, tall)).grow_individual(0.0, -AIR_PX, 0.0, -AIR_PX)


func _on_view(drawn: CanvasItem, part: Rect2, in_world: bool) -> Rect2:
	var rect: Rect2 = drawn.get_global_transform_with_canvas() * part
	if not in_world or _hud == null or not is_instance_valid(_hud):
		return rect
	var from: Vector2 = _hud.world_to_hud(rect.position)
	return Rect2(from, _hud.world_to_hud(rect.end) - from)


# The last two names of its path, without the numbers the engine gives.
static func _name_of(node: Node) -> String:
	var names := PackedStringArray()
	var at: Node = node
	while at != null and names.size() < 3:
		var own: String = String(at.name)
		if own.begins_with("@"):
			own = "" if at == node or names.size() < 2 else own.get_slice("@", 1)
			var script: Script = at.get_script() as Script
			own = script.resource_path.get_file().get_basename() if script != null else at.get_class()
		names.insert(0, own.rstrip("0123456789"))
		at = at.get_parent()
	return "/".join(names)


func _judge() -> void:
	var view := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	for low: Dictionary in _words:
		var words: Rect2 = low["rect"]
		if not words.has_area() or not view.intersects(words):
			continue
		if low["in_world"] and not view.grow(1.0).encloses(words):
			_keep("edge", {"what": "the picture's edge", "rect": view}, low)
		var cut_by: Array[Dictionary] = []
		var hidden: bool = false
		for box: Dictionary in _boxes:
			if box["order"] <= low["order"] or (box["node"] as Node).is_ancestor_of(low["node"] as Node):
				continue
			var plate: Rect2 = box["rect"]
			if plate.encloses(words):
				hidden = true
			elif _meet(plate, words):
				cut_by.append(box)
		if hidden:
			continue
		for box: Dictionary in cut_by:
			_keep("cut", box, low)
		for high: Dictionary in _words:
			if high["order"] > low["order"] and _meet(high["rect"], words):
				_keep("over", high, low)


static func _meet(a: Rect2, b: Rect2) -> bool:
	var both: Rect2 = a.intersection(b)
	return both.size.x >= 2.0 and both.size.y >= 2.0


func _keep(kind: String, high: Dictionary, low: Dictionary) -> void:
	var key: String = "%s / %s" % [high["what"], low["what"]]
	if not pairs.has(key):
		pairs[key] = {"looks": 0, "longest": 0, "row": 0, "last": -1, "kind": kind, "upper": "", "lower": "", "at": "", "shot": ""}
	var pair: Dictionary = pairs[key]
	if pair["last"] == _frames:
		return
	pair["row"] = pair["row"] + 1 if pair["last"] == _frames - LOOK_EVERY_FRAMES else 1
	pair["last"] = _frames
	pair["looks"] += 1
	if pair["row"] <= pair["longest"]:
		return
	pair["longest"] = pair["row"]
	pair["upper"] = high.get("text", "")
	pair["lower"] = low["text"]
	pair["seconds"] = snappedf(pair["longest"] * LOOK_EVERY_FRAMES * every_s, 0.01)
	pair["at"] = str((high["rect"] as Rect2).intersection(low["rect"]))
	if pair["row"] >= shoot_at and DisplayServer.get_name() != "headless":
		if pair["shot"].is_empty() and _shots < MAX_SHOTS:
			_shots += 1
			pair["shot"] = "%02d.png" % _shots
		if not pair["shot"].is_empty():
			get_tree().root.get_texture().get_image().save_png(out_path.path_join(pair["shot"]))


func _write() -> void:
	var keys: Array = pairs.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return pairs[a]["longest"] > pairs[b]["longest"])
	var told: Dictionary = {}
	for key: String in keys:
		told[key] = pairs[key]
	var file := FileAccess.open(out_path.path_join("words.json"), FileAccess.WRITE)
	if file == null:
		push_error("words_watch: cannot write in %s" % out_path)
		return
	file.store_string(JSON.stringify(told, "\t", false))
	file.close()
	print("WORDS %d pairs in %d looks, in %s" % [pairs.size(), _frames / LOOK_EVERY_FRAMES, out_path])
	if calls_s > 0.0:
		print("WORDS %d calls, looks: %s" % [_calls, _told])
