class_name IdentifyWatch
extends Node
## fruta-roja (crafting-inventory "What names a plant"): the notice row says each plant the party
## names, once, on every peer: "Fruta roja: ¡era noni!" at NEWS priority. Plants a profile brought at
## the start are not said. It reads the session's IdentifyKeeper and writes nothing to the run, so it
## is the same on the host, a client and a solo player.

const LINE_S: float = 3.0

var session: CoopSession = null
var notice: HudNotice = null
var text: HudText = HudText.load_default()
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _keeper: IdentifyKeeper = null


func _init() -> void:
	name = "IdentifyWatch"


## Follows `run_session`'s keeper from now on, writing on `row`.
func bind(run_session: CoopSession, row: HudNotice) -> void:
	session = run_session
	notice = row
	if _keeper != null and is_instance_valid(_keeper) and _keeper.identified.is_connected(_on_identified):
		_keeper.identified.disconnect(_on_identified)
	_keeper = IdentifyKeeper.of(run_session)
	if _keeper != null:
		_keeper.identified.connect(_on_identified)


## The line for plant `item_id` named under `look` in `locale`: "Fruta roja: ¡era noni!".
static func line_for(item: ItemData, look: PlantLook, words: HudText, locale: String = Habla.locale) -> String:
	if item == null or look == null or words == null:
		return ""
	var named: String = item.get_display_name(locale)
	if not named.is_empty():
		named = named.left(1).to_lower() + named.substr(1)
	return words.line(&"plant_named", locale) % [look.get_display_name(locale), named]


func _on_identified(item_id: StringName, said: bool) -> void:
	if not said or screen_shown or notice == null or not is_instance_valid(notice) or _keeper == null:
		return
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	var line: String = line_for(item, _keeper.look_of(item_id), text, CoopSession.locale_of(session))
	if line.is_empty():
		return
	last_line = line
	notice.show_line(line, LINE_S, HudNotice.Priority.NEWS)
