class_name Habla
extends RefCounted
## las-malas-palabras and el-ingles: how this install's own screen speaks. `locale` is the "Idioma"
## setting ("es" or "en"): menus translate through TranslationServer (game/locale/en.po, Spanish
## msgids), and data with `_es`/`_en` fields picks through `field`. `soft` is the "Sin malas palabras"
## setting: every handwritten line and found text that has a clean variant shows it instead. Each
## peer reads its own copy (like HurtCues.reduce_flashes); it is drawing only, never synced, and
## never changes the simulation. The shell sets it from GameSettings at launch and on every change.
##
## mijo-y-mija: `woman` is whether this install's own player is a woman, and `said` is how a text reads for
## her. A text writes both forms of a word in one mark, a man's first: "{mojao|mojá}". What people call the
## player (CALLS) changes by itself, so "mijo" is written "mijo". Every text picked here has been through `said`;
## a script that picks between an `_es` and an `_en` by itself does it with `both`. Marks stay raw in the content, in what is
## sent and in what is saved: each screen reads them for its own player, or for whoever the text is about.

## The languages a player can pick, in the order Ajustes lists them. Spanish first.
const LOCALES: PackedStringArray = ["es", "en"]
## How each language names itself in Ajustes (never translated).
const LOCALE_LABELS: PackedStringArray = ["Idioma: Español", "Language: English"]

## This install's language: "es" (the game's own) or "en".
static var locale: String = "es"
## Clean variants instead of the swearing ones (default off: the Cuban voice swears on purpose).
static var soft: bool = false
## mijo-y-mija: this install's own player is a woman. The shell sets it from the look in the settings and the
## seat, and a run from the player's own body.
static var woman: bool = false

## Both forms of a word, a man's and a woman's. A brace with no bar is somebody else's: {rumbo}, {pista}.
const MARK: String = "\\{([^{}|]*)\\|([^{}|]*)\\}"
## How a name begins that gives up its capital inside a sentence (`inside`).
const ARTICLES: PackedStringArray = ["El ", "La ", "Los ", "Las ", "Un ", "Una ", "Unos ", "Unas ", "The ", "A ", "An "]
## What a man is called, and a woman, in both languages. Only as a call, with a sign or an edge at each side
## ("Agua, socio."): "mi socio duerme" stays. A call to somebody who is not the player says so with a mark,
## "{socio|socio}". "Asere", "mi amor" and "caballero" are for anybody.
const CALLS: Dictionary[String, String] = {
	"socio": "socia", "compadre": "muchacha", "mi hermano": "mi hermana", "hermano": "mi hermana",
	"brother": "sister", "compañero": "compañera", "ciudadano": "ciudadana", "campeón": "campeona", "compay": "comay", "chico": "chica",
}
## "Mijo" is always the one who is being talked to, sign or no sign.
const ALWAYS: Dictionary[String, String] = {"mijo": "mija"}
const CALL_BEFORE: String = "(^|[¡¿,;:.!?…«»\"“(\n—]\\s*(?:[Mm][iy] )?)"
const CALL_AFTER: String = "(?=\\s*(?:[,;:.!?…»\"”)]|$))"
const WORD_BEFORE: String = "(^|[^\\w{|])"
const WORD_AFTER: String = "(?![\\w|}])"

static var _mark: RegEx = null
# Whether a text has any of the words of CALLS and ALWAYS, and each of them, small and with a capital, as [RegEx, what goes in its place].
static var _any_call: RegEx = null
static var _calls: Array[Array] = []


## `normal`, or `clean` when soft speech is on and a clean variant was written.
static func pick(normal: String, clean: String) -> String:
	return said(clean if soft and not clean.is_empty() else normal)


## mijo-y-mija: `text` as it is said to or about a woman (`her`) or a man: what the player is called, and the marks.
static func said(text: String, her: bool = woman) -> String:
	var shown: String = _called(text) if her else text
	if not shown.contains("|"):
		return shown
	if _mark == null:
		_mark = RegEx.create_from_string(MARK)
	return _mark.sub(shown, "$2" if her else "$1", true)


# A call inside a mark has a brace or a bar beside it, so it stays as it is written.
static func _called(text: String) -> String:
	if _any_call == null:
		var words := PackedStringArray()
		for table: Dictionary[String, String] in [CALLS, ALWAYS]:
			var before: String = WORD_BEFORE if table == ALWAYS else CALL_BEFORE
			var after: String = WORD_AFTER if table == ALWAYS else CALL_AFTER
			for word: String in table:
				words.append(word.substr(1))
				for form: Array in [[word, table[word]], [_capital(word), _capital(table[word])]]:
					_calls.append([RegEx.create_from_string(before + form[0] + after), "$1" + form[1]])
		_any_call = RegEx.create_from_string("|".join(words))
	if _any_call.search(text) == null:
		return text
	var shown: String = text
	for call: Array in _calls:
		shown = (call[0] as RegEx).sub(shown, call[1], true)
	return shown


static func _capital(word: String) -> String:
	return word.left(1).to_upper() + word.substr(1)


## mijo-y-mija: the one of `es` and `en` for `in_locale` (Spanish when there is no English), as `said`.
static func both(es: String, en: String, in_locale: String = locale, her: bool = woman) -> String:
	return said(raw(es, en, in_locale), her)


## mijo-y-mija: the same with its marks as they are written, for a text that is kept and read later.
static func raw(es: String, en: String, in_locale: String) -> String:
	return en if in_locale.begins_with("en") and not en.is_empty() else es


## mijo-y-mija: the same from a pair, Spanish and then English; "" with none.
static func of_pair(pair: PackedStringArray, in_locale: String = locale, her: bool = woman) -> String:
	return "" if pair.is_empty() else both(pair[0], pair[1] if pair.size() > 1 else "", in_locale, her)


## mijo-y-mija: the same from two lists, row `at` of `es` and of `en`; "" with no such row.
static func of_lists(es: PackedStringArray, en: PackedStringArray, at: int, in_locale: String = locale, her: bool = woman) -> String:
	return "" if at < 0 or at >= es.size() else both(es[at], en[at] if at < en.size() else "", in_locale, her)


## pa-remendar: a name as it reads inside a sentence: "El cayo del faro" is "el cayo del faro" there, "The
## songbook" is "the songbook". One that begins with no article keeps its capital.
static func inside(called: String) -> String:
	for article: String in ARTICLES:
		if called.begins_with(article):
			return called[0].to_lower() + called.substr(1)
	return called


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


## el-ingles: `text` (a Spanish menu string) in this install's language, through en.po, as `said`; the Spanish
## when the catalog has no entry for it.
static func t(text: String, her: bool = woman) -> String:
	return said(String(TranslationServer.translate(text)), her)


## el-ingles: `source`'s `<base>_en` in English when it is not empty, else its `<base>_es` ("" when
## `source` is null or has neither), as `said`, e.g. field(item, "name").
static func field(source: Object, base: String, her: bool = woman) -> String:
	if source == null:
		return ""
	var spanish: Variant = source.get(base + "_es")
	var english_text: Variant = source.get(base + "_en")
	return both(spanish if spanish is String else "", english_text if english_text is String else "", locale, her)
