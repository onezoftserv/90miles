class_name CajonPanel
extends HudHoldPanel
## The cajón panel (el-cajon): opens on the HUD of the player who tapped a raft's locker, from the
## HUD window kit (`HudHoldPanel`, as the trade panel). It shows the locker's fill, a first row
## that puts the stack in the player's hand in it, one row per slot of the locker that takes that
## stack out, the warning that the locker goes down with the raft, and the keys. Up and down move
## the highlight, interact sends the highlighted row to the host as an intent, pause leaves. It
## reads the locker as this peer has it (the host's last word) and changes nothing itself.
## con-su-dibujo: its slots are drawn at the right as the strip's are, the highlighted one in the ring.

const TITLE_ROW: int = 0
const FIRST_CHOICE_ROW: int = 1
const PUT_CHOICE: int = 0
const COLUMNS: int = 3
const SLOT_STEP_PX: float = 27.0
const SLOT_GAP_PX: float = 8.0

## The locker the panel is open at.
var locker: RaftLocker = null
var highlighted: int = 0
var _slots: Array[StripSlot] = []


func _init() -> void:
	super()
	name = "CajonPanel"


## Opens the panel at `at`, the player allowed the hold reach from it.
func show_for(at: RaftLocker) -> bool:
	if not is_instance_valid(at):
		return false
	locker = at
	highlighted = PUT_CHOICE
	var opened: bool = _start(at, PlayerBody.HOLD_REACH_PX)
	if opened:
		# la-bulla: the lid creaks open (this peer only: the panel is its own).
		AudioManager.play_sfx(&"locker_open")
	return opened


## The rows that can be chosen: putting the stack in hand, then each slot of the locker.
func choice_count() -> int:
	return 1 + locker.slot_count() if is_instance_valid(locker) else 0


## Sends row `index` to the host: 0 puts the stack in hand, 1.. takes that slot's stack. Returns
## whether an intent was sent (a row with nothing to move sends none).
func choose(index: int) -> bool:
	if not _open or session == null or not is_instance_valid(locker) or index < 0 or index >= choice_count():
		return false
	var body := _body()
	if body == null:
		return false
	if index == PUT_CHOICE:
		var slot: int = ToolVerbs.held_slot(body)
		if slot == ToolVerbs.NO_SLOT or not locker.accepts(body.inventory, slot):
			return false
		session.cajon_put(locker, slot)
		return true
	var at: int = index - 1
	if locker.contents.slots[at].is_empty():
		return false
	session.cajon_take(locker, at)
	return true


## toca-la-fila: the locker's slot drawn at `at` in the HUD, or -1.
func slot_at(at: Vector2) -> int:
	for index: int in _slots.size():
		if _slots[index].visible and Rect2(_slots[index].position, Vector2(SLOT_STEP_PX, SLOT_STEP_PX)).has_point(at):
			return index
	return -1


func choice_at(row: int) -> int:
	return row - FIRST_CHOICE_ROW if row >= FIRST_CHOICE_ROW and row < mini(FIRST_CHOICE_ROW + choice_count(), FOOT_ROW - 1) else -1


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


# que-no-canse: a stack that comes into the bag is heard as any pick-up is (RunSounds).
func _is_heard() -> bool:
	return highlighted != PUT_CHOICE and is_instance_valid(locker) and locker.gives(_body(), highlighted - 1)


func _bar_width(rect: Rect2) -> float:
	return super(rect) - COLUMNS * SLOT_STEP_PX - SLOT_GAP_PX


func _lay_out() -> void:
	super()
	var rect: Rect2 = panel_rect()
	var at := Vector2(rect.end.x - PADDING.x - COLUMNS * SLOT_STEP_PX, _rows[head_rows].position.y)
	for index: int in _slots.size():
		_slots[index].position = at + Vector2(index % COLUMNS, floorf(float(index) / COLUMNS)) * SLOT_STEP_PX


func _show_slots() -> void:
	while _slots.size() < locker.slot_count():
		var slot := StripSlot.new()
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(slot)
		_slots.append(slot)
	for index: int in _slots.size():
		_slots[index].visible = index < locker.slot_count()
		if not _slots[index].visible:
			continue
		var stack: InventorySlot = locker.contents.slots[index]
		var item := locker.contents.item_for(stack.item_id) if not stack.is_empty() else null
		_slots[index].show_item(item, stack, "", locale, PlantLooks.look_for(item, locker.contents) if item != null else null)
		_slots[index].mark(highlighted == index + 1)


func _refresh() -> void:
	if not is_instance_valid(locker):
		return
	_clear_rows()
	_show_slots()
	_set_row(TITLE_ROW, text.line(&"cajon_title", locale) % [locker.used(), locker.slot_count()])
	var body := _body()
	var slot: int = ToolVerbs.held_slot(body) if body != null else ToolVerbs.NO_SLOT
	if slot == ToolVerbs.NO_SLOT:
		_set_row(FIRST_CHOICE_ROW, text.line(&"cajon_put_none", locale), true, highlighted == PUT_CHOICE)
	elif not locker.accepts(body.inventory, slot):
		_set_row(FIRST_CHOICE_ROW, text.line(&"cajon_put_refused", locale), true, highlighted == PUT_CHOICE)
	else:
		_set_row(FIRST_CHOICE_ROW, text.line(&"cajon_put", locale) % _stack_name(body.inventory, body.inventory.slots[slot]), false, highlighted == PUT_CHOICE)
	for index: int in locker.slot_count():
		var stack: InventorySlot = locker.contents.slots[index]
		var row: int = FIRST_CHOICE_ROW + 1 + index
		if row >= FOOT_ROW - 1:
			break
		if stack.is_empty():
			_set_row(row, text.line(&"cajon_empty", locale), true, highlighted == index + 1)
		else:
			_set_row(row, text.line(&"cajon_take", locale) % _stack_name(locker.contents, stack), false, highlighted == index + 1)
	_set_row(mini(FIRST_CHOICE_ROW + 1 + locker.slot_count(), FOOT_ROW - 1), text.line(&"cajon_warning", locale), true)
	_set_row(PANEL_LINES - 1, text.line(&"cajon_foot", locale) % (_move_keys() + [_key(INTERACT_ACTION), _close_key()]))


# "3 Coco": a stack's count and name.
func _stack_name(inventory: Inventory, stack: InventorySlot) -> String:
	var item := inventory.item_for(stack.item_id)
	# fruta-roja: an unnamed plant in the locker shows its run's look.
	return "%d %s" % [stack.count, PlantLooks.shown_name(item, inventory, locale) if item != null else String(stack.item_id)]
