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
## las-paginas: the page is a school notebook sewn with wire. What there is to do, the notes and the album
## stand under underlined headings, the days under theirs; the route runs from Cuba to land over a sea that
## darkens with each act, an island a stop, with the party's raft where the party is; and while more of the
## writing lies below, a line at its foot says so. With large text the writing is large; it scrolls anyway.

signal back_requested

const TEXT_VARIATION: StringName = &"HudNoteText"
const HEAD_VARIATION: StringName = &"HudNoteHead"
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
## The name alone of a way of a fork, on its label.
const FORK_NAME: StringName = &"fork_name"
const APUNTE_WITH_PERK: String = "%s: %s"
## la-libreta-contesta: the ways off are read again this often while the page is open.
const WAYS_EVERY_MS: int = 500
## lo-que-me-pidieron: the people's keeper, by name for the same reason as the others.
const NPCS_PATH: NodePath = ^"Travel/Npcs"
const SCROLL_STEP_PX: int = 20
const SCROLL_UP: StringName = &"ui_up"
const SCROLL_DOWN: StringName = &"ui_down"
## The route's drawing, in the track's own pixels: the track's x, the space kept under the first
## stop and above the land mark, and the marks' sizes. con-ojos-frescos: the two shores fill that space, so each
## ends where the sea does.
const TRACK_X: float = 104.0
const TRACK_PAD_PX: float = 10.0
const TRACK_TOP_PAD_PX: float = 10.0
## The way ahead: dots this long and this far apart.
const DASH: Vector2 = Vector2(2.0, 4.0)
## The two shores' left edge, and how far each stands from its mark.
const SHORE_X: float = 12.0
const SHORE_PX: float = 4.0
## An act's sea: this much more of its colour than the act before.
const SEA: Color = Color(0.17647059, 0.57647059, 0.74117647)
const SEA_ALPHA: float = 0.12
const LABEL_X: float = 114.0
const ACT_RIGHT_X: float = 96.0
## Ink on paper: the note text's dark, and a red that reads on the route's sea for the party.
const INK: Color = HudStyle.OUTLINE
const PARTY: Color = Color(0.6745098, 0.19607843, 0.19607843)
## The room between a section's heading and the line under it.
const RULE_ROOM_PX: float = 3.0
## How far an accent on a capital stands over its row.
const ACCENT_PX: float = 2.0
## And how far the tail of a "g" hangs under it.
const TAIL_PX: float = 1.0
## The islands and the dots of the way ahead; their names are lighter only down to NOTE_ALPHA.
const AHEAD_ALPHA: float = 0.55
## lo-armado-cumple: what a recipe is for, under it: lighter than the recipe and still easy to read.
const NOTE_ALPHA: float = 0.75

## From one line of the route's words to the next (pixels); a phone's are larger.
var line_px: float = 10.0
## How much lower than their marks the route's words stand: letters with their air taken from over them do not
## have their middle where their line has it.
var words_y: float = 0.0

## The route's pictures: a stop, the party's raft, and the two shores.
@export var isle: Texture2D
@export var raft: Texture2D
@export var cuba: Texture2D
@export var land: Texture2D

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
# la-nota-no-se-corre: the lit note of a page just written anew, how far under the top of the view it stood, and the
# frame it was written on: the rows over it take their places a moment later.
var _held: Button = null
var _held_y: float = 0.0
var _held_frame: int = 0
# What finds a count before its thing (`_counts_kept`).
static var _count_room: RegEx = null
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
@onready var more: Label = %More
@onready var cut_cover: ColorRect = %CutCover
@onready var head_cover: ColorRect = %HeadCover


func _ready() -> void:
	back_button.pressed.connect(back_requested.emit)
	_lines.sort_children.connect(_hold_note)
	_track.draw.connect(_draw_track)
	_track.resized.connect(_place_labels)
	scroll.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: _show_more())
	_lines.resized.connect(_show_more)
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
	more.text = text.line(&"libreta_more", locale)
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
	_light(creature_id)


# The highlight on the note about `creature_id`, with the page where it is: a note just written has no place yet,
# and the page would go up to its top after it.
func _light(creature_id: StringName) -> void:
	var at: int = scroll.scroll_vertical
	for button: Button in _apunte_buttons:
		if button.get_meta(&"apunte", &"") == creature_id:
			button.grab_focus()
	scroll.scroll_vertical = at


## The page's entries, oldest first, each {header, text}: the promise, then every line written.
static func pages_of(libreta: Libreta, in_locale: String = Habla.locale) -> Array[Dictionary]:
	var pages: Array[Dictionary] = []
	if libreta == null:
		return pages
	var all: Array[Dictionary] = []
	if libreta.promise() != null:
		all.append(libreta.promise_entry())
	# letra-fresca: the page after a landing.
	if not libreta.after_landing_entry().is_empty():
		all.append(libreta.after_landing_entry())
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


## la-ruta-marcada: the names under stop `stop`'s fork, top to bottom, with their marks and their tones (`inked`:
## true for ink); empty when the route marks no fork there.
func fork_names(stop: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var row_at: int = _fork_stops.find(stop)
	if row_at < 0:
		return found
	for label: Label in _fork_rows[row_at]:
		found.append({"name": label.get_meta(FORK_NAME), "mark": label.text.left(1), "inked": label.modulate.a >= 1.0})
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
	return _centred(mile_y(float(mile())), raft.get_size())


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


# la-nota-no-se-corre: what is written anew over the lit note (a day, an errand, a thing to make) makes the page
# longer, not the note go down.
func _hold_note() -> void:
	if not is_instance_valid(_held) or Engine.get_process_frames() - _held_frame > 1:
		_held = null
		return
	scroll.scroll_vertical = roundi(_held.position.y - _held_y)


# The lit note, when the page was scrolled away from it: too little of it in view to read, for one the page holds.
func _note_out_of_view() -> Control:
	var lit: Control = get_viewport().gui_get_focus_owner()
	if lit == null or not lit.has_meta(&"apunte") or not _lines.is_ancestor_of(lit):
		return null
	var view: Rect2 = scroll.get_global_rect()
	var seen: float = view.intersection(lit.get_global_rect()).size.y
	return lit if seen < minf(lit.size.y, view.size.y) - 1.0 else null


# Before the GUI's focus moves: up and down scroll the libreta's column, and Enter on a note they left out of view
# brings it back; the next one ticks it.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"ui_accept"):
		var away: Control = _note_out_of_view()
		if away != null:
			MenuLook.show_ring(scroll, away)
			get_viewport().set_input_as_handled()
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
	var lit: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var lit_note: StringName = lit.get_meta(&"apunte", &"") if lit != null and _lines.is_ancestor_of(lit) else &""
	var lit_y: float = lit.position.y - scroll.scroll_vertical if lit_note != &"" else 0.0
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
		box.add_theme_constant_override(&"separation", 2)
		box.add_child(_head(entry["header"]))
		box.add_child(_label(entry["text"], true))
		_lines.add_child(box)
	_write_apuntes()
	_write_album()
	if lit_note != &"":
		_light(lit_note)
		# One below what is in view is held by nothing: what goes in between is no reason to move what is read.
		for button: Button in _apunte_buttons:
			if button.has_focus() and lit_y < scroll.size.y:
				_held = button
				_held_y = lit_y
				_held_frame = Engine.get_process_frames()


# One headed block of `lines` at the page's foot so far, each with its own of `notes` faded under it when
# there is one; nothing without lines.
func _write_section(title: StringName, lines: PackedStringArray, notes: PackedStringArray = []) -> void:
	if lines.is_empty():
		return
	var block := VBoxContainer.new()
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_theme_constant_override(&"separation", 2)
	block.add_child(_head(text.line(title, locale), true))
	for i: int in lines.size():
		block.add_child(_label(_counts_kept(lines[i]), true))
		if i < notes.size() and not notes[i].is_empty():
			var note := _label(notes[i], true)
			note.modulate.a = NOTE_ALPHA
			block.add_child(note)
	_lines.add_child(block)


# con-ojos-frescos: "0/3 Soga" never breaks between the count and its thing.
static func _counts_kept(line: String) -> String:
	if _count_room == null:
		_count_room = RegEx.create_from_string("(\\d+/\\d+) ")
	return _count_room.sub(line, "$1\u00a0", true)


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
	_lines.add_child(_head(album_heading, true))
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
		left.modulate.a = NOTE_ALPHA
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
	_lines.add_child(_head(text.line(&"apuntes_title", locale) % [apuntes.in_use.size(), apuntes.table.max_in_use], true))
	for row: Dictionary in apuntes.listing(locale):
		var perk: String = row["perk"] if not (row["perk"] as String).is_empty() else text.line(&"apunte_no_perk", locale)
		var shown: String = APUNTE_WITH_PERK % [row["name"], perk]
		var button := Button.new()
		button.theme_type_variation = &"NoteButton"
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if Letra.is_large():
			button.add_theme_font_override(&"font", Letra.font())
			button.add_theme_font_size_override(&"font_size", Letra.font_px())
		else:
			# con-ojos-frescos: a Button's rows stand as far apart as a Label's.
			button.add_theme_constant_override(&"line_spacing", int(HudStyle.ROW_PX) - int(HudStyle.FONT.get_height(HudStyle.FONT_PX)))
		button.text = (APUNTE_IN_USE if row["in_use"] else APUNTE_KEPT) % shown
		button.set_meta(&"apunte", row["id"])
		button.pressed.connect(toggle_apunte.bind(row["id"]))
		_lines.add_child(button)
		MenuLook.follow_ring(scroll, button)
		_apunte_buttons.append(button)
	for i: int in _apunte_buttons.size():
		var button: Button = _apunte_buttons[i]
		var next: Control = _apunte_buttons[i + 1] if i + 1 < _apunte_buttons.size() else back_button
		var before: Control = _apunte_buttons[i - 1] if i > 0 else back_button
		button.focus_neighbor_right = button.get_path_to(next)
		button.focus_neighbor_left = button.get_path_to(before)
	back_button.focus_neighbor_left = back_button.get_path_to(_apunte_buttons[-1])
	back_button.focus_neighbor_right = back_button.get_path_to(_apunte_buttons[0])


## Whether more of the writing lies below what shows. The row the cue takes counts as shown, so the cue is
## never there for its own sake (CreditsScreen).
func more_below() -> bool:
	var view: float = scroll.size.y
	if more.visible:
		view += more.size.y + float((more.get_parent() as Control).get_theme_constant(&"separation"))
	return float(scroll.scroll_vertical) + view < _lines.size.y - 1.0


func _show_more() -> void:
	more.visible = more_below()
	_hide_cut_row.call_deferred()


# con-ojos-frescos: a row that shows only its accents, or half of its letters, over the page's foot or under its
# head is covered in the page's own colour until it is scrolled to. The rows beside it stay whole: where the tails
# of one and the accents of the next share a line of pixels, that line is left.
func _hide_cut_row() -> void:
	var view: Rect2 = scroll.get_global_rect()
	var shared: float = 0.0 if Letra.is_large() else TAIL_PX
	var top: float = view.position.y
	var foot: float = view.end.y
	for row: Rect2 in _rows_written():
		if more.visible and row.position.y < view.end.y and row.end.y > view.end.y:
			foot = minf(foot, row.position.y + shared)
		elif scroll.scroll_vertical > 0 and row.position.y < view.position.y and row.end.y > view.position.y:
			top = maxf(top, row.end.y - shared)
	_cover(cut_cover, view, foot, view.end.y)
	_cover(head_cover, view, view.position.y, top)


func _cover(cover: ColorRect, view: Rect2, from: float, to: float) -> void:
	cover.visible = from < to
	cover.global_position = Vector2(view.position.x, from)
	cover.size = Vector2(_lines.size.x, to - from)


# Where each row of the writing is on the screen, with the accents that stand over it and the tails under it (the
# large letters have both inside).
func _rows_written() -> Array[Rect2]:
	var rows: Array[Rect2] = []
	var over: float = 0.0 if Letra.is_large() else ACCENT_PX
	var under: float = 0.0 if Letra.is_large() else TAIL_PX
	for piece: Control in _lines.find_children("*", "Label", true, false) + _lines.find_children("*", "Button", true, false):
		var tall: float = piece.get_theme_font(&"font").get_height(piece.get_theme_font_size(&"font_size"))
		var step: float = tall + float(piece.get_theme_constant(&"line_spacing"))
		for i: int in maxi(roundi(piece.size.y / step), 1):
			rows.append(Rect2(piece.global_position + Vector2(0.0, i * step - over), Vector2(piece.size.x, over + tall + under)))
	return rows


# A heading: a day's, or (`ruled`) a section's, underlined across the page.
func _head(shown: String, ruled: bool = false) -> Label:
	var head := _label(shown, true)
	head.theme_type_variation = HEAD_VARIATION
	if ruled:
		var room := StyleBoxEmpty.new()
		room.content_margin_bottom = RULE_ROOM_PX
		head.add_theme_stylebox_override(&"normal", room)
		head.draw.connect(func() -> void:
			head.draw_rect(Rect2(0.0, head.size.y - 1.0, head.size.x, 1.0), Color(head.get_theme_color(&"font_color"), 0.5)))
	return head


func _label(shown: String, wrapped: bool = false) -> Label:
	var label := Label.new()
	label.theme_type_variation = TEXT_VARIATION
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrapped:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Letra.dress(label)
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
		label.modulate.a = NOTE_ALPHA if ahead else 1.0
		_track.add_child(label)
		_stop_labels.append(label)
	var ashore := _label("%s · %s" % [text.line(&"route_mile", locale) % Journey.total_miles(), text.line(&"route_land", locale)])
	ashore.modulate.a = NOTE_ALPHA
	_track.add_child(ashore)
	_stop_labels.append(ashore)
	var english: bool = locale.begins_with("en")
	for act: int in Journey.data().act_starts.size():
		var label := _label(Journey.act_name(act, english))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.modulate.a = 1.0 if act <= Journey.act(index) else NOTE_ALPHA
		_track.add_child(label)
		_act_labels.append(label)
	for fork: Dictionary in fork_marks():
		var row: Array[Label] = []
		for option: Dictionary in fork["options"]:
			# The marks of the notes: a tick on the one sailed to, a dot on what else was offered.
			var name_label := _label((APUNTE_IN_USE if option["inked"] else APUNTE_KEPT) % option["name"])
			name_label.set_meta(FORK_NAME, option["name"])
			name_label.add_theme_color_override(&"font_color", INK)
			name_label.modulate.a = 1.0 if option["inked"] else NOTE_ALPHA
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
		_stop_labels[i].position = Vector2(LABEL_X, mile_y(float(miles)) - line_px / 2.0 + words_y).round()
		_stop_labels[i].size = Vector2(_track.size.x - LABEL_X, line_px)
	for act: int in _act_labels.size():
		var span: Vector2 = _act_span(act)
		_act_labels[act].position = Vector2(0.0, (span.x + span.y) / 2.0 - line_px / 2.0 + words_y).round()
		_act_labels[act].size = Vector2(ACT_RIGHT_X, line_px)
	# la-ruta-marcada: each fork's names under its stop's label, one a line, indented.
	for row_at: int in _fork_rows.size():
		var y: float = mile_y(float(Journey.mile_at(_fork_stops[row_at]))) + line_px / 2.0 + words_y
		for label: Label in _fork_rows[row_at]:
			label.position = Vector2(LABEL_X + FORK_INDENT_X, y).round()
			label.size = Vector2(_track.size.x - LABEL_X - FORK_INDENT_X, line_px)
			y += line_px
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
	# Each act's sea, a little deeper than the one before, from shore to shore.
	for act: int in _act_labels.size():
		var span: Vector2 = _act_span(act)
		var low: float = _track.size.y if act == 0 else span.x
		var high: float = 0.0 if act == _act_labels.size() - 1 else span.y
		_track.draw_rect(Rect2(0.0, high, _track.size.x, low - high), Color(SEA, SEA_ALPHA * float(act + 1)))
		if act > 0:
			# The stop's name is on this same line, and no dash strikes it through.
			var stop: Label = _stop_labels[Journey.data().act_starts[act] - 1]
			var named := Vector2(TRACK_X - 7.0, LABEL_X + stop.get_minimum_size().x + 2.0)
			for x: int in range(0, int(_track.size.x), 6):
				if float(x) + 3.0 > named.x and float(x) < named.y:
					continue
				_track.draw_rect(Rect2(float(x), low, 3.0, 1.0), Color(INK, 0.3))
	_track.draw_texture(cuba, Vector2(SHORE_X, bottom - SHORE_PX))
	_track.draw_texture(land, Vector2(SHORE_X, top + SHORE_PX - float(land.get_height())))
	# The way ahead in dots, the way sailed in ink.
	var y: float = here
	while y > top:
		_track.draw_rect(Rect2(TRACK_X, maxf(y - DASH.x, top), 1.0, DASH.x), Color(INK, AHEAD_ALPHA))
		y -= DASH.y
	_track.draw_rect(Rect2(TRACK_X, here, 1.0, bottom - here), INK)
	for mark: Dictionary in stop_marks():
		if mark["state"] != JourneyRow.Stop.CURRENT or at_sea():
			var tone := Color(1.0, 1.0, 1.0, AHEAD_ALPHA if mark["state"] == JourneyRow.Stop.AHEAD else 1.0)
			_track.draw_texture(isle, _centred(mark["y"], isle.get_size()).position, tone)
	_track.draw_texture(raft, party_rect().position)


func _centred(y: float, extent: Vector2) -> Rect2:
	return Rect2(TRACK_X - floorf(extent.x / 2.0), y - floorf(extent.y / 2.0), extent.x, extent.y)
