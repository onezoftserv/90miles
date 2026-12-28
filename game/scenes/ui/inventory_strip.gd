class_name InventoryStrip
extends Control
## The local player's inventory in the HUD's bottom band (inventory-hud "Inventory strip", "Slot
## contents", "The selected item's line", "Strip follows the host"; design D1): one 26×26 slot per
## inventory slot, 2 px apart, centred 4 px above the view's bottom edge, screen slot n showing
## inventory slot n − 1; above the slots the selected item's line and the refusal line, and the
## carried weight to their right, each on a HUD panel. It only reads the bound body's inventory,
## which the host owns (a client's copy arrives through Inventory.from_net), and redraws on the
## frame that inventory changes. The selection is this peer's own and is never sent: the number
## row picks a screen slot by key position, D-pad right and left (here) and the wheel (routed from
## RunHud._input, so a slot under the pointer never swallows it) cycle the slots that hold
## something, and a click picks a slot. Nothing selects while a text field has focus or while
## `input_open` says a screen or the pause menu has the input.
## The use button (`use_item`, polled here) uses the selected item (inventory-hud "Using the
## selected item", "Refused uses"; design D5): on a fresh press the strip picks the use
## (`UsePlan.choose`) and checks it as the host will (`UsePlan.actor_reason`, then
## `ItemUser.check`) on the state this peer sees. A refusal shows its line on the notice and sends
## nothing; otherwise the selected slot's ring fills for the use's `time_s` and, at the end, the
## request goes to the host through `CoopSession.use_item`. Letting go, changing the selection,
## the slot's item or the use it would make, or losing the input cancels; one press makes at most
## one use. The use button does nothing while the crafting list is open (`list_open`).
## hud-window-kit design D6: a slot whose item has a use the button would refuse now is dimmed,
## worked out again only when what the check reads changes (`dimming_passes` counts the passes);
## an empty slot and an item with no use never are. Each slot's tooltip names its item and verb.
## item-card: while the card button (`item_card`: a key, or the left stick's click) is held on a
## slot that holds an item, the item's card (ItemCard) shows above the notice row with its weight,
## uses and trade-offs; letting go hides it. a-la-primera: a tap leaves it open until the next, or until the
## player walks off. A small hint right of the strip names the button.

## A use request went to the host: the slot, the item's use and the teammate's peer (0: the
## player themself).
signal use_sent(slot: int, use_index: int, target_peer: int)
## coop-hands "Hand-over": a give request went to the host: the slot and the teammate's peer.
signal give_sent(slot: int, target_peer: int)
## ahi-te-va: a throw was sent to the host.
signal toss_sent(slot: int, target_peer: int)
## suelta-algo: the give button's hold ended with nobody in reach: the stack in `slot` is set down.
signal set_down_sent(slot: int)

## The HUD's fixed budget (ui-shell "HUD layout").
## el-ambiente: the buzz of every refusal (a use, a hand-over, a recipe).
const REFUSE_SOUND: StringName = &"refuse"
const VIEW_SIZE: Vector2 = Vector2(640.0, 360.0)
const SLOT_GAP: float = 2.0
const BOTTOM_MARGIN: float = 4.0
const LINE_HEIGHT: float = 10.0
## The item line's top sits this far above the slots' top edge.
const LINE_RISE: float = 12.0
## With large letters it stands this much closer to them.
const LARGE_LINE_DROP: float = 1.0
const WEIGHT_GAP: float = 4.0
## el-tablero: the widest the weight's and the card hint's windows get, and the room each window over or
## beside the strip leaves at both ends of its words: a window is as wide as what it says.
const WEIGHT_WIDTH: float = 100.0
const WORDS_PAD: float = 4.0
## The most the item line's words take over the 12 slots: 12 × 26 + 11 × 2 = 334 px, less that room.
const LINE_WIDTH_PX: float = 12.0 * StripSlot.SIZE.x + 11.0 * SLOT_GAP - 2.0 * WORDS_PAD
## The weight readout's top, below the slots' top edge.
const WEIGHT_DROP: float = 9.0
const SEPARATOR: String = " · "
const ELLIPSIS: String = "…"
const USE_ACTION: StringName = &"use_item"
## coop-hands "Hand-over": the give button, held `PartyTuning.handover_hold_s`, hands one unit of the
## selected item to the nearest standing teammate within 1 tile (`HandOver`). With no such teammate
## (solo always) it does nothing and the line names no give key.
const GIVE_ACTION: StringName = &"give_item"
## la-primera-pagina: the key that hits, which the line names for a weapon in hand.
const HIT_ACTION: StringName = &"attack"
## item-card: held, it shows the selected item's card.
const CARD_ACTION: StringName = &"item_card"
## la-primera-pagina: let go sooner than this it was a tap, and the card stays until the next press, a key
## that does something, a step or two away, or a danger.
const CARD_TAP_S: float = 0.35
const CARD_STEPS_PX: float = 24.0
## Health lost at once by this much is a blow, not a thirst.
const CARD_BLOW: float = 3.0
const CARD_CLOSERS: Array[StringName] = [
	&"interact", USE_ACTION, GIVE_ACTION, HIT_ACTION, &"rest", &"map", &"quick_chat", &"list_up", &"list_down", &"pause",
]
## The card hint's rect, from the strip row's top-right corner.
const HINT_RISE: float = 3.0
## que-se-vea-de-lejos: with large letters, how far under the strip's top the weight stands, and the hint on it.
const LARGE_WEIGHT_DROP: float = 10.0
const SLOT_ACTION_FORMAT: String = "slot_%d"
const NEXT_ACTION: StringName = &"slot_next"
const PREV_ACTION: StringName = &"slot_prev"
## The refusal line (HudText.REFUSALS) for each reason; a reason not listed reads "not_now".
## CONDITION reads "condition" only when the missing thing is a tool (see `refusal_line`).
const REFUSAL_KEYS: Dictionary[ItemUser.Reason, StringName] = {
	ItemUser.Reason.EMPTY: &"empty",
	ItemUser.Reason.NO_USE: &"no_use",
	ItemUser.Reason.DOWN: &"down",
	ItemUser.Reason.AT_SEA: &"at_sea",
	ItemUser.Reason.FLARE_LOST: &"flare_lost",
	ItemUser.Reason.FLARES_ENOUGH: &"flares_enough",
	ItemUser.Reason.LIGHT_WATER: &"light_water",
}
const NOT_NOW_KEY: StringName = &"not_now"
const CONDITION_KEY: StringName = &"condition"

## The player whose inventory this shows, or null.
var body: PlayerBody = null
## The run's session (teammates' names and peers), or null for a body outside one.
var session: CoopSession = null
var text: HudText = HudText.load_default()
var device: InputLabels.Device = InputLabels.Device.KEYBOARD
## The selected inventory slot: screen slot `selected + 1`.
var selected: int = 0
## Whether the HUD takes input now; RunHud answers (no pause menu, summary or host-lost screen).
var input_open: Callable = func() -> bool: return true
## Hidden, and deaf to input, while a screen is shown over the run.
var screen_shown: bool = false
## Hidden, and deaf to input, while its player watches a teammate (ui-shell "The HUD while
## watching"); RunHud sets it.
var watching: bool = false
## Whether the crafting list holds the input, so the use button does nothing; RunHud answers.
var list_open: Callable = func() -> bool: return false
## la-primera-pagina: whether a danger is called at sea now; RunHud answers.
var danger_called: Callable = func() -> bool: return false
# Typed with the base class: a typed array of one of our own classes can leak at exit.
var _views: Array[Control] = []
var _inventory: Inventory = null
# fruta-roja: the session's identify keeper, whose news redraws the slots (a plant named by anyone).
var _names: IdentifyKeeper = null
var _use_key: String = ""
# The size of letters the strip is laid out for.
var _letters: Letra.Size = Letra.Size.NORMAL
# The slot actions the input map defines, screen slot 1 first.
var _slot_actions: Array[StringName] = []
var _use_timer: PressTimer = PressTimer.new()
# The use button is down and this press was already taken (started, refused, cancelled or done):
# nothing more happens until it is let go.
var _use_latched: bool = false
var _use_press: PressLatch = PressLatch.new()
## a-quien-le-toca: the use and give keys choose a hand now (SuertesRow).
var hands_taken: bool = false
var _give_press: PressLatch = PressLatch.new()
var _card_press: PressLatch = PressLatch.new()
# la-primera-pagina: how long the card button has been down, and, for a card a tap keeps open, where the
# player stood, their health, and the danger that was already known.
var _card_s: float = 0.0
var _card_was_down: bool = false
var _card_from: Vector2 = Vector2.ZERO
var _card_health: float = 0.0
var _card_alert: String = ""
var _card_danger: bool = false
# en-el-suelo: whether the hand already went to the cup this time on the ground.
var _reached_for_cup: bool = false
# The use being held, with its slot and that slot's item when the hold began; null for none.
var _use_plan: UsePlan = null
var _use_slot: int = -1
var _use_item_id: StringName = &""
var _party: PartyTuning = PartyTuning.standard()
var _give_key: String = ""
var _hit_key: String = ""
var _give_timer: PressTimer = PressTimer.new()
var _give_latched: bool = false
# The hand-over being held: its slot, that slot's item and the teammate; -1 and null for none.
var _give_slot: int = -1
var _give_item_id: StringName = &""
var _give_to: PlayerBody = null
# suelta-algo: the hold under way sets the stack down instead of handing one over.
var _dropping: bool = false
var _dropping_at_sea: bool = false
# ahi-te-va: the hold under way throws it to a friend a few tiles away.
var _tossing: bool = false
# de-mano-a-mano: what was handed over is still held out: it leaves the hand, or stays, when the host answers.
var _handed: bool = false
## How many times the dimming was worked out (a test reads it: never every frame).
var dimming_passes: int = 0
# What the dimming last read: a change in it works the dimming out again.
var _dim_inputs: Array = []
## item-card: the selected item's card and the hint that names its button, made in _ready.
var card: ItemCard = null
var card_tuning: ItemCardTuning = null
var card_hint_panel: PanelContainer = null
var card_hint: Label = null
## How many times the card's rows were built (a test reads it: never every frame).
var card_builds: int = 0
var _card_key: String = ""
# What the card last read: a change in it builds the rows again.
var _card_inputs: Array = []
# The names of what each item goes into, by item id and locale.
var _recipe_names: Dictionary[String, PackedStringArray] = {}
## la-jaba-en-la-mano: where a phone's glass draws the slots, wide enough for a finger (`put_on_glass`);
## empty, as on a computer, the strip draws its own.
var row_on_glass: Rect2 = Rect2()
## A finger rests on the selected slot there: its card shows, as under the card button.
var card_on_glass: bool = false
# How far right what stands beside that row may reach.
var _room_end: float = INF

@onready var panel: PanelContainer = $Panel
@onready var item_line_panel: PanelContainer = $ItemLinePanel
@onready var item_line: Label = $ItemLine
@onready var weight_panel: PanelContainer = $WeightPanel
@onready var weight_label: Label = $Weight
@onready var notice: HudNotice = $Notice
@onready var _slots: Control = $Slots


## "<name> · [<key>] <verb>: <teammate>" in at most `width` pixels, at the size the words are read at: no
## verb gives the name alone, no teammate drops ": <teammate>". Too long, the teammate's name is cut
## first, then the item's, each cut ending in "…".
static func item_line_text(item_name: String, key: String, verb: String, teammate: String, width: float = LINE_WIDTH_PX) -> String:
	var head_tail: String = "" if verb.is_empty() else "%s[%s] %s" % [SEPARATOR, key, verb]
	if not teammate.is_empty():
		head_tail += ": "
	var room_for_teammate: float = width - Letra.width_px(item_name + head_tail)
	if teammate.is_empty() and room_for_teammate >= 0.0:
		return item_name + head_tail
	if not teammate.is_empty() and room_for_teammate >= Letra.width_px(ELLIPSIS):
		return item_name + head_tail + Letra.cut(teammate, room_for_teammate)
	var tail: String = head_tail + ("" if teammate.is_empty() else ELLIPSIS)
	return Letra.cut(item_name, width - Letra.width_px(tail)) + tail


## "Peso 2,5/30" ("Weight 2.5/30" in English): the label, the carried weight and the limit, as
## `words` writes them in `locale`.
static func weight_text(carried: float, limit: float, words: HudText, locale: String) -> String:
	var point: String = words.line(&"decimal_point", locale)
	return words.line(&"weight_readout", locale) % [words.line(&"weight", locale), decimal(carried, point), decimal(limit, point)]


## `value` with at most one decimal, written with `point`: "2,5", "30".
static func decimal(value: float, point: String) -> String:
	var tenths: float = snappedf(value, 0.1)
	if is_equal_approx(tenths, roundf(tenths)):
		return str(roundi(tenths))
	return ("%.1f" % tenths).replace(".", point)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so a use press made under the pause menu is
	# taken there and does not start a use once the run resumes.
	process_mode = Node.PROCESS_MODE_ALWAYS
	while InputMap.has_action(StringName(SLOT_ACTION_FORMAT % (_slot_actions.size() + 1))):
		_slot_actions.append(StringName(SLOT_ACTION_FORMAT % (_slot_actions.size() + 1)))
	_make_card()
	refresh()


# Slot keys and the D-pad. The wheel arrives through RunHud._input instead (`step`), and a mouse
# button here is never a slot input.
func _unhandled_input(event: InputEvent) -> void:
	# primero-lo-que-pasa: the key that gets a sleeper up picks no slot.
	if event is InputEventMouseButton or PlayerInput.woke_by(event) or not accepts_input():
		return
	for i: int in mini(_slot_actions.size(), _views.size()):
		if event.is_action_pressed(_slot_actions[i]):
			select(i)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed(NEXT_ACTION) or event.is_action_pressed(PREV_ACTION):
		step(1 if event.is_action_pressed(NEXT_ACTION) else -1)
		get_viewport().set_input_as_handled()


## Whether a slot input may change the selection now: a body to show, on its feet, no screen, no pause, and
## no text field being typed in.
func accepts_input() -> bool:
	if not _has_body() or not visible or screen_shown or body.rest_state != 0:
		return false
	if get_viewport() != null and get_viewport().gui_get_focus_owner() is LineEdit:
		return false
	return input_open.call()


## Moves the selection to the next (1) or previous (-1) slot that holds an item.
func step(direction: int) -> void:
	select(next_filled(selected, direction))


## The first slot after `from` in `direction` that holds an item, wrapping round; `from` when no
## other slot does.
func next_filled(from: int, direction: int) -> int:
	if not _has_body():
		return from
	var count: int = body.inventory.slots.size()
	for i: int in range(1, count + 1):
		var index: int = posmod(from + direction * i, count)
		if not body.inventory.slots[index].is_empty():
			return index
	return from


func set_screen_shown(value: bool) -> void:
	screen_shown = value
	refresh()


func set_watching(value: bool) -> void:
	if value == watching:
		return
	watching = value
	refresh()


## Shows `player`'s inventory from now on and stops following the body bound before.
func bind(player: PlayerBody, run_session: CoopSession = null) -> void:
	_unbind()
	_cancel_use()
	_cancel_give()
	_answered()
	body = player
	session = run_session
	# el-pop: a newly bound body's slots are shown, not gained.
	for view: Control in _views:
		(view as StripSlot).forget_shown()
	if is_instance_valid(session) and not session.give_refused.is_connected(_on_give_refused):
		session.give_refused.connect(_on_give_refused)
		session.item_handed.connect(_on_item_left)
		session.item_sipped.connect(_on_item_left)
	if _has_body():
		_inventory = player.inventory
		_inventory.changed.connect(_on_inventory_changed)
	# fruta-roja: a plant named for the party (a bite, a sight, a teammate's, the host's message)
	# shows itself in the slots at once.
	_names = IdentifyKeeper.find(session) if is_instance_valid(session) else null
	if _names != null and not _names.state_changed.is_connected(_on_inventory_changed):
		_names.state_changed.connect(_on_inventory_changed)
	refresh()


## The labels follow `value` (the last device the local player used).
func set_device(value: InputLabels.Device) -> void:
	if value == device:
		return
	device = value
	refresh()


## Selects inventory slot `index` (screen slot index + 1), empty or not.
func select(index: int) -> void:
	if index < 0 or index >= _views.size():
		return
	if index != _use_slot:
		_cancel_use()
	if index != _give_slot:
		_cancel_give()
	selected = index
	_show_selection()
	_show_line()


func slot_count() -> int:
	return _views.size()


## The view of inventory slot `index`, or null.
func slot_view(index: int) -> StripSlot:
	return _views[index] as StripSlot if index >= 0 and index < _views.size() else null


## The row of slots in HUD coordinates.
func strip_rect() -> Rect2:
	if row_on_glass.has_area():
		return row_on_glass
	var width: float = _views.size() * StripSlot.SIZE.x + maxf(_views.size() - 1, 0.0) * SLOT_GAP
	var top: float = VIEW_SIZE.y - BOTTOM_MARGIN - StripSlot.SIZE.y
	return Rect2(floorf((VIEW_SIZE.x - width) / 2.0), top, width, StripSlot.SIZE.y)


## la-jaba-en-la-mano: the slots are drawn on a phone's glass, in `row`; what stands at its right keeps
## short of `room_end`, or goes over the row's end. An empty row gives them back.
func put_on_glass(row: Rect2, room_end: float = INF) -> void:
	if row == row_on_glass and room_end == _room_end:
		return
	row_on_glass = row
	_room_end = room_end
	_layout()


## Redraws everything from the bound body's inventory.
func refresh() -> void:
	_show_notice()
	if not _has_body():
		visible = false
		return
	if body.inventory.slots.size() != _views.size():
		_rebuild(body.inventory.slots.size())
	_leave_with_body()
	visible = not body.left_island and not screen_shown and not watching
	_use_key = InputLabels.label_for(USE_ACTION, device, text, _locale())
	_give_key = InputLabels.label_for(GIVE_ACTION, device, text, _locale()) if InputMap.has_action(GIVE_ACTION) else ""
	_hit_key = InputLabels.label_for(HIT_ACTION, device, text, _locale())
	_card_key = InputLabels.label_for(CARD_ACTION, device, text, _locale()) if InputMap.has_action(CARD_ACTION) else ""
	_show_slots()
	_show_selection()
	_show_weight()
	_show_line()
	_show_dimming(true)


# de-una-pantalla-a-otra: a body taken off the island (La captura, a boat) takes its strip along: the strip
# is gone in one frame, and a copy of it goes down with the rest of the HUD.
func _leave_with_body() -> void:
	if visible and _has_body() and body.left_island:
		HudGhost.leave(self, Vector2.DOWN)


# quien-mira-se-entera: the notices stay while the player watches a teammate; the run HUD holds their row beside this
# strip, so they do not go away with it. hasta-la-lancha: and while the guard rows this player away, before they watch
# anybody: that a friend was taken with them is said then.
func _show_notice() -> void:
	var rowed: bool = _has_body() and body.taken and body.led_away
	notice.visible = _has_body() and not screen_shown and (watching or rowed or not body.left_island)
	if watching or rowed:
		notice.show_rest("")


func _process(delta: float) -> void:
	_show_notice()
	if _letters != Letra.size:
		_letters = Letra.size
		_layout()
		refresh()
	if not _has_body() or body.left_island or screen_shown or watching:
		_leave_with_body()
		visible = false
		_cancel_use()
		_cancel_give()
		# A press made now is taken: it does nothing once the strip shows again.
		_use_latched = _use_press.follow(PlayerInput.held(USE_ACTION))
		_card_press.let_go()
		_give_latched = _give_press.follow(_give_pressed())
		_hide_card()
		return
	visible = true
	_reach_for_cup()
	_hold_selected()
	_update_use(delta)
	_update_give(delta)
	_update_card(delta)
	# A downed teammate may have come into reach, which changes the use the line names.
	_show_line()
	_show_dimming(false)


# en-el-suelo: on the ground with nobody to help, the hand goes once to the first cup that would stand
# the player up, unless the one in hand does: the seconds left are few, and the use key is then the only
# one to find. They may still pick another slot.
func _reach_for_cup() -> void:
	var alone: bool = UsePlan.may_stand_self(body, session) and not at_sea()
	if alone and not _reached_for_cup and not UsePlan.stands_up(body, selected):
		var cup: int = UsePlan.cup_slot(body)
		if cup >= 0:
			select(cup)
	_reached_for_cup = alone


# tool-verbs: the selected slot's item is the one in hand. The local body takes it at once (the
# prompt reads it) and the host is told when it changes; a new body (a rejoin) is told again.
func _hold_selected() -> void:
	if body.held_slot == selected:
		return
	body.held_slot = selected
	if session != null and is_instance_valid(session) and session.is_inside_tree():
		session.hold_slot(selected)


## Whether the use button may start a use now: what lets a slot input through, and no crafting
## list open.
func accepts_use() -> bool:
	return accepts_input() and not list_open.call() and not hands_taken


## Why the host would refuse `plan` for slot `slot` on the state this peer sees, or OK: the
## plan's own reason (an empty slot, no use), then the acting player's, then the item's, as
## `CoopSession.use_for` checks them.
func use_reason(plan: UsePlan, slot: int) -> ItemUser.Reason:
	if plan.reason != ItemUser.Reason.OK:
		return plan.reason
	var actor: ItemUser.Reason = UsePlan.actor_reason(body, at_sea(), slot, plan.use_index, plan.target, UsePlan.may_stand_self(body, session))
	if actor != ItemUser.Reason.OK:
		return actor
	return ItemUser.check(body, slot, plan.use_index, plan.target)


## The refusal line for `reason` about slot `slot`'s use `use_index`: a missing tool is named by
## its phrase ("Te falta con qué abrir el coco."), a thing missing from the bag by its name and a weather by its
## own line (que-le-falta); only what has no line of its own reads "not now".
## A use that would do nothing names why (wasted_line).
func refusal_line(reason: ItemUser.Reason, slot: int, use_index: int, target: PlayerBody = null) -> String:
	var locale := _locale()
	# con-el-mando-en-la-mano: on the ground with nobody to help, a sábila is no use and a drink is all.
	if (reason == ItemUser.Reason.NO_USE or reason == ItemUser.Reason.DOWN) and UsePlan.may_stand_self(body, session):
		return text.refusal(&"down_drink", locale)
	if reason == ItemUser.Reason.NOTHING_TO_DO:
		var item := ItemUser.item_at(body, slot)
		# jaba-amarra: a bundle that cannot be opened has nowhere to put what is inside (la-nevera: in
		# its kind's words, the cooler's or the jaba's).
		if Jaba.opens(item.uses[use_index]):
			return text.refusal(Jaba.kind_of(item).no_room_refusal_id, locale)
		# el-cinto: gear whose pockets are full does not come off.
		if Equipo.wears(item.uses[use_index]) and body.inventory.pockets_full(slot):
			return text.refusal(&"pockets_full", locale)
		var target_name: String = session.player_name(session.peer_of(target)) if target != null and session != null else ""
		return wasted_line(item.uses[use_index], body, target, target_name, text, locale)
	# a-la-primera: a thing nobody uses from the hand (wood, a line, pliers) says where it says what it is for.
	if reason == ItemUser.Reason.NO_USE and not _card_key.is_empty() and not row_on_glass.has_area():
		return text.refusal(&"no_use_card", locale) % _card_key
	if reason == ItemUser.Reason.CONDITION:
		var missing := ItemUser.failed_condition(body, slot, use_index)
		# la-leccion: Caridad's charts read the sky only at night, and only a clear one.
		var looked := ItemUser.item_at(body, slot)
		if missing != null and looked != null and ItemUser.looks_up(looked.uses[use_index]):
			if missing.kind == ConditionData.Kind.DAY_PHASE_IS:
				return text.refusal(&"sky_day", locale)
			if missing.kind == ConditionData.Kind.WEATHER_IS_CLEAR:
				return text.refusal(&"sky_cloudy", locale)
		# el-domino: the dominoes are for the night, by the fire.
		if missing != null and looked != null and ItemUser.deals(looked.uses[use_index]) and missing.kind == ConditionData.Kind.DAY_PHASE_IS:
			return text.refusal(&"dominoes_day", locale)
		# el-cofre-del-capitan: the solar charger wants the sun, whichever of the two fails.
		if missing != null and looked != null and ItemUser.charges(looked.uses[use_index]) and (missing.kind == ConditionData.Kind.DAY_PHASE_IS or missing.kind == ConditionData.Kind.WEATHER_IS_CLEAR):
			return text.refusal(&"need_sun", locale)
		# efecto-entero: a use that wants a lit fire near (wild tobacco) says so.
		if missing != null and missing.kind == ConditionData.Kind.LIT_FIRE_NEARBY and not missing.negate:
			return text.refusal(&"need_fire", locale)
		# la-sal: the only catch carried is podrido, and salt keeps none of that.
		if missing != null and missing.sound_only and _carries_rotten(looked):
			return text.refusal(&"rotten_catch", locale)
		# el-canal-68: a use that works only so far out (the VHF, near the Keys) hears nobody.
		if reads_band(missing):
			return text.refusal(&"no_signal", locale)
		# las-rarezas: the GPS wants a live battery beside it.
		if missing != null and missing.kind == ConditionData.Kind.POWER_NEARBY:
			return text.refusal(&"need_power", locale)
		var is_tool: bool = missing != null and missing.kind == ConditionData.Kind.HAS_CAPABILITY and not missing.negate
		var phrase: String = text.tool_phrase(missing.capability, locale) if is_tool else ""
		if not phrase.is_empty():
			return text.refusal(CONDITION_KEY, locale) % phrase
		# que-le-falta: a use that takes something else from the bag names it, and one that waits for the
		# breeze says so, in the words the ways out have for both.
		if missing != null and missing.kind == ConditionData.Kind.WEATHER_IS:
			# Nobody waits for a breeze on an island the board has no way out of.
			var way: RouteData = RouteStay.route_of(looked, use_index)
			var routes: IslandRoutes = session.get_node_or_null("Routes") as IslandRoutes if way != null and session != null else null
			if routes != null and not routes.offers(way.id):
				return text.refusal(RouteRefusal.NOT_HERE, locale)
			var why: Dictionary = RouteRefusal.of_condition(missing)
			return RouteRefusal.line(why["key"], why["ref"], why["amount"], text, locale)
		var wanted: String = MissingForUse.words(body, looked, locale)
		if not wanted.is_empty():
			return text.refusal(RouteRefusal.ITEM, locale) % wanted
	return text.refusal(REFUSAL_KEYS.get(reason, NOT_NOW_KEY), locale)


# la-sal: whether the player carries, gone podrido, something a use of `item` takes only while sound.
func _carries_rotten(item: ItemData) -> bool:
	for action: ItemUseData in item.uses:
		for condition: ConditionData in action.conditions:
			if condition.kind == ConditionData.Kind.HAS_ITEM and condition.sound_only and body.inventory.count_id(condition.ref_id) > 0:
				return true
	return false


## el-canal-68: whether `condition` reads the distance band (DISTANCE_BAND_IS), alone or among the
## children of an ANY_OF or ALL_OF.
static func reads_band(condition: ConditionData) -> bool:
	if condition == null:
		return false
	if condition.kind == ConditionData.Kind.DISTANCE_BAND_IS:
		return true
	if condition.kind != ConditionData.Kind.ANY_OF and condition.kind != ConditionData.Kind.ALL_OF:
		return false
	for child: DataPart in condition.children:
		if reads_band(child as ConditionData):
			return true
	return false


## Why `action` would do nothing (inventory-hud "Uses that would do nothing"): on a teammate, that
## they do not need it; else the line of the first meter it raises ("No tienes sed."), of the one
## status it cures ("No 'tás sangrando."), or that there is nothing to cure; lo-que-dice-la-tarjeta: of one
## whose only gain was had today (the solar charger), that.
static func wasted_line(action: ItemUseData, actor: PlayerBody, target: PlayerBody, target_name: String, words: HudText, locale: String = Habla.locale) -> String:
	if target != null and target != actor:
		return words.refusal(&"wasted_other", locale) % target_name
	var cures: Array[DataEnums.Status] = []
	var had: bool = false
	for effect: EffectData in action.effects:
		# lo-que-cuesta: the reader's own: a friend beside who is full has not had theirs, and theirs is not why.
		if effect != null and EffectApplier.had_already(effect, actor):
			had = true
			continue
		if effect.kind == EffectData.Kind.METER_ADD and effect.amount > 0.0:
			return words.wasted_meter(effect.meter, locale)
		if effect.kind == EffectData.Kind.CURE_STATUS and not cures.has(effect.status):
			cures.append(effect.status)
	if cures.size() == 1:
		return words.wasted_status(cures[0], locale)
	return words.refusal(&"wasted_today" if had and cures.is_empty() else &"wasted_cures", locale)


## Whether the local player left the island by a route and is on the crossing (design D11).
func at_sea() -> bool:
	if session == null or not is_instance_valid(session) or not _has_body():
		return false
	return session.has_left(session.peer_of(body))


func _has_body() -> bool:
	return is_instance_valid(body)


# sin-apretar: the use button's hold, which one press keeps while a use fills.
func _use_down() -> bool:
	return _use_press.read(PlayerInput.one_press, PlayerInput.held(USE_ACTION), _use_plan != null)


# sin-apretar: the card button's hold; one press keeps the card open until the next, while there is
# something to read about. la-primera-pagina: so does a tap for a player who holds, until they go on with
# something else (`_puts_card_away`); a longer press is a hold, and ends as it comes up.
func _card_down(holds_item: bool, delta: float) -> bool:
	if card_on_glass:
		return true
	var down: bool = InputMap.has_action(CARD_ACTION) and PlayerInput.held(CARD_ACTION)
	var goes_on: bool = holds_item and accepts_input()
	if not PlayerInput.one_press:
		goes_on = goes_on and _card_s < CARD_TAP_S and not _puts_card_away()
	if down and not _card_was_down:
		_card_s = 0.0
		_card_from = body.global_position
		_card_health = body.meters.health
		_card_alert = notice.shown_text()
		_card_danger = danger_called.call()
	elif down:
		_card_s += delta
	_card_was_down = down
	return _card_press.update(down, goes_on)


# la-primera-pagina: whether the player has gone on with something else since the tap that opened the card:
# a key that acts, a step or two, or a danger they did not know of then (a blow, a grip, a new alert on the
# notice row, a call at sea).
func _puts_card_away() -> bool:
	for action: StringName in CARD_CLOSERS:
		if InputMap.has_action(action) and Input.is_action_just_pressed(action):
			return true
	var blow: bool = _card_health - body.meters.health >= CARD_BLOW
	_card_health = body.meters.health
	if blow or body.gripped or body.global_position.distance_to(_card_from) > CARD_STEPS_PX:
		return true
	if notice.shown_priority() == HudNotice.Priority.ALERT and notice.shown_text() != _card_alert:
		return true
	_card_danger = _card_danger and danger_called.call()
	return not _card_danger and danger_called.call()


# One frame of the use button: a fresh press picks and checks the use, a held one times it.
func _update_use(delta: float) -> void:
	if not _use_down():
		# dicho-a-tiempo: a use let go almost at once was a tap: say that it is held.
		if not PlayerInput.one_press and _use_plan != null and _use_timer.running and _use_timer.elapsed_s < InteractPrompt.TAP_S:
			notice.show_line(text.line(&"hold_it", _locale()) % _use_key)
		_use_latched = false
		_cancel_use()
		return
	var fresh: bool = not _use_latched
	_use_latched = true
	if not accepts_use():
		_cancel_use()
		return
	if fresh:
		_begin_use()
	elif _use_plan != null and not _same_use():
		_cancel_use()
	if _use_plan == null:
		return
	if _use_timer.advance(delta):
		_send_use()
	else:
		slot_view(_use_slot).set_ring(_use_timer.progress())


# A fresh press: refuse with a reason, or start timing the use.
func _begin_use() -> void:
	var plan := UsePlan.choose(body, selected, session)
	var reason: ItemUser.Reason = use_reason(plan, selected)
	if reason != ItemUser.Reason.OK:
		notice.show_line(refusal_line(reason, selected, plan.use_index, plan.target))
		AudioManager.play_sfx(REFUSE_SOUND)
		slot_view(selected).refuse()
		return
	_use_plan = plan
	_use_slot = selected
	_use_item_id = body.inventory.slots[selected].item_id
	var item := ItemUser.item_at(body, selected)
	_use_timer.start(item.uses[plan.use_index].time_s)
	if plan.target != null:
		# se-te-ve-en-el-cuerpo: whoever is given it, and everybody else, sees it held out.
		_handed = false
		Giving.of(session).offer(_use_slot, plan.target_peer)


# Whether the hold in progress still names the use it began with, and that use still passes.
func _same_use() -> bool:
	if selected != _use_slot or body.inventory.slots[selected].item_id != _use_item_id:
		return false
	var now := UsePlan.choose(body, selected, session)
	if now.use_index != _use_plan.use_index or now.target != _use_plan.target:
		return false
	return use_reason(now, selected) == ItemUser.Reason.OK


func _send_use() -> void:
	var plan := _use_plan
	var slot: int = _use_slot
	_cancel_use()
	if session != null and is_instance_valid(session):
		session.use_item(slot, plan.use_index, plan.target_peer)
	use_sent.emit(slot, plan.use_index, plan.target_peer)


# Drops the hold in progress, if any; the button stays taken until it is let go.
func _cancel_use() -> void:
	var view := slot_view(_use_slot)
	if view != null:
		view.set_ring(0.0)
	_use_timer.reset()
	if _use_plan != null and _use_plan.target_peer != 0:
		_offer_over()
	_use_plan = null
	_use_slot = -1
	_use_item_id = &""


func _give_pressed() -> bool:
	return InputMap.has_action(GIVE_ACTION) and PlayerInput.held(GIVE_ACTION)


## The teammate the give button would hand the selected item to now, or null (solo always).
func give_receiver() -> PlayerBody:
	if not _has_body() or session == null or not is_instance_valid(session):
		return null
	return HandOver.receiver(body, session)


## ahi-te-va: the teammate the give button would throw the selected item to now: nobody stands beside this
## player, and that one is a few tiles off in the way they are drawn looking. Null for none, and solo.
func toss_receiver() -> PlayerBody:
	if not _has_body() or session == null or not is_instance_valid(session) or at_sea() or give_receiver() != null:
		return null
	var look := body.get_node_or_null(^"Look")
	var toward: Vector2 = look.call(&"facing_way") if look != null and look.has_method(&"facing_way") else Vector2.ZERO
	return Toss.target(body, selected, session, toward, TossTuning.standard())


# One frame of the give button (coop-hands "Hand-over"): a fresh press with a teammate in reach is
# checked as the host will and refused with its line, or timed; at the end the request goes to the
# host. Letting go, changing the selection or the slot's item, the teammate leaving reach, or a
# use under way cancels. One press makes at most one hand-over.
func _update_give(delta: float) -> void:
	if not _give_press.read(PlayerInput.one_press, _give_pressed(), _give_slot >= 0):
		# a-la-primera: let go almost at once it was a tap, which put nothing down and said nothing.
		if not PlayerInput.one_press and _give_slot >= 0 and _give_timer.elapsed_s < InteractPrompt.TAP_S:
			notice.show_line(text.line(&"hold_it", _locale()) % InputLabels.label_for(GIVE_ACTION, device, text, _locale()))
		_give_latched = false
		_cancel_give()
		return
	var fresh: bool = not _give_latched
	_give_latched = true
	if not accepts_use() or _use_plan != null:
		_cancel_give()
		return
	if fresh:
		_begin_give()
	elif _give_slot >= 0 and not _same_give():
		_cancel_give()
	if _give_slot < 0:
		return
	if _give_timer.advance(delta):
		_send_give()
	else:
		slot_view(_give_slot).set_ring(_give_timer.progress())


func _begin_give() -> void:
	# bota-algo: nothing is given at sea, whoever stands there, so the key throws it over the side.
	var to: PlayerBody = give_receiver() if not at_sea() else null
	# a-quien-le-toca: a dare that stands is taken with the same key, and an empty hand dares.
	var darer: int = Suertes.of(session).dared_by if to != null else 0
	if darer != 0 or (to != null and ItemUser.item_at(body, selected) == null):
		Suertes.of(session).ask(darer if darer != 0 else session.peer_of(to))
		return
	if ItemUser.item_at(body, selected) == null:
		return
	var far: bool = to == null
	if far:
		to = toss_receiver()
	if to == null:
		_begin_set_down()
		return
	var reason: HandOver.Reason = _give_reason(to, far)
	if reason != HandOver.Reason.OK:
		notice.show_line(HandOver.refusal_line(reason, session.player_name(session.peer_of(to)), text, _locale()))
		AudioManager.play_sfx(REFUSE_SOUND)
		slot_view(selected).refuse()
		return
	_give_slot = selected
	_give_item_id = body.inventory.slots[selected].item_id
	_give_to = to
	_tossing = far
	_give_timer.start(_party.handover_hold_s)
	if not far:
		_handed = false
		Giving.of(session).offer(_give_slot, session.peer_of(to))


# suelta-algo (inventory-hud "Setting down with the give button"): nobody in reach to give to, so the hold
# lays the whole stack at the player's feet. Checked as the host will, and refused with its line.
func _begin_set_down() -> void:
	if session == null or not is_instance_valid(session):
		return
	var reason: SetDown.Reason = SetDown.check(body, selected, at_sea())
	if reason != SetDown.Reason.OK:
		notice.show_line(SetDown.refusal_line(reason, text, _locale()))
		AudioManager.play_sfx(REFUSE_SOUND)
		slot_view(selected).refuse()
		return
	_dropping = true
	_dropping_at_sea = at_sea()
	_give_slot = selected
	_give_item_id = body.inventory.slots[selected].item_id
	_give_timer.start(_party.handover_hold_s)


func _same_give() -> bool:
	if _dropping:
		# A teammate who steps up meanwhile ends it: the same button would now give (not at sea).
		# Nor does what was begun on the sand end in the sea because somebody launched meanwhile.
		return selected == _give_slot and body.inventory.slots[selected].item_id == _give_item_id and at_sea() == _dropping_at_sea and (at_sea() or give_receiver() == null) and SetDown.check(body, selected, at_sea()) == SetDown.Reason.OK
	if selected != _give_slot or body.inventory.slots[selected].item_id != _give_item_id or not is_instance_valid(_give_to):
		return false
	return _give_reason(_give_to, _tossing) == HandOver.Reason.OK


func _give_reason(to: PlayerBody, far: bool) -> HandOver.Reason:
	return Toss.check(body, selected, to, at_sea(), TossTuning.standard()) if far else HandOver.check(body, selected, to, at_sea())


func _send_give() -> void:
	var slot: int = _give_slot
	if _dropping:
		_cancel_give()
		session.set_down_item(slot)
		set_down_sent.emit(slot)
		return
	var peer: int = session.peer_of(_give_to) if is_instance_valid(session) and is_instance_valid(_give_to) else 0
	var far: bool = _tossing
	_handed = peer != 0 and not far
	_cancel_give()
	if peer == 0:
		return
	if far:
		session.toss_item(slot, peer)
		toss_sent.emit(slot, peer)
		return
	session.give_item(slot, peer)
	give_sent.emit(slot, peer)


func _cancel_give() -> void:
	var view := slot_view(_give_slot)
	if view != null:
		view.set_ring(0.0)
	_give_timer.reset()
	if _give_to != null and not _tossing and not _handed:
		_offer_over()
	_dropping = false
	_tossing = false
	_give_slot = -1
	_give_item_id = &""
	_give_to = null


# se-te-ve-en-el-cuerpo: nothing is held out any more.
func _offer_over() -> void:
	if session != null and is_instance_valid(session) and session.is_inside_tree():
		Giving.of(session).withdraw()


# de-mano-a-mano: the host has answered: what was handed over is on its way (TakeFly), or in the bag still.
func _answered() -> void:
	if _handed:
		_handed = false
		_offer_over()


func _on_item_left(from_peer: int, _to_peer: int, _item_id: StringName) -> void:
	if session != null and is_instance_valid(session) and _has_body() and session.peer_of(body) == from_peer:
		_answered()


# The host refused a hand-over this peer's check let through (the state moved under it).
func _on_give_refused(reason: int, to_peer: int) -> void:
	_answered()
	if not _has_body() or session == null or not is_instance_valid(session) or notice == null:
		return
	notice.show_line(HandOver.refusal_line(reason as HandOver.Reason, session.player_name(to_peer), text, _locale()))
	AudioManager.play_sfx(REFUSE_SOUND)
	slot_view(selected).refuse()


## The item line with the give key added when a teammate is in reach and it fits `width` pixels:
## "<line> · [<key>] Dar: <teammate>", else without the name, else `line` alone.
static func with_give(line: String, key: String, verb: String, teammate: String, width: float = LINE_WIDTH_PX) -> String:
	if line.is_empty() or key.is_empty() or verb.is_empty():
		return line
	var short: String = "%s%s[%s] %s" % [line, SEPARATOR, key, verb]
	var full: String = "%s: %s" % [short, teammate]
	if not teammate.is_empty() and Letra.width_px(full) <= width:
		return full
	return short if Letra.width_px(short) <= width else line


# --- item-card -------------------------------------------------------------------------------------

## Whether the selected item's card is on show.
func card_shown() -> bool:
	return card != null and card.visible


## The card's rows for inventory slot `index` now, with no rows for an empty slot.
func card_text(index: int) -> ItemCardText:
	var item: ItemData = ItemUser.item_at(body, index) if _has_body() else null
	if item == null:
		return ItemCardText.new()
	var locale := _locale()
	var solo: bool = session == null or not is_instance_valid(session) or session.peer_ids().size() <= 1
	var rotten: bool = Spoilage.state_at(body, index) == Spoilage.State.PODRIDO
	return ItemCardText.build(item, body.inventory.slots[index], body, card_tuning, text, locale, recipes_for(item, locale, rotten), solo)


## The names of the recipes `item` goes into, by id or by one of its tags, in the catalog's order. One
## `rotten` counts for no tag (la-sal: "un pescado" is never a podrido one), only by its id.
func recipes_for(item: ItemData, locale: String, rotten: bool = false) -> PackedStringArray:
	var key: String = "%s|%s|%s" % [item.id, locale, rotten]
	if _recipe_names.has(key):
		return _recipe_names[key]
	var names: PackedStringArray = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if recipe == null:
			continue
		var takes: bool = recipe.inputs.has(item.id)
		for stage: BuildStageData in recipe.stages:
			takes = takes or (stage != null and stage.inputs.has(item.id))
		for tag: DataEnums.ItemTag in recipe.input_tags:
			takes = takes or (item.tags.has(tag) and not rotten)
		var recipe_name: String = recipe.get_display_name(locale)
		if takes and not recipe_name.is_empty() and not names.has(recipe_name):
			names.append(recipe_name)
	_recipe_names[key] = names
	return names


func _make_card() -> void:
	card_tuning = load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	card_hint_panel = PanelContainer.new()
	card_hint_panel.name = "CardHintPanel"
	card_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_hint_panel.theme_type_variation = weight_panel.theme_type_variation
	card_hint_panel.visible = false
	add_child(card_hint_panel)
	card_hint = Label.new()
	card_hint.name = "CardHint"
	card_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	card_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card_hint.visible = false
	add_child(card_hint)
	card = ItemCard.new()
	card.tuning = card_tuning
	add_child(card)


# One frame of the card button: held on a slot that holds an item, the card shows; the rows are
# built again only when what they read changes.
func _update_card(delta: float) -> void:
	if card == null:
		return
	var holds_item: bool = ItemUser.item_at(body, selected) != null
	var wanted: bool = _card_down(holds_item, delta)
	_show_card_hint(holds_item, wanted and _card_press.holds())
	if not holds_item or not wanted or not accepts_input():
		_hide_card()
		return
	var held := body.inventory.slots[selected]
	# Freshness left is read to the 10 s: the card says minutes, or seconds under two minutes.
	var inputs: Array = [selected, held.item_id, held.count, held.uses_left, _locale(), body.inventory.tuning.weight_limit, floori(ItemCardText.spoil_left(held, card_tuning) / 10.0)]
	# lo-que-dice-la-tarjeta: and the card of food that turns while it is read turns with it.
	inputs.append(Spoilage.state_at(body, selected))
	# fruta-roja: an open card of an unknown plant turns into the whole card once it is named.
	inputs.append(PlantLooks.hides(ItemUser.item_at(body, selected), body))
	inputs.append(Letra.size)
	inputs.append_array(_dimming_inputs())
	if card.visible and inputs == _card_inputs:
		return
	_card_inputs = inputs
	card_builds += 1
	card.show_card(card_text(selected), PlantLooks.shown_icon(ItemUser.item_at(body, selected), body))


func _hide_card() -> void:
	if card != null and card.visible:
		card.hide_card()
	_card_inputs = []


# "[V] Ficha" right of the strip, above the weight, while the selected slot holds an item; "[V] Cerrar" while
# a press keeps the card open with the key up.
func _show_card_hint(holds_item: bool, stays: bool = false) -> void:
	var line: String = text.line(&"close_note", _locale()) if stays else card_tuning.word(&"hint", _locale())
	# On a phone's glass the card has its own button in sight.
	var named: bool = holds_item and not _card_key.is_empty() and not row_on_glass.has_area()
	line = line % _card_key if named else ""
	if card_hint.text != line:
		card_hint.text = line
		_place_side(card_hint_panel, card_hint, _hint_drop())
	card_hint.visible = not line.is_empty()
	card_hint_panel.visible = card_hint.visible


func _locale() -> String:
	return CoopSession.locale_of(session)


func _unbind() -> void:
	if is_instance_valid(_inventory) and _inventory.changed.is_connected(_on_inventory_changed):
		_inventory.changed.disconnect(_on_inventory_changed)
	_inventory = null
	if is_instance_valid(_names) and _names.state_changed.is_connected(_on_inventory_changed):
		_names.state_changed.disconnect(_on_inventory_changed)
	_names = null


func _on_inventory_changed() -> void:
	refresh()


func _rebuild(count: int) -> void:
	for view: Control in _views:
		_slots.remove_child(view)
		view.queue_free()
	_views.clear()
	for i: int in count:
		var view := StripSlot.new()
		view.name = "Slot%d" % (i + 1)
		view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		view.clicked.connect(_on_slot_clicked.bind(i))
		_slots.add_child(view)
		_views.append(view)
	selected = clampi(selected, 0, maxi(count - 1, 0))
	_layout()


func _on_slot_clicked(index: int) -> void:
	if accepts_input():
		select(index)


func _layout() -> void:
	var row := strip_rect()
	for i: int in _views.size():
		_views[i].position = row.position + Vector2(i * (StripSlot.SIZE.x + SLOT_GAP), 0.0)
	_slots.visible = not row_on_glass.has_area()
	_place(panel, row)
	_place_line()
	_place_side(weight_panel, weight_label, _weight_drop())
	if card_hint != null:
		_place_side(card_hint_panel, card_hint, _hint_drop())


static func _weight_drop() -> float:
	return LARGE_WEIGHT_DROP if Letra.is_large() else WEIGHT_DROP


static func _hint_drop() -> float:
	return LARGE_WEIGHT_DROP - Letra.row_px() - 1.0 if Letra.is_large() else -HINT_RISE


# One of the two small windows right of the strip, `drop` px under the strip's top, as wide as its words.
func _place_side(window: PanelContainer, words: Label, drop: float) -> void:
	var row := strip_rect()
	Letra.dress(words)
	var width: float = minf(Letra.width_px(words.text) + 2.0 * WORDS_PAD, WEIGHT_WIDTH)
	var rect := Rect2(row.end.x + WEIGHT_GAP, row.position.y + drop, width, Letra.row_px())
	if rect.end.x > _room_end:
		rect.position = Vector2(row.end.x - width, row.position.y - LINE_RISE - (rect.size.y - LINE_HEIGHT))
	_place(window, rect)
	_place(words, rect.grow_individual(-WORDS_PAD, 0.0, 0.0, 0.0))


# The item line over the slots, as tall as its letters (la-ficha-en-grande) and as wide as its words.
func _place_line() -> void:
	var row := strip_rect()
	var tall: float = Letra.row_px()
	var width: float = minf(Letra.width_px(item_line.text) + 2.0 * WORDS_PAD, row.size.x)
	var left: float = row.position.x + floorf((row.size.x - width) / 2.0)
	var line_rect := Rect2(left, row.position.y - LINE_RISE - (tall - LINE_HEIGHT) + (LARGE_LINE_DROP if Letra.is_large() else 0.0), width, tall)
	Letra.dress(item_line)
	_place(item_line_panel, line_rect)
	_place(item_line, line_rect)


## ultima-vuelta: the foot of the selected item's line, where a notice of two rows stands while a window is open.
func item_line_foot() -> float:
	return minf(item_line_panel.position.y + item_line_panel.size.y, strip_rect().position.y)


## ultima-vuelta: the item's line waits while a notice stands over it.
func hide_item_line(hidden: bool) -> void:
	item_line.modulate.a = 0.0 if hidden else 1.0
	item_line_panel.modulate.a = item_line.modulate.a


func _place(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


func _show_slots() -> void:
	var locale := _locale()
	for i: int in _views.size():
		var held := body.inventory.slots[i]
		var item: ItemData = body.inventory.item_for(held.item_id) if not held.is_empty() else null
		var view := _views[i] as StripSlot
		view.show_item(item, held, _slot_key(i, locale), locale, PlantLooks.look_for(item, body))
		view.tooltip_text = _tooltip(i, item, locale)


func _slot_key(index: int, locale: String) -> String:
	if device != InputLabels.Device.KEYBOARD:
		return ""
	return InputLabels.label_for(StringName(SLOT_ACTION_FORMAT % (index + 1)), device, text, locale)


func _show_selection() -> void:
	for i: int in _views.size():
		(_views[i] as StripSlot).set_selected(i == selected)


func _show_weight() -> void:
	var inventory := body.inventory
	weight_label.text = weight_text(inventory.weight(), inventory.tuning.weight_limit, text, _locale())
	_place_side(weight_panel, weight_label, _weight_drop())


# The selected item's name and, when it has a use, the use key, its verb and the teammate it
# goes to. Nothing for an empty slot.
func _show_line() -> void:
	var line: String = ""
	var effects: String = ""
	var item: ItemData = ItemUser.item_at(body, selected) if _has_body() else null
	if item != null:
		var locale := _locale()
		var plan := UsePlan.choose(body, selected, session)
		var verb: String = ""
		var teammate: String = ""
		# At sea the use button is refused (design D11), so the line names no key and no verb.
		if plan.use_index >= 0 and not at_sea():
			verb = text.slot_use_verb(item.uses[plan.use_index], body.inventory.slots[selected], locale)
			# lo-que-falta-por-decir: a long use says its seconds, as a long hold's prompt does: let go of a
			# coconut halfway and nothing had happened, with nothing to say why.
			var takes_s: float = item.uses[plan.use_index].time_s
			if takes_s >= InteractPrompt.SAYS_TIME_S:
				verb = "%s (%s)" % [verb, text.line(&"hold_seconds", locale) % ceili(takes_s)]
			if plan.target != null and session != null:
				teammate = session.player_name(plan.target_peer)
			# damage-feedback (inventory-hud "Effect line"): what that use does, on the notice row.
			# salpreso: for food that has turned, the line shows what it gives now.
			effects = EffectLine.text(Spoilage.action_for(item.uses[plan.use_index], Spoilage.state_at(body, selected)), body, plan.target, text, locale)
			# fruta-roja (inventory-hud "An unknown plant on the HUD"): what an unnamed plant does is
			# the gamble, so the line says so and nobody "needs it more".
			var unnamed: bool = PlantLooks.hides(item, body)
			if unnamed:
				effects = text.line(&"unknown_effect", locale)
			# coop-hands "Who needs it more": a drink or a meal on yourself that a teammate nearby
			# needs more says so in the effect line's place; nothing is refused.
			if not unnamed and plan.target == null and session != null and is_instance_valid(session):
				var needier := HandOver.needier(body, item.uses[plan.use_index], session, _party)
				if needier != null:
					effects = text.line(&"needs_more", locale) % session.player_name(session.peer_of(needier))
			# la-tabla (inventory-hud "Launch warning"): a use that starts a route names who it would
			# leave ashore ("Papo se queda"); nothing is refused.
			var stays: String = InteractPrompt.stay_line(RouteStay.names(RouteStay.route_of(item, plan.use_index), body, session, locale), text, locale)
			if not stays.is_empty():
				effects = stays
		# salpreso (inventory-hud "Freshness on the item line"): "Pescado crudo (pasado)".
		var shown_name: String = Spoilage.label(PlantLooks.shown_name(item, body, locale), Spoilage.state_at(body, selected), text, locale)
		# coop-hands "Hand-over": the give key, while a teammate stands in reach (never solo).
		var to := give_receiver() if not at_sea() else null
		var receiver: String = session.player_name(session.peer_of(to)) if to != null else ""
		# ahi-te-va: or thrown to one a few tiles off, in the way this player looks.
		var far := toss_receiver()
		# suelta-algo: with nobody in reach the same key sets the stack down.
		var droppable: bool = to == null and is_instance_valid(session) and SetDown.check(body, selected, at_sea()) == SetDown.Reason.OK
		line = item_line_text(shown_name, _use_key, verb, teammate)
		# la-primera-pagina: the key that hits, for a weapon in hand; at sea nobody swings, nor on the ground.
		if item.weapon_damage > 0.0 and not at_sea() and not body.downed:
			line = with_give(line, _hit_key, text.line(&"hit", locale), "")
		# con-nombre-y-apellido: with a dare standing, or three hands to choose from, the line over this one
		# says what the keys do now.
		if hands_taken:
			line = ""
		elif TouchNames.glass() and list_open.call():
			# al-alcance-del-dedo: under an open list the glass has none of these buttons.
			line = shown_name
		elif to != null and Suertes.of(session).dared_by != 0:
			pass
		elif to != null:
			line = with_give(line, _give_key, text.line(&"give", locale), receiver)
		elif far != null:
			line = with_give(line, _give_key, text.line(&"pitch" if AlBate.of(session).would_pitch(item.id, far) else &"toss", locale), session.player_name(session.peer_of(far)))
		elif droppable:
			line = with_give(line, _give_key, text.line(&"drop_sea" if at_sea() else &"drop", locale), "")
	elif _has_body() and not at_sea() and not (TouchNames.glass() and list_open.call()) and give_receiver() != null and Suertes.of(session).against == 0 and Suertes.of(session).dared_by == 0:
		line = text.line(&"suertes_dare", _locale()) % [_give_key, session.player_name(session.peer_of(give_receiver()))]
	if item_line.text != line:
		item_line.text = line
	_place_line()
	item_line.visible = not line.is_empty()
	item_line_panel.visible = item_line.visible
	# con-su-dibujo: nothing is used while a window of the player's is open, so what it would do waits.
	notice.show_rest("" if list_open.call() or hands_taken else effects)


## Whether slot `index` holds an item with a use the use button would refuse now (dimmed). On the ground with
## nobody to help, everything that would not stand the player up is; at sea nothing would (sin-llamada).
func refused_now(index: int) -> bool:
	if not _has_body() or ItemUser.item_at(body, index) == null:
		return false
	if UsePlan.may_stand_self(body, session):
		return at_sea() or not UsePlan.stands_up(body, index)
	var plan := UsePlan.choose(body, index, session)
	if plan.use_index < 0:
		return false
	var reason: ItemUser.Reason = use_reason(plan, index)
	return reason != ItemUser.Reason.OK and reason != ItemUser.Reason.EMPTY and reason != ItemUser.Reason.NO_USE


# Dims every slot whose use would be refused now; with `force` false only when what the check reads
# changed since the last pass (the inventory change already forces it through `refresh`).
func _show_dimming(force: bool) -> void:
	if not _has_body():
		return
	var inputs: Array = _dimming_inputs()
	if not force and inputs == _dim_inputs:
		return
	_dim_inputs = inputs
	dimming_passes += 1
	for i: int in _views.size():
		(_views[i] as StripSlot).set_dimmed(refused_now(i))
		(_views[i] as StripSlot).set_cure(cures_now(i))


## la-cura: whether slot `index` holds an item one of whose uses cures a status the player has now
## (the sábila while they bleed or are burnt). It reads the statuses every peer has synced. a-bordo-no: never at
## sea, where no use is allowed.
func cures_now(index: int) -> bool:
	if not _has_body() or at_sea() or UsePlan.may_stand_self(body, session):
		return false
	var item: ItemData = ItemUser.item_at(body, index)
	if item == null:
		return false
	for use: ItemUseData in item.uses:
		for effect: EffectData in use.effects:
			if effect != null and effect.kind == EffectData.Kind.CURE_STATUS and body.meters.has_status(effect.status):
				return true
	return false


# What the refusal check reads besides the inventory: being at sea, being down, the meters (whole
# points: a use is wasted only within a point of full), the statuses and (lo-armado-cumple), for a flare or
# a lamp in the bag, whether its light would go anywhere from where the player stands and faces.
func _dimming_inputs() -> Array:
	# lo-que-dice-la-tarjeta: and what comes once a day, already had or to be had again.
	var inputs: Array = [at_sea(), body.downed, body.meters.status_flags, body.meters.gains_taken, WeatherManager.sky.clock.day]
	for index: int in body.inventory.slots.size():
		var item: ItemData = ItemUser.item_at(body, index)
		if item == null:
			continue
		for use: ItemUseData in item.uses:
			inputs.append(ItemUser.light_reason(use, body))
	for meter: DataEnums.Meter in [DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER, DataEnums.Meter.HEAT, DataEnums.Meter.ENERGY, DataEnums.Meter.MORALE, DataEnums.Meter.HEALTH]:
		inputs.append(roundi(body.meters.value(meter)))
	return inputs


# "<name> · <verb>" for the mouse's tooltip: the name alone with no use, "" for an empty slot.
func _tooltip(index: int, item: ItemData, locale: String) -> String:
	if item == null:
		return ""
	var plan := UsePlan.choose(body, index, session)
	if plan.use_index < 0:
		return PlantLooks.shown_name(item, body, locale)
	return "%s%s%s" % [PlantLooks.shown_name(item, body, locale), SEPARATOR, text.slot_use_verb(item.uses[plan.use_index], body.inventory.slots[index], locale)]
