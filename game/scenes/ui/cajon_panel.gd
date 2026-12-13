class_name CajonPanel
extends HudHoldPanel
## The cajón panel (el-cajon): opens on the HUD of the player who tapped a raft's locker, from the
## HUD window kit (`HudHoldPanel`, as the trade panel). It shows the locker's fill, a first row
## that puts the stack in the player's hand in it, one row per slot of the locker that takes that
## stack out, the warning that the locker goes down with the raft, and the keys. Up and down move
## the highlight, interact sends the highlighted row to the host as an intent, pause leaves. It
## reads the locker as this peer has it (the host's last word) and changes nothing itself.

const TITLE_ROW: int = 0
const FIRST_CHOICE_ROW: int = 1
const PUT_CHOICE: int = 0

## The locker the panel is open at.
var locker: RaftLocker = null
var highlighted: int = 0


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


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


func _refresh() -> void:
	if not is_instance_valid(locker):
		return
	_clear_rows()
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
		if row >= PANEL_LINES - 2:
			break
		if stack.is_empty():
			_set_row(row, text.line(&"cajon_empty", locale), true, highlighted == index + 1)
		else:
			_set_row(row, text.line(&"cajon_take", locale) % _stack_name(locker.contents, stack), false, highlighted == index + 1)
	_set_row(PANEL_LINES - 2, text.line(&"cajon_warning", locale), true)
	_set_row(PANEL_LINES - 1, text.line(&"cajon_foot", locale) % [_key(INTERACT_ACTION), _key(PAUSE_ACTION)])


# "3 Coco": a stack's count and name.
func _stack_name(inventory: Inventory, stack: InventorySlot) -> String:
	var item := inventory.item_for(stack.item_id)
	# fruta-roja: an unnamed plant in the locker shows its run's look.
	return "%d %s" % [stack.count, PlantLooks.shown_name(item, inventory, locale) if item != null else String(stack.item_id)]
