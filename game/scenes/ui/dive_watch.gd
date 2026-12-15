class_name DiveWatch
extends Node
## el-hoyo-azul (island-generation "Diving for the outboard"): the party's counted dives into a hole,
## and the prize they raise, on this peer's notice row as news: "Un tirón más al motor de Chicho
## (1/3)", then "¡Salió el motor! Quedó en el borde del hoyo." A POI may give the lines its own words
## (`hole_dive.<poi id>` and `hole_raised.<poi id>` in the HUD's lines), else the general ones show. It
## follows every hole the session stands (HoleDive.GROUP; the island stands them before it is loaded),
## so a new island's hole is followed as it comes; a count a joiner hears with the join state is no
## news. It writes nothing to the run, and is the same on the host, a client and a solo player.

const LINE_S: float = 3.0

var session: CoopSession = null
var notice: HudNotice = null
var words: HudText = HudText.load_default()
## The line shown last ("" before the first), for tests.
var last_line: String = ""


func _init() -> void:
	name = "DiveWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s holes from now on, writing on `row`.
func bind(run_session: CoopSession, row: HudNotice) -> void:
	session = run_session
	notice = row


## Follows any hole the session stands that it does not follow yet.
func step() -> void:
	if not is_instance_valid(session) or not session.is_inside_tree():
		return
	for node: Node in session.get_tree().get_nodes_in_group(HoleDive.GROUP):
		var dive := node as HoleDive
		if dive == null or not session.is_ancestor_of(dive) or dive.dive_counted.is_connected(_on_dive_counted):
			continue
		dive.dive_counted.connect(_on_dive_counted.bind(dive))
		dive.prize_raised.connect(_on_prize_raised.bind(dive))


## The counted-dive line of `dive` in `locale`, with the count.
func dive_line(dive: HoleDive, count: int, needed: int, locale: String) -> String:
	return _own(&"hole_dive", dive, locale) % [count, needed]


## The raised-prize line of `dive` in `locale`.
func raised_line(dive: HoleDive, locale: String) -> String:
	return _own(&"hole_raised", dive, locale)


func _on_dive_counted(count: int, needed: int, dive: HoleDive) -> void:
	if count >= needed or not is_instance_valid(dive):
		return
	_show(dive_line(dive, count, needed, CoopSession.locale_of(session)))


func _on_prize_raised(_item_id: StringName, dive: HoleDive) -> void:
	if is_instance_valid(dive):
		_show(raised_line(dive, CoopSession.locale_of(session)))


func _show(line: String) -> void:
	last_line = line
	if is_instance_valid(notice):
		notice.show_line(line, LINE_S, HudNotice.Priority.NEWS)


# The POI's own words for `key` (`<key>.<poi id>`), else the general line.
func _own(key: StringName, dive: HoleDive, locale: String) -> String:
	if dive.poi != null:
		var own: String = words.line(StringName("%s.%s" % [key, dive.poi.id]), locale)
		if not own.is_empty():
			return own
	return words.line(key, locale)
