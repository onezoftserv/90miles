class_name TradePanel
extends HudHoldPanel
## The trade panel (trade, npcs-dialogue "The trade panel"): opens on the HUD of the player whose
## talk with a trader ran to its last line. It shows what they hold out and what a unit of it is
## worth, a line when the trader is wary, one row per offer priced in units of the held item (a
## row they cannot pay or that is sold out is dimmed), a last row that gives one unit as a gift,
## the trader's short answer to the last ask, and the keys. Up and down move the highlight,
## interact asks the host for the highlighted row, pause leaves. The strip's own keys still change
## the item in hand while it is open, and the prices follow. Nothing here changes the game.

const ANSWER_LINES: int = 2

var trades: TradeKeeper = null
var npc: NpcData = null
var trader: TraderData = null
var highlighted: int = 0
var _answer: String = ""


func _init() -> void:
	super()
	name = "TradePanel"


## Opens the panel for `of_npc`, who stands at `speaker`.
func show_for(of_npc: NpcData, of_trader: TraderData, speaker: Node2D) -> bool:
	if of_npc == null or of_trader == null or of_trader.offers.is_empty():
		return false
	npc = of_npc
	trader = of_trader
	highlighted = 0
	_answer = ""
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
		return false
	trades.send_ask(npc.id, index if index < trader.offers.size() else TradeKeeper.GIFT, held.id)
	return true


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


# The item in hand as the bag names it: an unknown plant by its look (lo-de-la-mano).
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
		_set_row(row, text.line(&"trade_offering", locale) % [PlantLooks.shown_name(held, trades, locale), unit])
	else:
		_set_row(row, text.line(&"trade_nothing", locale))
	row += 1
	if trades.wariness_of(npc.id) > 0.0:
		_set_row(row, text.line(&"trade_wary", locale) % npc.get_display_name(locale))
		row += 1
	for index: int in trader.offers.size():
		var offer := trader.offers[index]
		var left: int = TradeRules.left(offer, trades.sold_of(npc.id, index))
		var named: String = offer.display_name(locale)
		if left == 0:
			_set_row(row, text.line(&"trade_row_out", locale) % named, true, index == highlighted)
		elif unit <= 0:
			_set_row(row, text.line(&"trade_row_plain", locale) % [named, offer.count], true, index == highlighted)
		else:
			var units: int = TradeRules.units_for(trades.price_of(npc.id, index), unit)
			var short: bool = body == null or body.inventory.count_id(held.id) < units
			_set_row(row, text.line(&"trade_row", locale) % [named, offer.count, units, _held_name(held)], short, index == highlighted)
		row += 1
	var gift_at: int = trader.offers.size()
	if held != null and unit > 0:
		_set_row(row, text.line(&"trade_gift", locale) % _held_name(held), false, highlighted == gift_at)
	else:
		_set_row(row, text.line(&"trade_gift_none", locale), true, highlighted == gift_at)
	row += 1
	_clear_rows(row)
	# The trader's answer above the keys, at the foot of the window.
	var foot: int = PANEL_LINES - 1
	_set_row(foot, text.line(&"trade_foot", locale) % [_key(INTERACT_ACTION), _key(PAUSE_ACTION)])
	var answer_rows: PackedStringArray = wrapped(_answer)
	for index: int in mini(answer_rows.size(), ANSWER_LINES):
		_set_row(foot - ANSWER_LINES + index, answer_rows[index])


## `line` broken at words into rows of the window's width.
static func wrapped(line: String) -> PackedStringArray:
	var rows: PackedStringArray = []
	var current: String = ""
	for word: String in line.split(" ", false):
		if current.is_empty():
			current = word
		elif current.length() + 1 + word.length() <= ROW_MAX_CHARS:
			current += " " + word
		else:
			rows.append(current)
			current = word
	if not current.is_empty():
		rows.append(current)
	return rows
