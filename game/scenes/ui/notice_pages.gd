class_name NoticePages
extends Node
## una-pagina-tras-otra (escape-routes "A found route's hint", inventory-hud "Pages wait their turn"): the
## pages the notice row still has to show, in one line for whoever has several to say: the hint of a way off,
## the fork ahead, what a lookout sees. Each used to keep its own and to write over the other's, so an
## island that has both a way off in sight and a fork ahead lost the first before anybody read it.
## A page is shown once the row is free of any alert, for as long as the row itself counts (nothing in the
## dark). One that another alert covers before it could be read is said once more. A child of its HudNotice,
## last to look at the row in a frame: a warning that stands goes before a hint's next page.
## la-noticia-entre-paginas: so does news (a level gained, what the landing cost the raft). It is short and said once;
## the next page went over it on the frame it came up, and it was dropped before its turn came again.

## Seconds a page shows, at least (page_s).
const PAGE_S: float = 6.0
## Seconds a page has to be on show for a player to have read what matters of it.
const READ_S: float = 3.0
const LOOKS_LAST: int = 10

var row: HudNotice = null

# What waits, in order: the page and who says it.
var _left: Array[Page] = []
var _on_show: Page = null
var _seen_s: float = 0.0


func _init() -> void:
	name = "NoticePages"
	process_priority = LOOKS_LAST


func _process(delta: float) -> void:
	step(delta)


## Says `line` for `by` after what already waits, in as many pages as it takes (RouteWords.pages_of).
func add(line: String, by: StringName) -> void:
	_left.append_array(_pages(line, by))
	step(0.0)


## Says `lines` for `by` now, over what is on show: the answer to what a player just did. What it covers
## unread, and what waited, come after.
func answer(lines: PackedStringArray, by: StringName) -> void:
	var pages: Array[Page] = []
	for line: String in lines:
		pages.append_array(_pages(line, by))
	if pages.is_empty():
		return
	_put_back()
	_left = pages + _left
	_show_next()


## Forgets what `by` still had to say: it no longer holds. What is on show stays its time.
func drop(by: StringName) -> void:
	_left = _left.filter(func(page: Page) -> bool: return page.by != by)
	if _on_show != null and _on_show.by == by:
		_on_show = null


## Forgets everything that waits and takes the page on show off the row: the party has left what it was about.
func clear() -> void:
	_left.clear()
	var said: Page = _on_show
	_on_show = null
	if said != null:
		row.drop_line(said.text)


## la-otra-salida: whether a page is on show or waits.
func busy() -> bool:
	return _on_show != null or not _left.is_empty()


## How many pages wait; of `by` alone when one is named.
func left(by: StringName = &"") -> int:
	return _left.size() if by.is_empty() else _left.filter(func(page: Page) -> bool: return page.by == by).size()


## Whether `text` is the page on show and will be said again if something covers it now.
func will_repeat(text: String) -> bool:
	return _on_show != null and _on_show.text == text and _seen_s < READ_S and not _on_show.repeated


## One frame, after everybody else wrote on the row.
func step(delta: float) -> void:
	if _on_show != null:
		if row.shown_text() == _on_show.text:
			if not row.covered.call():
				_seen_s += delta
			return
		# A refusal went over it: the row keeps it and shows it again.
		if row.waiting_text() == _on_show.text:
			return
		if row.shown_priority() >= HudNotice.Priority.ALERT:
			_put_back()
		_on_show = null
	if not _left.is_empty() and row.shown_priority() < HudNotice.Priority.ALERT and not row.shows_news():
		_show_next()


## dicho-como-es: how long `text` shows: PAGE_S, or as long as the row itself says it takes to read.
static func page_s(text: String) -> float:
	return maxf(PAGE_S, HudNotice.read_s(text))


func _show_next() -> void:
	_on_show = _left.pop_front()
	_seen_s = 0.0
	row.show_line(_on_show.text, page_s(_on_show.text), HudNotice.Priority.ALERT)


# The page on show goes back to the head of the line when nobody has had time to read it, once.
func _put_back() -> void:
	if _on_show != null and will_repeat(_on_show.text):
		_on_show.repeated = true
		_left.push_front(_on_show)
	_on_show = null


static func _pages(line: String, by: StringName) -> Array[Page]:
	var pages: Array[Page] = []
	for text: String in RouteWords.pages_of(line):
		var page := Page.new()
		page.text = text
		page.by = by
		pages.append(page)
	return pages


class Page extends RefCounted:
	var text: String = ""
	var by: StringName = &""
	var repeated: bool = false
