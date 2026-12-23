class_name BalsaPage
extends HBoxContainer
## la-balsa-con-nombre: the raft's side of the Recuerdos page: on the left the names and the things to fly from
## its pole, each with its price or, once bought, a check box; on the right the raft with the row in focus on it,
## what is said of it and what a press does. A press buys and puts on, puts on what was bought, or takes it off
## (RaftShop.press, saved at once). Closed until every boost is bought: it can be read all the same. The list is
## read from raft_wares.tres. The same with exactly one player offline; in co-op each peer has its own.

## Something was bought, put on or taken off (already saved).
signal changed

const NAMES_HEADING: String = "Nombres: %d de %d"
const FLAGS_HEADING: String = "Para el palo: %d de %d"
const POINTS_LINE: String = "Puntos: %d"
const COST: String = "Cuesta %d puntos y es tuyo para siempre."
const COST_SHORT: String = "Cuesta %d puntos. Te faltan %d."
const COST_SHORT_ONE: String = "Cuesta %d puntos. Te falta uno."
const COST_CLOSED: String = "Cuesta %d puntos."
const ON: String = "Lo lleva tu balsa. Otra vez y se lo quitas."
const OWNED: String = "Es tuyo. Dale y va en tu balsa."
const NOTE: String = "Un nombre y una cosa en el palo: no ayudan, dan gusto. En partida ajena, el nombre lo pone quien hospeda."
const NOTE_CLOSED: String = "Primero lo que ayuda: cuando compres todas las ventajas, los puntos son para la balsa."
const NOTE_ALL: String = "Ya es la balsa mejor puesta del Estrecho."
## On a phone the first tap reads a row and the second buys it: what is bought is not given back.
const COST_AGAIN: String = "Cuesta %d puntos. Tócalo otra vez y es tuyo."
## Between the last name and the heading of what flies from the pole.
const GROUP_ROOM_PX: float = 3.0
## Rows that show with the list at its top.
const ROWS_ON_SHOW: int = 10
const BUY_SOUND: StringName = &"keepsake_pick"
const SHUT_SOUND: StringName = &"page_turn"

## What the rows show, top to bottom, the names first.
var wares: Array[RaftWare] = []

var _perfil: Perfil = null
var _focused: RaftWare = null
# On a phone, the row that the next tap on it buys.
var _touched: RaftWare = null

@onready var scroll: ScrollContainer = %WaresScroll
@onready var points: Label = %BalsaPoints
@onready var preview: RaftPreview = %RaftPreview
@onready var title: Label = %WareTitle
@onready var words: Label = %WareWords
@onready var hint: Label = %WareHint
@onready var _list: VBoxContainer = %Wares


## Lists what the raft can carry and what `perfil` has of it.
func show_profile(perfil: Perfil) -> void:
	_perfil = perfil
	_touched = null
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	wares.clear()
	_add_group(LaBalsa.wares().names)
	_add_group(LaBalsa.wares().flags)
	scroll.scroll_vertical = 0
	refresh()


func _add_group(group: Array[RaftWare]) -> void:
	var label := Label.new()
	label.theme_type_variation = &"PanelLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	if not wares.is_empty():
		var room := Control.new()
		room.custom_minimum_size.y = GROUP_ROOM_PX
		room.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_list.add_child(room)
	_list.add_child(label)
	for ware: RaftWare in group:
		wares.append(ware)
		var row := HBoxContainer.new()
		row.name = String(ware.id)
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.clip_text = true
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.text = Habla.field(ware, "name")
		button.pressed.connect(_on_pressed.bind(ware))
		button.focus_entered.connect(describe.bind(ware))
		button.mouse_entered.connect(button.grab_focus)
		row.add_child(button)
		MenuLook.follow_ring(scroll, button)
		var price := Label.new()
		price.theme_type_variation = &"PanelLabel"
		price.custom_minimum_size.x = 14.0
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		row.add_child(price)
		_list.add_child(row)


## The rows' buttons, one per entry of `wares`.
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _list.get_children():
		if child is HBoxContainer and not child.is_queued_for_deletion():
			found.append(child.get_child(0) as Button)
	return found


## Shows what each row is worth now: bought, on, within reach or not.
func refresh() -> void:
	points.text = Habla.t(POINTS_LINE) % (_perfil.puntos if _perfil != null else 0)
	var shown: Array[Button] = buttons()
	for i: int in mini(shown.size(), wares.size()):
		var ware: RaftWare = wares[i]
		var owned: bool = RaftShop.owns(_perfil, ware.id)
		shown[i].theme_type_variation = &"" if owned or RaftShop.can_buy(_perfil, ware.id) else RecuerdosScreen.LOCKED_LOOK
		shown[i].icon = get_theme_icon(&"checked" if RaftShop.is_on(_perfil, ware.id) else &"unchecked", RecuerdosScreen.CHECK_THEME) if owned else null
		(shown[i].get_parent().get_child(1) as Label).text = "" if owned else str(ware.cost)
	var headings: Array[Node] = _list.get_children().filter(func(child: Node) -> bool: return child is Label)
	for i: int in headings.size():
		var group: Array[RaftWare] = LaBalsa.wares().names if i == 0 else LaBalsa.wares().flags
		var have: int = group.filter(func(ware: RaftWare) -> bool: return RaftShop.owns(_perfil, ware.id)).size()
		(headings[i] as Label).text = Habla.t(NAMES_HEADING if i == 0 else FLAGS_HEADING) % [have, group.size()]


## Shows `ware` on the raft beside what it has on, what is said of it and what a press does.
func describe(ware: RaftWare) -> void:
	_focused = ware
	var painted: RaftWare = ware if ware.is_name() else LaBalsa.name_ware(StringName(RaftShop.painted_by(_perfil)))
	var flown: RaftWare = ware if not ware.is_name() else LaBalsa.flag_ware(StringName(RaftShop.flown_by(_perfil)))
	preview.show_raft(painted.name_es if painted != null else "", flown.look if flown != null else &"")
	title.text = Habla.field(ware, "name")
	if ware.is_name() and Habla.locale.begins_with("en"):
		title.text = "%s: %s" % [ware.name_en, ware.gloss_en]
	words.text = Habla.field(ware, "line")
	var missing: int = ware.cost - (_perfil.puntos if _perfil != null else 0)
	if RaftShop.is_on(_perfil, ware.id):
		hint.text = ON
	elif RaftShop.owns(_perfil, ware.id):
		hint.text = OWNED
	elif not RaftShop.is_open(_perfil):
		hint.text = Habla.t(COST_CLOSED) % ware.cost
	elif missing > 1:
		hint.text = Habla.t(COST_SHORT) % [ware.cost, missing]
	elif missing == 1:
		hint.text = Habla.t(COST_SHORT_ONE) % ware.cost
	else:
		hint.text = Habla.t(COST) % ware.cost


# con-los-dedos: a finger reads a row only by pressing it, so on a phone the first tap on one that can be bought
# shows it and the second buys it. What is bought goes on and off with one, as everywhere.
func _on_pressed(ware: RaftWare) -> void:
	if TouchNames.glass() and _touched != ware and RaftShop.can_buy(_perfil, ware.id):
		_touched = ware
		describe(ware)
		hint.text = Habla.t(COST_AGAIN) % ware.cost
		return
	_touched = null
	press(ware)


## Buys `ware`, puts it on or takes it off (saved at once). Returns whether anything changed.
func press(ware: RaftWare) -> bool:
	var bought: bool = not RaftShop.owns(_perfil, ware.id)
	var done: bool = RaftShop.press(_perfil, ware.id)
	refresh()
	describe(ware)
	if done:
		AudioManager.play_sfx(BUY_SOUND if bought or RaftShop.is_on(_perfil, ware.id) else SHUT_SOUND)
		changed.emit()
	else:
		# cada-cosa-a-su-hora: a name that cannot be paid for says no, as a boost beside it does.
		RecuerdosScreen.refuse()
	return done


## The focus goes to the name the raft has, else to the first one that can be bought, else to the first. It is
## brought into view, so the page opens on it however far down it is.
func take_focus() -> void:
	_touched = null
	var shown: Array[Button] = buttons()
	if shown.is_empty():
		return
	var at: int = wares.find_custom(func(ware: RaftWare) -> bool: return RaftShop.is_on(_perfil, ware.id))
	if at < 0:
		at = maxi(wares.find_custom(func(ware: RaftWare) -> bool: return RaftShop.can_buy(_perfil, ware.id)), 0)
	shown[at].grab_focus()
	if at < ROWS_ON_SHOW:
		scroll.set_deferred(&"scroll_vertical", 0)
	else:
		_bring_into_view(shown[at])


# As in LoVistoPage: the rows have their places two frames after the press that shows the page.
func _bring_into_view(row: Button) -> void:
	var tree := get_tree()
	await tree.process_frame
	await tree.process_frame
	if is_instance_valid(row) and row.has_focus():
		scroll.ensure_control_visible(row)
		MenuLook.show_ring(scroll, row)


## The line under the page.
func note() -> String:
	if not RaftShop.is_open(_perfil):
		return NOTE_CLOSED
	return NOTE if RaftShop.left_to_buy(_perfil) else NOTE_ALL
