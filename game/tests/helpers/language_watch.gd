class_name LanguageWatch
extends Node
## cada-cual-en-su-idioma: watches one program's screen and names every text shown in the other
## language. It knows the game's own words: every `_es`/`_en` pair of every resource, the pairs of the
## HUD's tables and the menu catalog (locale/en.po). A shown line that is one of the other language's
## texts, and not one of this language's, is a wrong line. Lines it does not know are only kept.

const LOOK_EVERY_FRAMES: int = 6
const RESOURCE_ROOT: String = "res://resources"
const CATALOG_PATH: String = "res://locale/en.po"
## A template with fewer letters than this around its values matches too much to say anything.
const LEAST_LETTERS: int = 6

## The language this screen should be in, "es" or "en".
var locale: String = "es"
## Every distinct text seen on the screen, with where it was first drawn.
var seen: Dictionary[String, String] = {}
## The wrong lines: the text, with where it was first drawn.
var wrong: Dictionary[String, String] = {}
var _known: Dictionary[String, Dictionary] = {"es": {}, "en": {}}
var _shapes: Dictionary[String, Array] = {"es": [], "en": []}
var _frame: int = 0


## A watch for a screen in `for_locale`, its words read.
static func made(for_locale: String) -> LanguageWatch:
	var watch := LanguageWatch.new()
	watch.name = "LanguageWatch"
	watch.locale = for_locale
	watch.process_mode = Node.PROCESS_MODE_ALWAYS
	watch._read_folder(RESOURCE_ROOT)
	watch._read_catalog()
	return watch


func _process(_delta: float) -> void:
	_frame += 1
	if _frame % LOOK_EVERY_FRAMES == 0 and is_inside_tree():
		look(get_tree().root)


## Reads every text drawn under `from`.
func look(from: Node) -> void:
	if from is CanvasItem and not (from as CanvasItem).visible:
		return
	var text: String = shown_text(from)
	if not text.is_empty() and not seen.has(text):
		seen[text] = String(from.get_path()) if from.is_inside_tree() else String(from.name)
		for row: String in text.split("\n", false):
			if is_wrong(row.strip_edges()):
				wrong[row.strip_edges()] = seen[text]
	for child: Node in from.get_children(true):
		look(child)


## What `node` draws as text on this install: a label's or a button's words, translated as drawn.
static func shown_text(node: Node) -> String:
	if node is Label:
		return node.atr((node as Label).text)
	if node is RichTextLabel:
		return (node as RichTextLabel).get_parsed_text()
	if node is Button:
		return node.atr((node as Button).text)
	return ""


## Whether `text` is one of the other language's texts and none of this one's.
func is_wrong(text: String) -> bool:
	return not text.is_empty() and _is_known(text, "en" if locale == "es" else "es") and not _is_known(text, locale)


## Adds a text pair the watch should know. A pair that reads the same in both says nothing.
func know(spanish: String, english: String) -> void:
	if spanish.strip_edges() == english.strip_edges():
		return
	_know_one(spanish, "es")
	_know_one(english, "en")


func _know_one(text: String, language: String) -> void:
	for row: String in text.split("\n", false):
		var line: String = row.strip_edges()
		if line.is_empty():
			continue
		if not line.contains("%"):
			_known[language][line] = true
		elif _letters(line) >= LEAST_LETTERS:
			_shapes[language].append(_shape(line))


func _is_known(text: String, language: String) -> bool:
	if _known[language].has(text):
		return true
	for shape: RegEx in _shapes[language]:
		if shape.search(text) != null:
			return true
	return false


# How many letters a template has of its own.
static func _letters(template: String) -> int:
	var bare: String = RegEx.create_from_string("%[+0-9.*]*[a-z%]").sub(template, "", true)
	return RegEx.create_from_string("\\p{L}").search_all(bare).size()


# A template as a pattern: its values stand for any text.
static func _shape(template: String) -> RegEx:
	var escaped: String = RegEx.create_from_string("([\\\\.^$|()\\[\\]{}*+?])").sub(template, "\\$1", true)
	return RegEx.create_from_string("^" + RegEx.create_from_string("%(?:\\\\[+*.]|[0-9])*[a-z]").sub(escaped, ".+", true).replace("%%", "%") + "$")


func _read_folder(folder: String) -> void:
	for file: String in DirAccess.get_files_at(folder):
		if file.trim_suffix(".remap").ends_with(".tres"):
			_read_resource(load(folder.path_join(file.trim_suffix(".remap"))) as Resource, {})
	for sub: String in DirAccess.get_directories_at(folder):
		_read_folder(folder.path_join(sub))


func _read_resource(source: Resource, done: Dictionary) -> void:
	if source == null or done.has(source):
		return
	done[source] = true
	for property: Dictionary in source.get_property_list():
		if (int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var named: String = property["name"]
		var value: Variant = source.get(named)
		if named.ends_with("_es") or named.ends_with("_es_soft"):
			_read_pair(value, source.get(named.replace("_es", "_en")))
		else:
			_read_value(value, done, source is HudText)


func _read_pair(spanish: Variant, english: Variant) -> void:
	if spanish is String and english is String:
		know(spanish, english)
	elif (spanish is Array and english is Array) or (spanish is PackedStringArray and english is PackedStringArray):
		for index: int in mini(spanish.size(), english.size()):
			_read_pair(spanish[index], english[index])
	elif spanish is Dictionary and english is Dictionary:
		for key: Variant in spanish:
			_read_pair(spanish[key], (english as Dictionary).get(key))


func _read_value(value: Variant, done: Dictionary, pairs: bool) -> void:
	if value is Resource:
		_read_resource(value, done)
	elif value is PackedStringArray and pairs and (value as PackedStringArray).size() >= 2:
		know(value[0], value[1])
	elif value is Array:
		for item: Variant in value:
			_read_value(item, done, pairs)
	elif value is Dictionary:
		for key: Variant in value:
			_read_value(value[key], done, pairs)


func _read_catalog() -> void:
	var catalog := load(CATALOG_PATH) as Translation
	if catalog == null:
		return
	for message: String in catalog.get_message_list():
		know(message, catalog.get_message(message))
