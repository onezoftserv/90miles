class_name ArtCredits
extends Resource
## The game's credits data (design.md D10): every pack, palette, recording and font whose files the game
## ships, and the engine, in res://assets/art/credits.tres. CREDITS.md and License.txt do not ship in an exported
## build, so this is what the credits screen shows.
## Callers load STANDARD_PATH themselves: a static loader typed with this class, beside the
## Array[ArtCredit] export, made the smoke run leak scripts at exit (design.md K26).

const STANDARD_PATH: String = "res://assets/art/credits.tres"

## What a player should know of the game itself (las-cuentas-claras): whose it is, that AI helped make it and that
## it is fiction. The screen shows it above the packs.
@export_multiline var about_es: String = ""
@export_multiline var about_en: String = ""
@export var entries: Array[ArtCredit] = []


## The entries grouped as the credits screen lists them (ArtCredit.Group's order: the CC BY packs,
## the courtesy lines, the fonts, the engine), keeping the file's order within a group.
func in_screen_order() -> Array[ArtCredit]:
	var ordered: Array[ArtCredit] = []
	for group: int in ArtCredit.Group.values():
		for entry: ArtCredit in entries:
			if entry.group() == group:
				ordered.append(entry)
	return ordered


## The credits as a plain text in both languages, for the copy handed to players (tools/build/credits_text.gd): each
## entry with its author, its licence and the licence's address, its page and whether its files were changed.
func as_text() -> String:
	var lines: PackedStringArray = ["90 MILLAS: CRÉDITOS / CREDITS", "", about_es, "", about_en]
	for entry: ArtCredit in in_screen_order():
		var licence: String = entry.licence if entry.licence_url.is_empty() else "%s, %s" % [entry.licence, entry.licence_url]
		var changed: String = "sí, por 90 Millas / yes, by 90 Millas" if entry.modified else "no"
		lines.append_array([
			"",
			entry.pack if entry.version.is_empty() else "%s (%s)" % [entry.pack, entry.version],
			"    Autor / Author: %s" % entry.author,
			"    Licencia / License: %s" % licence,
			"    Página / Page: %s" % entry.source,
			"    Modificado / Modified: %s" % changed,
		])
	return "\n".join(lines) + "\n"
