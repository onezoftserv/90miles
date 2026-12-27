class_name CompanionBadges
extends Control
## companion-badge: the HUD's badges for the NPCs travelling with the party, one CompanionBadge
## each, stacked under the raft chip in the left column (the meters window's width), so a rescued
## companion reads as a responsibility you can watch: their health, their thirst and what they
## need. It reads the nodes of the group CompanionState.GROUP that are inside this run's session
## (see CompanionState for the contract), a few times a second, and writes nothing: the host owns a
## companion's numbers and every peer, a solo player included, draws what it holds.
## No NPC travels with the party yet (JOIN_PARTY is not interpreted and nothing follows a player):
## until that is built the list is empty and the badges hide.

## The widest a badge grows for its need: from the left column to the notes' (LibretaCard, x 200).
const MAX_WIDTH_PX: float = 194.0

var session: CoopSession = null
var tuning: CompanionBadgeTuning = null
## Hidden while a screen is over the run, and while La captura is staged.
var screen_shown: bool = false
## The NpcData of an id; tests replace it.
var data_source: Callable = func(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData

# Typed with the base class: a typed array of one of our own classes can leak at exit.
var _badges: Array[Control] = []
var _left_s: float = 0.0
var _top_left: Vector2 = Vector2.ZERO
var _width: float = 132.0


func _init() -> void:
	name = "CompanionBadges"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Follows `run_session`'s companions from now on.
func bind(run_session: CoopSession) -> void:
	session = run_session
	if tuning == null:
		tuning = load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning
	refresh()


func _process(delta: float) -> void:
	_left_s -= delta
	if _left_s <= 0.0:
		refresh()


## Puts the first badge's top-left corner at `top_left`, each `width` wide (RunHud: under the raft
## chip, or under the meters window while there is no chip).
func place(top_left: Vector2, width: float) -> void:
	if top_left == _top_left and is_equal_approx(width, _width):
		return
	_top_left = top_left
	_width = width
	_layout()


## con-ojos-frescos: the badges that one of `windows`, opened over them, would cut in two go whole while it is there.
func hide_under(windows: Array[Rect2]) -> void:
	for row: Control in _badges:
		row.modulate.a = 0.0 if windows.any(func(window: Rect2) -> bool: return window.intersects(row.get_rect())) else 1.0


## The companions of this run now, in tree order, at most `max_badges`.
func companions() -> Array[CompanionState]:
	var found: Array[CompanionState] = []
	if tuning == null or not is_instance_valid(session) or not is_inside_tree():
		return found
	for node: Node in get_tree().get_nodes_in_group(CompanionState.GROUP):
		if found.size() >= tuning.max_badges:
			break
		if not is_instance_valid(node) or CoopSession.of(node) != session:
			continue
		var state: CompanionState = CompanionState.of_node(node)
		if state != null:
			found.append(state)
	return found


## Reads the companions and redraws the badges.
func refresh() -> void:
	if tuning == null:
		return
	_left_s = tuning.refresh_s
	var states: Array[CompanionState] = companions()
	var locale: String = CoopSession.locale_of(session if is_instance_valid(session) else null)
	while _badges.size() < states.size():
		var made := CompanionBadge.new()
		made.name = "Badge%d" % (_badges.size() + 1)
		made.tuning = tuning
		add_child(made)
		_badges.append(made)
	for i: int in _badges.size():
		var row := _badges[i] as CompanionBadge
		row.visible = i < states.size()
		if not row.visible:
			continue
		var state: CompanionState = states[i]
		var npc: NpcData = data_source.call(state.npc_id) as NpcData if data_source.is_valid() else null
		var block: CompanionData = npc.companion if npc != null else null
		var shown_name: String = npc.get_display_name(locale) if npc != null else String(state.npc_id).capitalize()
		var kind: CompanionNeed.Kind = CompanionNeed.of(state, block, tuning)
		var line: String = CompanionNeed.line(state, block, tuning, locale)
		# tania: with nothing to ask, a companion who reads the patrol's log says when it comes round.
		if kind == CompanionNeed.Kind.NONE and block != null and block.abilities.has(CompanionData.Ability.PREDICT_PATROL_LOOP):
			line = forecast_line(locale)
		row.figure = NpcBody.portrait_of(npc) if npc != null else null
		row.show_state(state, shown_name, kind, line)
	visible = not screen_shown and not states.is_empty()
	_layout()


## tania: "Lancha en 1:20", "La lancha 'tá aquí", "La lancha, en puerto" (lo-que-acaba-de-pasar), or "" when no boat patrols this island.
func forecast_line(locale: String) -> String:
	var seconds: float = PatrolForecast.next_pass_s(PatrolForecast.boats_of(session if is_instance_valid(session) else null))
	if seconds < 0.0:
		return ""
	if LaunchSight.tied_up(session):
		return tuning.word(&"patrol_port", locale)
	if seconds <= 0.0:
		return tuning.word(&"patrol_here", locale)
	return tuning.word(&"patrol_in", locale) % PatrolForecast.clock_text(seconds)


func set_screen_shown(value: bool) -> void:
	screen_shown = value
	refresh()


func badge_count() -> int:
	var count: int = 0
	for row: Control in _badges:
		count += 1 if row.visible else 0
	return count


## Badge `index` (0 first), or null.
func badge(index: int) -> CompanionBadge:
	return _badges[index] as CompanionBadge if index >= 0 and index < _badges.size() and _badges[index].visible else null


## The rect all the badges on show cover, in HUD coordinates (empty with none).
func badges_rect() -> Rect2:
	var count: int = badge_count()
	if count == 0 or not visible:
		return Rect2()
	var width: float = 0.0
	for row: Control in _badges:
		width = maxf(width, row.size.x if row.visible else 0.0)
	return Rect2(_top_left, Vector2(width, count * tuning.badge_height_px + (count - 1) * tuning.gap_px))


func _layout() -> void:
	if tuning == null:
		return
	for i: int in _badges.size():
		var row := _badges[i] as CompanionBadge
		row.position = _top_left + Vector2(0.0, i * (tuning.badge_height_px + tuning.gap_px))
		# lo-que-se-lee-entero: a need longer than the column shows whole, short of the notes' column.
		row.size = Vector2(maxf(_width, minf(row.wanted_width(), MAX_WIDTH_PX)), tuning.badge_height_px)
		row.place()
