class_name Habla
extends RefCounted
## las-malas-palabras and el-ingles: how this install's own screen speaks. `locale` is the "Idioma"
## setting ("es" or "en"): menus translate through TranslationServer (game/locale/en.po, Spanish
## msgids), and data with `_es`/`_en` fields picks through `field`. `soft` is the "Sin malas palabras"
## setting: every handwritten line and found text that has a clean variant shows it instead. Each
## peer reads its own copy (like HurtCues.reduce_flashes); it is drawing only, never synced, and
## never changes the simulation. The shell sets it from GameSettings at launch and on every change.

## The languages a player can pick, in the order Ajustes lists them. Spanish first.
const LOCALES: PackedStringArray = ["es", "en"]
## How each language names itself in Ajustes (never translated).
const LOCALE_LABELS: PackedStringArray = ["Idioma: Español", "Language: English"]

## This install's language: "es" (the game's own) or "en".
static var locale: String = "es"
## Clean variants instead of the swearing ones (default off: the Cuban voice swears on purpose).
static var soft: bool = false


## `normal`, or `clean` when soft speech is on and a clean variant was written.
static func pick(normal: String, clean: String) -> String:
	return clean if soft and not clean.is_empty() else normal


## The text of `pair`, Spanish and English, in `in_locale`: English when that is asked and the text exists, else
## Spanish; "" when there is none.
static func of(pair: PackedStringArray, in_locale: String) -> String:
	if in_locale.begins_with("en") and pair.size() > 1 and not pair[1].is_empty():
		return pair[1]
	return pair[0] if pair.size() > 0 else ""


## el-ingles: whether `raw` is a language Ajustes offers.
static func is_locale(raw: String) -> bool:
	return LOCALES.has(raw)


## el-ingles: sets this install's language and the menus' translation.
static func set_locale(value: String) -> void:
	locale = value if is_locale(value) else "es"
	TranslationServer.set_locale(locale)


## el-ingles: whether this install reads English.
static func english() -> bool:
	return locale == "en"


## el-ingles: `text` (a Spanish menu string) in this install's language, through en.po; unchanged
## when the catalog has no entry for it.
static func t(text: String) -> String:
	return String(TranslationServer.translate(text))


## el-ingles: `source`'s `<base>_en` in English when it is not empty, else its `<base>_es` ("" when
## `source` is null or has neither), e.g. field(item, "name").
static func field(source: Object, base: String) -> String:
	if source == null:
		return ""
	var spanish: Variant = source.get(base + "_es")
	if english():
		var english_text: Variant = source.get(base + "_en")
		if english_text is String and not (english_text as String).is_empty():
			return english_text
	return spanish if spanish is String else ""
