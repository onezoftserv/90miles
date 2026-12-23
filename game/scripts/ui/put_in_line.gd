class_name PutInLine
extends RefCounted
## primero-el-remiendo (inventory-hud "What a press put in is said"): what a press just put in a build site or a
## raft's job, as the notice row says it to the player who pressed: "Pusiste: Madera de la costa x4, Cámara x1,
## Soga x3", in the words of the site's own "Falta:" lines. Too long for one row, it takes the short names the
## objective row counts with, and then says how many more kinds went in ("y 2 más").

const COMMA: String = ", "


## The line for `units` (item id -> how many went in), at most `width` pixels at the letters' size of now;
## "" with nothing in it.
static func text(units: Dictionary[StringName, int], words: HudText, locale: String, width: float = HudNotice.TEXT_PX) -> String:
	if units.is_empty():
		return ""
	var whole: String = _line(_parts(units, words, locale, false), 0, words, locale)
	if Letra.width_px(whole) <= width:
		return whole
	var short: PackedStringArray = _parts(units, words, locale, true)
	var line: String = _line(short, 0, words, locale)
	var left: int = 0
	while Letra.width_px(line) > width and short.size() > 1:
		short.remove_at(short.size() - 1)
		left += 1
		line = _line(short, left, words, locale)
	return Letra.cut(line, width)


static func _parts(units: Dictionary[StringName, int], words: HudText, locale: String, short: bool) -> PackedStringArray:
	var parts := PackedStringArray()
	for id: StringName in units:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null:
			parts.append(words.line(&"count", locale) % [item.count_name(locale) if short else item.get_display_name(locale), units[id]])
	return parts


static func _line(parts: PackedStringArray, left: int, words: HudText, locale: String) -> String:
	var said: String = COMMA.join(parts)
	if left > 0:
		said = "%s %s" % [said, words.line(&"put_in_more", locale) % left]
	return words.line(&"put_in", locale) % said
