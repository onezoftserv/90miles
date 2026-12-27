class_name TradePanel
extends HudHoldPanel
## The trade panel (trade, npcs-dialogue "The trade panel"): opens on the HUD of the player whose
## talk with a trader ran to its last line. It shows what they hold out and what a unit of it is
## worth, a line when the trader is wary, one row per offer priced in units of the held item (a
## row they cannot pay, that is sold out or that gives what they hold out is dimmed), a last row that
## gives one unit as a gift, the trader's short answer to the last ask, and the keys. Up and down move the highlight,
## interact asks the host for the highlighted row, pause leaves. The strip's own keys still change
## the item in hand while it is open, and the prices follow. Nothing here changes the game.

## con-su-dibujo: at the right, what the player pays and, under an arrow, what the highlighted row gives, in the
## strip's own slots.

const ANSWER_LINES: int = 2
## con-ojos-frescos: the trader's answer has a colour of its own, or it reads as one more offer of the list.
const ANSWER_COLOR: Color = Color("#d9a066")
const SLOT_GAP_PX: float = 8.0
const ARROW_GAP_PX: float = 2.0

var trades: TradeKeeper = null
var npc: NpcData = null
var trader: TraderData = null
var highlighted: int = 0
var _answer: String = ""
# The slot in the hand when the last answer came: another slot asks anew, and what a trade lays in the same one does not.
var _asked_slot: int = -1
var _pays: StripSlot = StripSlot.new()
var _gets: StripSlot = StripSlot.new()
var _arrow: TextureRect = TextureRect.new()


func _init() -> void:
	super()
	name = "TradePanel"
	head_rows = 2
	_arrow.texture = ScenePanel.ARROW_TEXTURE
	for node: Control in [_pays, _gets, _arrow]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(node)


## The room a row over the slots' foot has for its words.
static func list_px() -> float:
	return row_width() - StripSlot.SIZE.x - SLOT_GAP_PX


func _bar_width(rect: Rect2) -> float:
	return super(rect) - StripSlot.SIZE.x - SLOT_GAP_PX


func _lay_out() -> void:
	super()
	var rect: Rect2 = panel_rect()
	var at := Vector2(rect.end.x - PADDING.x - StripSlot.SIZE.x, _rows[head_rows].position.y)
	_pays.position = at
	_arrow.position = at + Vector2(floorf((StripSlot.SIZE.x - ScenePanel.ARROW_TEXTURE.get_width()) / 2.0), StripSlot.SIZE.y + ARROW_GAP_PX)
	_gets.position = at + Vector2(0.0, StripSlot.SIZE.y + 2.0 * ARROW_GAP_PX + ScenePanel.ARROW_TEXTURE.get_height())


## Opens the panel for `of_npc`, who stands at `speaker`.
func show_for(of_npc: NpcData, of_trader: TraderData, speaker: Node2D) -> bool:
	if of_npc == null or of_trader == null or of_trader.offers.is_empty():
		return false
	npc = of_npc
	trader = of_trader
	highlighted = 0
	_answer = ""
	_asked_slot = -1
	least_rows = head_rows + choice_count() + ANSWER_LINES
	return _start(speaker, of_trader.reach_tiles * IslandLayout.TILE)


## How many rows can be chosen: the offers and the gift.
func choice_count() -> int:
	return trader.offers.size() + 1 if trader != null else 0


## The trader's answer on show; "" for none.
func answer_text() -> String:
	return _answer


func show_answer(line: String) -> void:
	_answer = line
	if _open:
		_refresh()


## Asks the host for row `index` (the last row is the gift). Returns whether an ask was sent.
func choose(index: int) -> bool:
	if not _open or trades == null or index < 0 or index >= choice_count():
		return false
	var held := NpcRole.held_item(_body())
	if held == null:
		show_answer(text.line(&"trade_nothing", locale))
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return false
	if _is_same(index, held):
		show_answer(text.line(&"trade_same", locale))
		return false
	trades.send_ask(npc.id, index if index < trader.offers.size() else TradeKeeper.GIFT, held.id)
	return true


func choice_at(row: int) -> int:
	return row - head_rows if row >= head_rows and row < head_rows + choice_count() else -1


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


# a-la-pelota: the trader says yes or no to every ask, and that is what is heard (WorldSounds). With nothing in hand,
# or for the same thing, nobody is asked.
func _is_heard() -> bool:
	var held := NpcRole.held_item(_body())
	return trades != null and held != null and not _is_same(highlighted, held)


# una-cosa-por-otra: whether row `index` gives the very thing held out. A row that is sold out says that first, and a
# plant the party does not know is priced like any other thing: the row would tell them what it is.
func _is_same(index: int, held: ItemData) -> bool:
	if held == null or index < 0 or index >= trader.offers.size() or TradeValues.standard().value_of(held) <= 0 or PlantLooks.hides(held, trades):
		return false
	return TradeRules.is_same(trader.offers[index], held.id) and TradeRules.left(trader.offers[index], trades.sold_of(npc.id, index)) != 0


# The item in hand as the bag names it, for a price of two or more: an unknown plant by its look (lo-de-la-mano).
func _held_name(held: ItemData) -> String:
	return PlantLooks.shown_name(held, trades, locale) if PlantLooks.look_for(held, trades) != null else held.count_name(locale)


func _refresh() -> void:
	if trader == null or trades == null:
		return
	var body := _body()
	var held := NpcRole.held_item(body)
	var unit: int = TradeValues.standard().value_of(held)
	var row: int = 0
	if held != null and unit > 0:
		var hand: String = PlantLooks.shown_name(held, trades, locale)
		_set_row(row, fitted(text.line(&"trade_offering", locale) % [hand, unit], hand, row_width()))
	else:
		_set_row(row, text.line(&"trade_nothing", locale))
	row += 1
	_set_row(row, text.line(&"trade_wary", locale) % npc.get_display_name(locale) if trades.wariness_of(npc.id) > 0.0 else "", true)
	row += 1
	for index: int in trader.offers.size():
		var offer := trader.offers[index]
		var left: int = TradeRules.left(offer, trades.sold_of(npc.id, index))
		var named: String = offer.display_name(locale)
		if left == 0:
			_set_row(row, text.line(&"trade_row_out", locale) % named, true, index == highlighted)
		elif unit <= 0:
			_set_row(row, text.line(&"trade_row_plain", locale) % [named, offer.count], true, index == highlighted)
		elif _is_same(index, held):
			_set_row(row, text.line(&"trade_row_same", locale) % [named, offer.count], true, index == highlighted)
		else:
			var units: int = TradeRules.units_for(trades.price_of(npc.id, index), unit)
			var short: bool = body == null or body.inventory.count_id(held.id) < units
			var said: String = text.line(&"trade_row", locale) % [named, offer.count, units, _held_name(held)] if units > 1 else text.line(&"trade_row_one", locale) % [named, offer.count]
			_set_row(row, fitted(said, _held_name(held), list_px()), short or TradeKeeper.gives_nothing(offer, body), index == highlighted)
		row += 1
	var gift_at: int = trader.offers.size()
	if held != null and unit > 0:
		var hand: String = PlantLooks.shown_name(held, trades, locale)
		_set_row(row, fitted(text.line(&"trade_gift", locale) % hand, hand, list_px()), false, highlighted == gift_at)
	else:
		_set_row(row, text.line(&"trade_gift_none", locale), true, highlighted == gift_at)
	row += 1
	_clear_rows(row)
	# The trader's answer above the keys, at the foot of the window.
	_set_row(FOOT_ROW, text.line(&"trade_foot", locale) % (_move_keys() + [_key(INTERACT_ACTION), _close_key()]))
	var slot: int = body.held_slot if body != null else -1
	if slot != _asked_slot:
		_asked_slot = slot
		_answer = ""
	var answer_rows: PackedStringArray = wrapped(_answer if not _answer.is_empty() else hand_line())
	for index: int in mini(answer_rows.size(), ANSWER_LINES):
		_set_row(least_rows - ANSWER_LINES + index, answer_rows[index])
		_rows[least_rows - ANSWER_LINES + index].self_modulate = ANSWER_COLOR
	_show_slots(body, held, unit)


## lo-que-falta-por-decir: until the trader has answered, how what is held out is changed: the panel opens on
## whatever was in the hand, and nothing said that the strip's own keys still work.
func hand_line() -> String:
	if TouchNames.glass():
		return text.line(&"trade_hand_touch", locale)
	if _device() == InputLabels.Device.GAMEPAD:
		return text.line(&"trade_hand_pad", locale) % [_key(InventoryStrip.PREV_ACTION), _key(InventoryStrip.NEXT_ACTION)]
	return text.line(&"trade_hand", locale)


# con-su-dibujo: what the highlighted row takes and gives, as the strip shows them; a price the player cannot
# pay is dimmed, and a gift gives nothing back. Nor does the same thing (una-cosa-por-otra), which has no price.
func _show_slots(body: PlayerBody, held: ItemData, unit: int) -> void:
	var offer: TradeOfferData = trader.offers[highlighted] if highlighted < trader.offers.size() and not _is_same(highlighted, held) else null
	var units: int = TradeRules.units_for(trades.price_of(npc.id, highlighted), unit) if offer != null and unit > 0 else 1
	_pays.show_picture(PlantLooks.shown_icon(held, trades) if held != null and unit > 0 else null, units)
	_pays.set_dimmed(body != null and held != null and body.inventory.count_id(held.id) < units)
	_arrow.visible = offer != null
	_gets.visible = offer != null
	if offer == null:
		return
	_gets.show_picture(offer.icon if offer.is_favour() else HudText.item_picture(offer.item_id), offer.count)
	_gets.set_dimmed(TradeRules.left(offer, trades.sold_of(npc.id, highlighted)) == 0)


## una-cosa-por-otra: `line` in `room` pixels, with the name `thing` in it cut short when the whole is wider, so that
## what a thing is worth and how many of it stay in sight.
static func fitted(line: String, thing: String, room: float) -> String:
	var over: float = Letra.width_px(line) - room
	return line if over <= 0.0 else line.replace(thing, Letra.cut(thing, Letra.width_px(thing) - over))


## `line` broken at words into rows that end before the slots (la-primera-pagina).
static func wrapped(line: String) -> PackedStringArray:
	return Letra.wrap(line, list_px())
