class_name CreditsScreen
extends Control
## art-pass "Credits screen" (design.md D10, K20): what the game says of itself (whose it is, that AI helped and
## that it is fiction: las-cuentas-claras), then every entry of the credits data in the shown language, the
## CC BY packs first, each with its licence's address as plain text (CREDITS.md and License.txt do
## not ship in an exported build), then the courtesy lines (the CC0 packs and recordings and the palette), the
## OFL fonts and the engine with its licence, in a list that scrolls. It reads only the credits data and needs no network; the
## shell decides where "Volver" and Esc go.

signal back_requested

## Marks an entry whose files were changed (recoloured, cut, edited).
const MODIFIED_MARK: String = " (modificado)"
## The second line of a CC BY entry: the licence's address, CC BY 4.0 §3(a)(1).
const LICENCE_LINE: String = "Licencia: %s"
## The CC BY group's heading, with the licence's address once under it (menu-clarity design D9).
const ATTRIBUTION_HEADING: String = "Con licencia CC BY 4.0"
## Under the list while more of it lies below.
const MORE_BELOW: String = "▼ Más abajo"
## How far one press of up or down moves the list.
const SCROLL_STEP_PX: int = 24

var credits: ArtCredits

@onready var scroll: ScrollContainer = %Scroll
@onready var back_button: Button = %Back
@onready var more: Label = %More
## The game's own lines, above every pack.
@onready var about: Label = %About
## Godot's licence, word for word: whoever hands out a game made with it must carry it.
@onready var engine_licence: Label = %EngineLicence
@onready var _list: VBoxContainer = %List
## One list per ArtCredit.Group, in the screen's order, each under its heading.
@onready var _groups: Array[VBoxContainer] = [%Attribution as VBoxContainer, %Courtesy as VBoxContainer, %Fonts as VBoxContainer, %Engine as VBoxContainer]
@onready var _headings: Array[Label] = [%AttributionHeading as Label, %CourtesyHeading as Label, %FontsHeading as Label, %EngineHeading as Label]


## The text the screen shows for `entry`: its line in the shown language, marked when modified. A CC BY pack's
## licence address is given once, under its group's heading (menu-clarity design D9).
static func entry_text(entry: ArtCredit) -> String:
	var text: String = Habla.field(entry, "line")
	if entry.modified:
		text += Habla.t(MODIFIED_MARK)
	return text


## `text` with the line breaks inside a paragraph as spaces: a licence is broken for a terminal, not for this list.
static func unwrapped(text: String) -> String:
	var paragraphs: PackedStringArray = []
	for paragraph: String in text.strip_edges().split("\n\n"):
		paragraphs.append(paragraph.replace("\n", " "))
	return "\n\n".join(paragraphs)


func _ready() -> void:
	back_button.pressed.connect(back_requested.emit)
	more.text = MORE_BELOW
	scroll.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: _show_more())
	_list.resized.connect(_show_more)
	scroll.resized.connect(_show_more)
	# Not while a page covers the list.
	ReadOn.hold(scroll, scroll.is_visible_in_tree)
	back_button.grab_focus()


## Lists `shown`'s entries in screen order (ArtCredits.in_screen_order), each group under its
## heading; a group with no entry hides its heading.
func show_credits(shown: ArtCredits) -> void:
	credits = shown
	for group: VBoxContainer in _groups:
		for old: Node in group.get_children():
			group.remove_child(old)
			old.queue_free()
	for entry: ArtCredit in shown.in_screen_order():
		_groups[entry.group()].add_child(_entry_label(entry))
	for i: int in _groups.size():
		_headings[i].visible = _groups[i].get_child_count() > 0
		_groups[i].visible = _headings[i].visible
	about.text = Habla.field(shown, "about")
	about.visible = not about.text.is_empty()
	engine_licence.text = unwrapped(Engine.get_license_text())
	engine_licence.visible = _headings[ArtCredit.Group.ENGINE].visible
	_headings[0].text = ATTRIBUTION_HEADING
	for entry: ArtCredit in shown.in_screen_order():
		if entry.attribution_required and not entry.licence_url.is_empty():
			_headings[0].text = "%s\n%s" % [Habla.t(ATTRIBUTION_HEADING), entry.licence_url]
			break
	_show_more.call_deferred()


## Whether more of the list lies below the view. The row the cue itself takes counts as view, so the cue never
## shows for a list that only it keeps from fitting.
func more_below() -> bool:
	var view: float = scroll.size.y
	if more.visible:
		view += more.size.y + float((more.get_parent() as Control).get_theme_constant(&"separation"))
	return float(scroll.scroll_vertical) + view < _list.size.y - 1.0


func _show_more() -> void:
	if is_node_ready():
		more.visible = more_below()


## The entry labels, top to bottom.
func entry_labels() -> Array[Label]:
	var found: Array[Label] = []
	for group: VBoxContainer in _groups:
		for child: Node in group.get_children():
			var label := child as Label
			if label != null:
				found.append(label)
	return found


## Every line the list shows, headings included, top to bottom.
func list_texts() -> Array[String]:
	var texts: Array[String] = []
	if about.visible:
		texts.append(about.text)
	for i: int in _groups.size():
		if _headings[i].visible:
			texts.append(_headings[i].text)
		for child: Node in _groups[i].get_children():
			texts.append((child as Label).text)
	if engine_licence.visible:
		texts.append(engine_licence.text)
	return texts


## The entries' texts, top to bottom.
func entry_texts() -> Array[String]:
	var texts: Array[String] = []
	for label: Label in entry_labels():
		texts.append(label.text)
	return texts


## The whole list's height, which the view scrolls through when it is taller.
func list_height() -> float:
	return _list.size.y


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
	elif ReadOn.takes(event) and scroll.is_visible_in_tree():
		scroll.scroll_vertical += ReadOn.way_of(event) * SCROLL_STEP_PX
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _entry_label(entry: ArtCredit) -> Label:
	var label := Label.new()
	label.theme_type_variation = &"CreditsLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = entry_text(entry)
	return label
