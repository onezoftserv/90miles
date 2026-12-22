class_name LicencesPage
extends Control
## las-licencias: the licences of everything the game carries that is not ours, word for word. A computer's copy
## has them in files beside the program; a phone's copy is one file with nothing beside it, so they are read
## here, from the credits. A list of licences at the left, and at the right who each one is for and its text.
## The engine says most of it itself; what only a phone's copy carries is OF_THE_PHONE.

signal closed

const TITLE: String = "Licencias"
const SCENE: String = "res://scenes/phone/licences_page.tscn"
const ENGINE: String = "Godot Engine"
const FONTS: String = "res://assets/fonts"
const FONT_ENDING: String = "-OFL.txt"
const APACHE: String = "Apache-2.0"
## The engine's list calls the MIT licence by its older name.
const KNOWN_AS: Dictionary[String, String] = {"Expat": "MIT (Expat)"}
## The code that Godot's Android program is built with, which its own list leaves out: what it is, whose, and
## its licence.
const OF_THE_PHONE: Array[Array] = [
	["AndroidX", "The Android Open Source Project", APACHE],
	["Kotlin, kotlinx.coroutines", "JetBrains s.r.o. and Kotlin Programming Language contributors", APACHE],
	["libc++ (LLVM exception)", "LLVM Project contributors", APACHE],
]

# Each row of the list and its text, top to bottom.
var _rows: Array[PackedStringArray] = []

@onready var list: VBoxContainer = %List
@onready var text: Label = %Text
@onready var back_button: Button = %Back


## Opens it over `screen`, whose `panel` is out of sight meanwhile.
static func over(screen: Control, panel: Control, from: Button) -> LicencesPage:
	var page := (load(SCENE) as PackedScene).instantiate() as LicencesPage
	screen.add_child(page)
	panel.hide()
	page.closed.connect(func() -> void:
		panel.show()
		page.queue_free()
		from.grab_focus())
	return page


func _ready() -> void:
	_rows = everything()
	var one := ButtonGroup.new()
	for index: int in _rows.size():
		var row := Button.new()
		row.text = _rows[index][0]
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# The one that is read stays pressed.
		row.toggle_mode = true
		row.button_group = one
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# The names are the licences' own in every language.
		row.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		row.pressed.connect(show_row.bind(index))
		row.focus_entered.connect(show_row.bind(index))
		list.add_child(row)
	back_button.pressed.connect(closed.emit)
	show_row(0)
	back_button.grab_focus()


func rows() -> Array[Button]:
	var found: Array[Button] = []
	found.assign(list.get_children())
	return found


func show_row(index: int) -> void:
	rows()[index].button_pressed = true
	if text.text == _rows[index][1]:
		return
	text.text = _rows[index][1]
	var above := text.get_parent() as ScrollContainer
	if above != null:
		above.scroll_vertical = 0


## Every licence the copy carries: its name, and whose things it is for with its text.
static func everything() -> Array[PackedStringArray]:
	var found: Array[PackedStringArray] = [PackedStringArray([ENGINE, CreditsScreen.unwrapped(Engine.get_license_text())])]
	for file: String in DirAccess.get_files_at(FONTS):
		if file.ends_with(FONT_ENDING):
			found.append(PackedStringArray([file.trim_suffix(FONT_ENDING), CreditsScreen.unwrapped(FileAccess.get_file_as_string(FONTS.path_join(file)))]))
	var whose: Dictionary[String, PackedStringArray] = _whose()
	var texts: Dictionary = Engine.get_license_info()
	for licence: String in texts:
		var said := PackedStringArray()
		if whose.has(licence):
			said.append("\n".join(whose[licence]))
		said.append(CreditsScreen.unwrapped(texts[licence]))
		found.append(PackedStringArray([KNOWN_AS.get(licence, licence), "\n\n".join(said)]))
	return found


# What each licence is for, one line a thing. Some have two, or a choice of two, and are under both.
static func _whose() -> Dictionary[String, PackedStringArray]:
	var found: Dictionary[String, PackedStringArray] = {}
	for part: Dictionary in Engine.get_copyright_info():
		for piece: Dictionary in part["parts"]:
			for licence: String in String(piece["license"]).replace(" or ", " and ").split(" and "):
				_add(found, licence, part["name"], ", ".join(PackedStringArray(piece["copyright"])))
	for one: Array in OF_THE_PHONE:
		_add(found, one[2], one[0], one[1])
	return found


static func _add(to: Dictionary[String, PackedStringArray], licence: String, thing: String, owners: String) -> void:
	var lines: PackedStringArray = to.get(licence, PackedStringArray())
	lines.append("%s © %s" % [thing, owners])
	to[licence] = lines


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		closed.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
