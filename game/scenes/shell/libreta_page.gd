class_name LibretaPage
extends Control
## The run menu's "Libreta" (libreta-page, ui-shell "Libreta page"): a paper spread over the run.
## Left, this peer's libreta so far: the promise, then every line under its "Día n · Milla m"
## header, oldest first, in a column that scrolls with the up and down keys, the D-pad or the wheel.
## Right, the route, which is the map the game has: the journey's miles as a track to scale with
## Cuba at the bottom and land at the top, a mark and "Milla n" per stop (ink once reached, hollow
## ahead), each act's name beside its stretch, and the party in red: the stop it stands on, or a
## marker between two stops during a crossing (a crossing to or from an off-graph cay rests on the
## stop left, as the journey row does). Read-only and local: it reads this peer's libreta, the island
## index every peer holds and the viewer's crossing through the run HUD, sends nothing and changes
## nothing; with exactly 1 player, offline, it is the same page. It follows the run while open (a
## co-op run goes on under the menu). Esc, the gamepad back button and "Volver" close it. The
## secret cay is never a mark.
## la-ruta-marcada: under each fork this peer knows (every stop up to the next, and the stops a
## lookout's top showed this player, kept in the libreta), the islands the stop offers, one a line by
## their short names; the island stood on and the next stop's heading in ink, the rest faded. The
## path and the heading come from the island keeper, read by name.

signal back_requested

const TEXT_VARIATION: StringName = &"HudNoteText"
const HEADER_ALPHA: float = LibretaEnding.HEADER_ALPHA
## The session's island keeper and its libreta keeper, by name (IslandTravel's and LibretaKeeper's
## scripts are not named here: the run HUD loads this page, and they load the island's scenes).
const KEEPER_PATH: NodePath = ^"Travel/Libreta"
## apuntes: the notes keeper beside it, by name for the same reason.
const APUNTES_PATH: NodePath = ^"Travel/Apuntes"
## el-album-page: the album keeper beside it, by name for the same reason.
const ALBUM_PATH: NodePath = ^"Travel/Album"
## la-medalla-avisa: the keepsakes' keeper, by name for the same reason.
const RECUERDOS_PATH: NodePath = ^"Travel/Recuerdos"
## la-ruta-marcada: the island keeper itself, by name for the same reason (its history and heading).
const TRAVEL_PATH: NodePath = ^"Travel"
## la-ruta-marcada: the fork's names, one a line under the stop's label, indented.
const FORK_INDENT_X: float = 4.0
const APUNTE_IN_USE: String = "✓ %s"
const APUNTE_KEPT: String = "· %s"
const APUNTE_WITH_PERK: String = "%s: %s"
## la-libreta-contesta: the ways off are read again this often while the page is open.
const WAYS_EVERY_MS: int = 500
## lo-que-me-pidieron: the people's keeper, by name for the same reason as the others.
const NPCS_PATH: NodePath = ^"Travel/Npcs"
const SCROLL_STEP_PX: int = 20
const SCROLL_UP: StringName = &"ui_up"
const SCROLL_DOWN: StringName = &"ui_down"
## The route's drawing, in the track's own pixels: the track's x, the space kept under the first
## stop and above the land mark, and the marks' sizes.
const TRACK_X: float = 104.0
const TRACK_PAD_PX: float = 8.0
const TRACK_TOP_PAD_PX: float = 16.0
const PIP_SIZE: Vector2 = Vector2(5.0, 5.0)
const PARTY_SIZE: Vector2 = Vector2(7.0, 7.0)
const SEA_MARK_SIZE: Vector2 = Vector2(9.0, 3.0)
const LAND_SIZE: Vector2 = Vector2(11.0, 4.0)
const LABEL_X: float = 114.0
const ACT_RIGHT_X: float = 96.0
const LINE_HEIGHT: float = 10.0
## Ink on paper: the note text's dark, and the alert red for the party.
const INK: Color = HudStyle.OUTLINE
const PARTY: Color = HudStyle.ALERT
const AHEAD_ALPHA: float = 0.55

var session: CoopSession = null
## The run HUD (asked by name for `journey_index` and `journey_progress`), or null.
var hud: Node = null
var text: HudText = HudText.load_default()
## What the page shows now: the island index (1-based), the crossing's share (-1 ashore), the
## pages written, and the language.
var index: int = 1
var progress: float = -1.0
var locale: String = Habla.locale
var _pages: Array[Dictionary] = []
var _stop_labels: Array[Label] = []
var _act_labels: Array[Label] = []
var _signature: Array = []
## apuntes: this peer's notes (null: none), listed under the lines; a press puts one in use or
## takes it out. Local, like the libreta.
var apuntes: Apuntes = null
var _apunte_buttons: Array[Button] = []
var _notes_version: int = -1
## el-album-page: this peer's album (the profile the album keeper reads; null: none), listed last.
var album: Perfil = null
var _album_version: Array = []
var _written_locale: String = ""
var _written_ways: PackedStringArray = []
var _ways_at_ms: int = 0
## The album's heading as shown (empty: no album on the page).
var album_heading: String = ""
## la-ruta-marcada: what the route knows of the forks: the island the party stood on at each stop
## (stop index to island id), the next stop's heading (empty: its first offer), the run seed the
## stops are dealt from and the farthest stop a lookout showed this peer's player.
var path: Dictionary[int, StringName] = {}
var heading: StringName = &""
var run_seed: int = 0
var seen_to: int = 0
## la-libreta-contesta: what still stands between the viewer and the sea, first on the page (WayOut);
## `follow` reads it, and it is empty at sea.
var way_out: PackedStringArray = []
## lo-que-me-pidieron: what people asked of the viewer and can still be done here (NpcKeeper's
## `errand_lines`, by name), after the ways off; read and emptied like them.
var asked: PackedStringArray = []
var _written_asked: PackedStringArray = []
## la-medalla-avisa: what the viewer can win in this run (RecuerdosKeeper's `goal_lines`,
## by name), after what was asked, ashore and at sea; read like them.
var goals: PackedStringArray = []
var _written_goals: PackedStringArray = []
## el-recetario: what the viewer can make where they stand, and at a bench, with what each asks for
## (Recetario, through the run HUD), after what was asked; read and emptied like them.
var make_here: PackedStringArray = []
var make_bench: PackedStringArray = []
## lo-armado-cumple: what each line of `make_here` is for, faded under it (a bench reads its own out).
var make_notes: PackedStringArray = []
var _written_make: Array[PackedStringArray] = []
# One column of name labels per fork marked (deal order, top to bottom), and each column's stop.
var _fork_rows: Array[Array] = []
var _fork_stops: PackedInt32Array = []

@onready var page: PanelContainer = %Page
@onready var title_label: Label = %Title
@onready var scroll: ScrollContainer = %Scroll
@onready var route_title: Label = %RouteTitle
@onready var where_label: Label = %Where
@onready var act_label: Label = %Act
@onready var back_button: Button = %Back
@onready var _lines: VBoxContainer = %Lines
@onready var _track: Control = %Track


func _ready() -> void:
	back_button.pressed.connect(back_requested.emit)
	_track.draw.connect(_draw_track)
	_track.resized.connect(_place_labels)
	back_button.grab_focus()
	follow()


## Follows `run_session`'s run from now on, reading the party's place through `run_hud`.
func bind(run_session: CoopSession, run_hud: Node = null) -> void:
	session = run_session
	hud = run_hud
	follow()


func _process(_delta: float) -> void:
	follow()


## Reads the run again and redraws what changed. Without a session it keeps what `show_state` set.
func follow() -> void:
	if not is_node_ready() or session == null or not is_instance_valid(session):
		return
	var at_index: int = 1
	var at_progress: float = -1.0
	if hud != null and is_instance_valid(hud) and hud.has_method(&"journey_index") and hud.has_method(&"journey_progress"):
		at_index = hud.call(&"journey_index")
		at_progress = hud.call(&"journey_progress")
	apuntes = apuntes_of(session)
	var keeper: Node = session.get_node_or_null(ALBUM_PATH)
	album = keeper.get(&"perfil") as Perfil if keeper != null else null
	# la-ruta-marcada: the island stood on at each stop and the next stop's heading, from the keeper.
	var stop_path: Dictionary = {}
	var next_heading: StringName = &""
	var travel: Node = session.get_node_or_null(TRAVEL_PATH)
	if travel != null:
		var history := travel.get(&"history") as IslandHistory
		if history != null:
			for entry: IslandHistory.Entry in history.entries:
				if not entry.off_graph:
					stop_path[entry.index] = entry.layout_id
		if travel.has_method(&"next_heading"):
			next_heading = travel.call(&"next_heading")
	if Time.get_ticks_msec() >= _ways_at_ms:
		_ways_at_ms = Time.get_ticks_msec() + WAYS_EVERY_MS
		way_out = _ways_off()
		var people: Node = session.get_node_or_null(NPCS_PATH)
		make_here = _recipes(false)
		make_bench = _recipes(true)
		make_notes = hud.call(&"recipe_notes") if hud != null and is_instance_valid(hud) and hud.has_method(&"recipe_notes") else PackedStringArray()
		asked = people.call(&"errand_lines") if people != null else PackedStringArray()
		var keepsakes: Node = session.get_node_or_null(RECUERDOS_PATH)
		goals = keepsakes.call(&"goal_lines") if keepsakes != null else PackedStringArray()
	show_state(book_of(session), at_index, at_progress, CoopSession.locale_of(session), stop_path, next_heading)


## Shows `libreta` (null: no line), the party on island `island_index` and `sea_progress` (0 to 1)
## of the way through the crossing that leaves it, or ashore (negative), in `in_locale`.
## la-ruta-marcada: `stop_path` maps a stop's index to the island the party stood on there and
## `next_heading` is the next stop's heading (empty: its first offer); the libreta gives the run seed
## and how far a lookout showed this player.
func show_state(libreta: Libreta, island_index: int, sea_progress: float, in_locale: String = Habla.locale, stop_path: Dictionary = {}, next_heading: StringName = &"") -> void:
	var pages: Array[Dictionary] = pages_of(libreta, in_locale)
	var mile_now: int = Journey.mile_between(island_index, sea_progress) if sea_progress >= 0.0 else Journey.mile_at(island_index)
	var notes_version: int = apuntes.version if apuntes != null else -1
	var album_version: Array = [album.album_seen.size(), album.album_killed.size()] if album != null else []
	var book_seed: int = libreta.run_seed if libreta != null else 0
	var book_seen: int = libreta.seen_to if libreta != null else 0
	var signature: Array = [island_index, sea_progress >= 0.0, mile_now, pages.size(), in_locale, Journey.data(), notes_version, album_version, book_seed, book_seen, stop_path, next_heading, way_out, asked, goals, make_here, make_bench]
	if signature == _signature:
		return
	_signature = signature
	index = island_index
	progress = sea_progress
	locale = in_locale
	run_seed = book_seed
	seen_to = book_seen
	path.assign(stop_path)
	heading = next_heading
	title_label.text = text.line(&"libreta_title", locale)
	route_title.text = text.line(&"libreta_route", locale)
	where_label.text = text.line(&"journey_mile", locale) % [mile(), Journey.total_miles()]
	act_label.text = text.line(&"route_at_sea", locale) if at_sea() else Journey.act_name(Journey.act(index), locale.begins_with("en"))
	if pages != _pages or way_out != _written_ways or asked != _written_asked or goals != _written_goals or [make_here, make_bench] != _written_make or notes_version != _notes_version or album_version != _album_version or in_locale != _written_locale:
		_pages = pages
		_written_ways = way_out
		_written_asked = asked
		_written_goals = goals
		_written_make = [make_here, make_bench]
		_notes_version = notes_version
		_album_version = album_version
		_written_locale = in_locale
		_write_pages()
	_build_labels()
	_track.queue_redraw()


# la-libreta-contesta: WayOut's lines, asked through the run HUD (it knows the viewer and the island).
func _ways_off() -> PackedStringArray:
	if hud == null or not is_instance_valid(hud) or not hud.has_method(&"way_out_lines"):
		return PackedStringArray()
	return hud.call(&"way_out_lines")


# el-recetario: Recetario's lines, asked the same way.
func _recipes(at_bench: bool) -> PackedStringArray:
	if hud == null or not is_instance_valid(hud) or not hud.has_method(&"recipe_lines"):
		return PackedStringArray()
	return hud.call(&"recipe_lines", at_bench)


## This peer's libreta in `run_session`, or null: the keeper's, made on first use once this peer's
## player exists (its slot picks the promise).
static func book_of(run_session: CoopSession) -> Libreta:
	var keeper: Node = run_session.get_node_or_null(KEEPER_PATH) if run_session != null and is_instance_valid(run_session) else null
	if keeper == null:
		return null
	var kept := keeper.get(&"libreta") as Libreta
	if kept == null and keeper.has_method(&"book") and run_session.body(run_session.multiplayer.get_unique_id()) != null:
		kept = keeper.call(&"book") as Libreta
	return kept


## apuntes: this peer's notes in `run_session`, or null.
static func apuntes_of(run_session: CoopSession) -> Apuntes:
	var keeper: Node = run_session.get_node_or_null(APUNTES_PATH) if run_session != null and is_instance_valid(run_session) else null
	return keeper.get(&"apuntes") as Apuntes if keeper != null else null


## apuntes: the notes' buttons, oldest note first (none before the first note).
func apunte_buttons() -> Array[Button]:
	return _apunte_buttons


## apuntes: puts the note on `creature_id` in use or takes it out, and redraws.
func toggle_apunte(creature_id: StringName) -> void:
	if apuntes == null or not apuntes.toggle(creature_id):
		return
	_signature = []
	if session != null and is_instance_valid(session):
		follow()
	else:
		_notes_version = apuntes.version
		_write_pages()
	for button: Button in _apunte_buttons:
		if button.get_meta(&"apunte", &"") == creature_id:
			button.grab_focus()


## The page's entries, oldest first, each {header, text}: the promise, then every line written.
static func pages_of(libreta: Libreta, in_locale: String = Habla.locale) -> Array[Dictionary]:
	var pages: Array[Dictionary] = []
	if libreta == null:
		return pages
	var all: Array[Dictionary] = []
	if libreta.promise() != null:
		all.append(libreta.promise_entry())
	all.append_array(libreta.entries)
	if libreta.landed():
		all.append(libreta.landing)
	for entry: Dictionary in all:
		pages.append({"header": Libreta.header(entry, in_locale), "text": Libreta.text(entry, in_locale)})
	return pages


func at_sea() -> bool:
	return progress >= 0.0


## Miles from Cuba now.
func mile() -> int:
	return Journey.mile_between(index, progress) if at_sea() else Journey.mile_at(index)


## The headers and the texts written, top to bottom.
func headers() -> PackedStringArray:
	var found := PackedStringArray()
	for entry: Dictionary in _pages:
		found.append(entry["header"])
	return found


func texts() -> PackedStringArray:
	var found := PackedStringArray()
	for entry: Dictionary in _pages:
		found.append(entry["text"])
	return found


## One entry per stop, island 1 first: its `mile`, its `label` ("Milla 20"), its `state`
## (JourneyRow.Stop) and its `y` on the track.
func stop_marks() -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var states: Array[JourneyRow.Stop] = JourneyRow.stop_states(index, at_sea())
	for i: int in states.size():
		var at: int = Journey.mile_at(i + 1)
		marks.append({"mile": at, "label": text.line(&"route_mile", locale) % at, "state": states[i], "y": mile_y(float(at))})
	return marks


## la-ruta-marcada: one entry per fork the route marks, nearest Cuba first: its stop `index`, its `y`
## on the track and its `options` in deal order, each with its island `id`, its short `name` and
## whether it is in ink (`inked`: the island stood on at a stop passed or now, the next stop's
## heading). Known: every stop up to the next, and up to the farthest a lookout showed this player.
func fork_marks() -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var known: int = mini(maxi(index + 1, seen_to), Journey.island_count())
	for stop: int in range(1, known + 1):
		var offered: Array[StringName] = Journey.offers(stop, run_seed)
		if offered.size() < 2:
			continue
		var inked: StringName = &""
		if stop <= index:
			inked = path.get(stop, &"")
		elif stop == index + 1:
			inked = heading if offered.has(heading) else offered[0]
		var options: Array[Dictionary] = []
		for id: StringName in offered:
			options.append({"id": id, "name": short_name_of(id, locale), "inked": id == inked})
		marks.append({"index": stop, "y": mile_y(float(Journey.mile_at(stop))), "options": options})
	return marks


## la-ruta-marcada: island `id`'s short name in `in_locale` (a chain's short name, else its name).
static func short_name_of(id: StringName, in_locale: String) -> String:
	var chain: ChainData = GameState.content.get_entry(&"chains", id) as ChainData if GameState.content != null else null
	return chain.short_name(in_locale) if chain != null else Journey.island_name(id, in_locale)


## la-ruta-marcada: every label of the forks' names, for the tests.
func fork_labels() -> Array[Label]:
	var labels: Array[Label] = []
	for row: Array in _fork_rows:
		for label: Label in row:
			labels.append(label)
	return labels


## la-ruta-marcada: the name labels under stop `stop`'s fork, top to bottom (empty: no fork marked).
func fork_labels_at(stop: int) -> Array[Label]:
	var labels: Array[Label] = []
	var row_at: int = _fork_stops.find(stop)
	if row_at >= 0:
		labels.assign(_fork_rows[row_at])
	return labels


## la-ruta-marcada: the names under stop `stop`'s fork, top to bottom, and their tones (`inked`:
## true for ink); empty when the route marks no fork there.
func fork_names(stop: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var row_at: int = _fork_stops.find(stop)
	if row_at < 0:
		return found
	for label: Label in _fork_rows[row_at]:
		found.append({"name": label.text, "inked": label.modulate.a >= 1.0})
	return found


## The acts' names as the route shows them, the first act first.
func act_names() -> PackedStringArray:
	var names := PackedStringArray()
	for label: Label in _act_labels:
		names.append(label.text)
	return names


## The y of `miles` on the track, in the track's own pixels: mile 0 at the bottom, land at the top.
func mile_y(miles: float) -> float:
	var total: float = float(Journey.total_miles())
	var length: float = _track.size.y - TRACK_PAD_PX - TRACK_TOP_PAD_PX
	var share: float = clampf(miles / total, 0.0, 1.0) if total > 0.0 else 0.0
	return roundf(_track.size.y - TRACK_PAD_PX - length * share)


## The party's mark on the track, in the track's own pixels.
func party_rect() -> Rect2:
	var extent: Vector2 = SEA_MARK_SIZE if at_sea() else PARTY_SIZE
	return _centred(mile_y(float(mile())), extent)


func page_rect() -> Rect2:
	return page.get_global_rect()


func track_rect() -> Rect2:
	return _track.get_global_rect()


## Every label of the route (the stops', the land's and the acts'), for the tests.
func route_labels() -> Array[Label]:
	var labels: Array[Label] = []
	labels.append_array(_stop_labels)
	labels.append_array(_act_labels)
	return labels


# Before the GUI's focus moves: up and down scroll the libreta's column.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var step: int = 0
	if event.is_action_pressed(SCROLL_DOWN, true):
		step = SCROLL_STEP_PX
	elif event.is_action_pressed(SCROLL_UP, true):
		step = -SCROLL_STEP_PX
	if step == 0:
		return
	scroll.scroll_vertical += step
	get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


func _write_pages() -> void:
	for child: Node in _lines.get_children():
		_lines.remove_child(child)
		child.queue_free()
	_write_section(&"way_out_title", way_out)
	_write_section(&"errand_title", asked)
	_write_section(&"goal_title", goals)
	_write_section(&"make_here_title", make_here, make_notes)
	_write_section(&"make_bench_title", make_bench)
	for entry: Dictionary in _pages:
		var box := VBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_constant_override(&"separation", 0)
		var head := _label(entry["header"], true)
		head.modulate.a = HEADER_ALPHA
		box.add_child(head)
		box.add_child(_label(entry["text"], true))
		_lines.add_child(box)
	_write_apuntes()
	_write_album()


# One headed block of `lines` at the page's foot so far, each with its own of `notes` faded under it when
# there is one; nothing without lines.
func _write_section(title: StringName, lines: PackedStringArray, notes: PackedStringArray = []) -> void:
	if lines.is_empty():
		return
	var block := VBoxContainer.new()
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_theme_constant_override(&"separation", 2)
	var head := _label(text.line(title, locale), true)
	head.modulate.a = HEADER_ALPHA
	block.add_child(head)
	for i: int in lines.size():
		block.add_child(_label(lines[i], true))
		if i < notes.size() and not notes[i].is_empty():
			var note := _label(notes[i], true)
			note.modulate.a = HEADER_ALPHA
			block.add_child(note)
	_lines.add_child(block)


## el-album-page: the album's rows as shown, in order (tests read them).
func album_texts() -> PackedStringArray:
	var found := PackedStringArray()
	for child: Node in _lines.get_children():
		if child.has_meta(&"album"):
			found.append((child as Label).text)
	return found


# el-album-page (Don't Starve Together's scrapbook): after the notes, the album: a heading with how
# many kinds this install has met out of all, then one row per kind. A kind met shows its name and
# the line said when it was first seen, and "cazado" once one was killed; the kinds never met share
# one line with how many there are.
func _write_album() -> void:
	album_heading = ""
	if album == null:
		return
	var rows: Array[Dictionary] = album.album_listing(locale)
	if rows.is_empty():
		return
	var seen: int = 0
	for row: Dictionary in rows:
		if row["seen"]:
			seen += 1
	album_heading = text.line(&"album_title", locale) % [seen, rows.size()]
	var head := _label(album_heading, true)
	head.modulate.a = HEADER_ALPHA
	_lines.add_child(head)
	for row: Dictionary in rows:
		if not row["seen"]:
			continue
		var shown: String = text.line(&"album_row", locale) % [row["name"], row["line"]]
		if row["killed"]:
			shown += text.line(&"album_killed", locale)
		var label := _label(shown, true)
		label.set_meta(&"album", row["id"])
		_lines.add_child(label)
	# la-libreta-contesta: those never met are one line with how many, not one line each.
	if seen < rows.size():
		var left := _label(text.line(&"album_unseen", locale) % (rows.size() - seen), true)
		left.set_meta(&"album", &"")
		left.modulate.a = AHEAD_ALPHA
		_lines.add_child(left)


# apuntes: under the lines, the notes written: a heading with how many are in use, then one button
# per note (its creature, its perk if it has one, a tick while in use). Left and right walk the
# buttons and "Volver"; up and down still scroll.
func _write_apuntes() -> void:
	_apunte_buttons.clear()
	back_button.focus_neighbor_left = NodePath()
	back_button.focus_neighbor_right = NodePath()
	if apuntes == null or apuntes.written.is_empty():
		return
	var head := _label(text.line(&"apuntes_title", locale) % [apuntes.in_use.size(), apuntes.table.max_in_use], true)
	head.modulate.a = HEADER_ALPHA
	_lines.add_child(head)
	for row: Dictionary in apuntes.listing(locale):
		var perk: String = row["perk"] if not (row["perk"] as String).is_empty() else text.line(&"apunte_no_perk", locale)
		var shown: String = APUNTE_WITH_PERK % [row["name"], perk]
		var button := Button.new()
		button.theme_type_variation = &"FlatButton"
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_color_override(&"font_color", INK)
		button.add_theme_color_override(&"font_hover_color", PARTY)
		button.add_theme_color_override(&"font_focus_color", PARTY)
		# The heading's own font and size: the page's lookup by name gave the buttons' letters, twice as big.
		button.add_theme_font_override(&"font", head.get_theme_font(&"font"))
		button.add_theme_font_size_override(&"font_size", head.get_theme_font_size(&"font_size"))
		button.text = (APUNTE_IN_USE if row["in_use"] else APUNTE_KEPT) % shown
		button.set_meta(&"apunte", row["id"])
		button.pressed.connect(toggle_apunte.bind(row["id"]))
		_lines.add_child(button)
		_apunte_buttons.append(button)
	for i: int in _apunte_buttons.size():
		var button: Button = _apunte_buttons[i]
		var next: Control = _apunte_buttons[i + 1] if i + 1 < _apunte_buttons.size() else back_button
		var before: Control = _apunte_buttons[i - 1] if i > 0 else back_button
		button.focus_neighbor_right = button.get_path_to(next)
		button.focus_neighbor_left = button.get_path_to(before)
	back_button.focus_neighbor_left = back_button.get_path_to(_apunte_buttons[-1])
	back_button.focus_neighbor_right = back_button.get_path_to(_apunte_buttons[0])


func _label(shown: String, wrapped: bool = false) -> Label:
	var label := Label.new()
	label.theme_type_variation = TEXT_VARIATION
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrapped:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = shown
	return label


# One label per stop and one for the land, right of the track; one per act, left of it.
# la-ruta-marcada: and a line of names under each fork marked.
func _build_labels() -> void:
	for label: Label in route_labels() + fork_labels():
		_track.remove_child(label)
		label.queue_free()
	_stop_labels.clear()
	_act_labels.clear()
	_fork_rows.clear()
	_fork_stops.clear()
	var marks: Array[Dictionary] = stop_marks()
	for i: int in marks.size():
		var label := _label(marks[i]["label"])
		var here: bool = marks[i]["state"] == JourneyRow.Stop.CURRENT
		var ahead: bool = marks[i]["state"] == JourneyRow.Stop.AHEAD
		label.add_theme_color_override(&"font_color", PARTY if here else INK)
		label.modulate.a = AHEAD_ALPHA if ahead else 1.0
		_track.add_child(label)
		_stop_labels.append(label)
	var land := _label("%s · %s" % [text.line(&"route_mile", locale) % Journey.total_miles(), text.line(&"route_land", locale)])
	land.modulate.a = AHEAD_ALPHA
	_track.add_child(land)
	_stop_labels.append(land)
	var english: bool = locale.begins_with("en")
	for act: int in Journey.data().act_starts.size():
		var label := _label(Journey.act_name(act, english))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.modulate.a = 1.0 if act <= Journey.act(index) else AHEAD_ALPHA
		_track.add_child(label)
		_act_labels.append(label)
	for fork: Dictionary in fork_marks():
		var row: Array[Label] = []
		for option: Dictionary in fork["options"]:
			var name_label := _label(option["name"])
			name_label.add_theme_color_override(&"font_color", INK)
			name_label.modulate.a = 1.0 if option["inked"] else AHEAD_ALPHA
			_track.add_child(name_label)
			row.append(name_label)
		_fork_rows.append(row)
		_fork_stops.append(fork["index"])
	_place_labels()


func _place_labels() -> void:
	if _stop_labels.is_empty():
		return
	var count: int = Journey.island_count()
	for i: int in _stop_labels.size():
		var miles: int = Journey.mile_at(i + 1) if i < count else Journey.total_miles()
		_stop_labels[i].position = Vector2(LABEL_X, mile_y(float(miles)) - LINE_HEIGHT / 2.0).round()
		_stop_labels[i].size = Vector2(_track.size.x - LABEL_X, LINE_HEIGHT)
	for act: int in _act_labels.size():
		var span: Vector2 = _act_span(act)
		_act_labels[act].position = Vector2(0.0, (span.x + span.y) / 2.0 - LINE_HEIGHT / 2.0).round()
		_act_labels[act].size = Vector2(ACT_RIGHT_X, LINE_HEIGHT)
	# la-ruta-marcada: each fork's names under its stop's label, one a line, indented.
	for row_at: int in _fork_rows.size():
		var y: float = mile_y(float(Journey.mile_at(_fork_stops[row_at]))) + LINE_HEIGHT / 2.0
		for label: Label in _fork_rows[row_at]:
			label.position = Vector2(LABEL_X + FORK_INDENT_X, y).round()
			label.size = Vector2(_track.size.x - LABEL_X - FORK_INDENT_X, LINE_HEIGHT)
			y += LINE_HEIGHT
	_track.queue_redraw()


# The y of an act's stretch: from its first stop (x) up to the next act's first stop, or land (y).
func _act_span(act: int) -> Vector2:
	var starts := Journey.data().act_starts
	var from: int = Journey.mile_at(starts[act])
	var to: int = Journey.mile_at(starts[act + 1]) if act + 1 < starts.size() else Journey.total_miles()
	return Vector2(mile_y(float(from)), mile_y(float(to)))


func _draw_track() -> void:
	var bottom: float = mile_y(0.0)
	var top: float = mile_y(float(Journey.total_miles()))
	var here: float = mile_y(float(mile()))
	# The way ahead thin, the way sailed thick.
	_track.draw_rect(Rect2(TRACK_X, top, 1.0, bottom - top), Color(INK, AHEAD_ALPHA))
	_track.draw_rect(Rect2(TRACK_X - 1.0, here, 3.0, bottom - here), INK)
	# Each act's stretch: a bracket left of the track.
	for act: int in _act_labels.size():
		var span: Vector2 = _act_span(act)
		var tone := Color(INK, 1.0 if act <= Journey.act(index) else AHEAD_ALPHA)
		_track.draw_rect(Rect2(ACT_RIGHT_X + 2.0, span.y + 3.0, 1.0, span.x - span.y - 5.0), tone)
		_track.draw_rect(Rect2(ACT_RIGHT_X + 2.0, span.y + 3.0, 3.0, 1.0), tone)
		_track.draw_rect(Rect2(ACT_RIGHT_X + 2.0, span.x - 3.0, 3.0, 1.0), tone)
	# Land: a green mound over the last mile.
	_track.draw_rect(_centred(top, LAND_SIZE).grow(1.0), INK)
	_track.draw_rect(_centred(top, LAND_SIZE), HudStyle.GREEN)
	var paper: Color = page.get_theme_stylebox(&"panel").get(&"bg_color") if page.get_theme_stylebox(&"panel") is StyleBoxFlat else HudStyle.CREAM
	for mark: Dictionary in stop_marks():
		var y: float = mark["y"]
		match mark["state"]:
			JourneyRow.Stop.REACHED:
				_track.draw_rect(_centred(y, PIP_SIZE), INK)
			JourneyRow.Stop.CURRENT:
				_track.draw_rect(_centred(y, PARTY_SIZE).grow(1.0), INK)
				_track.draw_rect(_centred(y, PARTY_SIZE), PARTY)
			JourneyRow.Stop.AHEAD:
				_track.draw_rect(_centred(y, PIP_SIZE), INK)
				_track.draw_rect(_centred(y, PIP_SIZE).grow(-1.0), paper)
	if at_sea():
		_track.draw_rect(party_rect().grow(1.0), INK)
		_track.draw_rect(party_rect(), PARTY)


func _centred(y: float, extent: Vector2) -> Rect2:
	return Rect2(TRACK_X - floorf(extent.x / 2.0), y - floorf(extent.y / 2.0), extent.x, extent.y)
