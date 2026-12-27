class_name ScreenRecorder
extends RefCounted
## de-corrido, a-dos-pantallas: every text a screen shows, written down in the order it shows, with whoever says it.
## `look` reads the whole tree once; whoever holds it calls it every frame. Numbers of the bars, the clock and the bag
## are left out. `write` makes one row a text: island (0 at sea and on the screens between), seconds of the run,
## seconds it stayed, where, who, text.

## Boxes whose texts are numbers or keys, by a piece of their path.
const LEFT_OUT: PackedStringArray = ["/Bars/", "Clock/Left", "/Weight", "JourneyRow", "CardHint", "/Prompt", "TeammateBlock", "/Floats/", "CraftList", "NameTag", "/Strip/ItemLine", "Clock/Words/Day", "PauseMenu", "SiteArrow", "SignNote/Close", "/Integrity", "TitleScreen/", "/Buttons/", "LoadWait", "/Name", "LengthTotal"]
## A text that comes back in the same place this soon is the same text still (a notice cut by an order).
const SAME_S: float = 6.0
const SEEN_ALPHA: float = 0.2

var rows: Array[Dictionary] = []
## The run's seconds, the seconds a text has stayed by, and the island (0 off any), asked at each look.
var clock: Callable = func() -> float: return 0.0
var stay_clock: Callable = Callable()
var island: Callable = func() -> int: return 0

# Path of a label -> the row it is on now.
var _on: Dictionary[String, Dictionary] = {}
# What was shouted lately, as words alone -> whoever shouted it.
var _shouted: Dictionary[String, String] = {}
var _heard_session: CoopSession = null


## A run begins: what is on show now counts as new.
func start_again() -> void:
	rows = []
	_on = {}
	_shouted = {}


## Whose calls are heard, to know who a call window quotes.
func listen(session: CoopSession) -> void:
	if session == null or session == _heard_session:
		return
	_heard_session = session
	session.call_shown.connect(_on_shout)


func look(root: Node) -> void:
	var now: Dictionary[String, bool] = {}
	_look(root, 1.0, now)
	for path: String in _on.keys():
		if not now.has(path):
			_on.erase(path)


## Writes the rows down and returns how many, or -1 when the file cannot be made.
func write(path: String) -> int:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("ScreenRecorder: cannot write %s" % path)
		return -1
	for row: Dictionary in rows:
		file.store_line("%d\t%.1f\t%.1f\t%s\t%s\t%s" % [row["island"], row["at"], row["stays"], row["place"], row["who"], String(row["text"]).replace("\n", " / ").replace("\t", " ")])
	file.close()
	return rows.size()


func _stay_s() -> float:
	return stay_clock.call() if stay_clock.is_valid() else clock.call()


func _look(from: Node, alpha: float, now: Dictionary[String, bool]) -> void:
	if from is CanvasItem:
		if not (from as CanvasItem).visible:
			return
		alpha *= (from as CanvasItem).modulate.a
		if alpha < SEEN_ALPHA:
			return
	if from is CanvasLayer and not (from as CanvasLayer).visible:
		return
	var text: String = LanguageWatch.shown_text(from)
	if not text.strip_edges().is_empty():
		_keep(from, text, now)
	for child: Node in from.get_children(true):
		_look(child, alpha, now)


func _keep(from: Node, text: String, now: Dictionary[String, bool]) -> void:
	var path: String = String(from.get_path())
	for part: String in LEFT_OUT:
		if path.contains(part):
			return
	var who: String = ""
	var card: Node = from.get_parent()
	if card is NpcTalkPanel or card is ScenePanel:
		# The card's name and key are no texts of their own.
		if text != String(card.call(&"shown_text")):
			return
		who = card.call(&"shown_name")
	now[path] = true
	var plain: String = without_numbers(text)
	var row: Dictionary = _on.get(path, {})
	if not row.is_empty() and row["plain"] == plain:
		row["stays"] = _stay_s() - float(row["stay_from"])
		return
	var at: float = clock.call()
	var place: String = "/".join(path.split("/").slice(-3))
	for i: int in range(rows.size() - 1, maxi(rows.size() - 12, -1), -1):
		if rows[i]["place"] == place and rows[i]["plain"] == plain and at - float(rows[i]["at"]) - float(rows[i]["stays"]) < SAME_S:
			_on[path] = rows[i]
			return
	if who.is_empty():
		who = _who_says(from, text)
	row = {"at": at, "stay_from": _stay_s(), "stays": 0.0, "place": place, "text": text, "plain": plain, "island": island.call(), "who": who}
	_on[path] = row
	rows.append(row)


# Whose words a bubble or a call window shows, when it can be told.
func _who_says(from: Node, text: String) -> String:
	if String(from.get_path()).contains("CallWindows"):
		return _shouted.get(_words(text), "")
	var at: Node = from
	while at != null:
		if at is SpeechBubble:
			return String(at.get_parent().name)
		at = at.get_parent()
	return ""


func _on_shout(by: Node2D, text: String) -> void:
	if is_instance_valid(by):
		_shouted[_words(text)] = String(by.name)


static func _words(text: String) -> String:
	return " ".join(text.replace("\n", " ").split(" ", false))


static func without_numbers(text: String) -> String:
	var kept: String = ""
	for i: int in text.length():
		var letter: String = text[i]
		if not (letter >= "0" and letter <= "9"):
			kept += letter
	return kept
