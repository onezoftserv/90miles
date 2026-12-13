class_name Habla
extends RefCounted
## las-malas-palabras: how this install's own screen speaks. `soft` is the "Sin malas palabras"
## setting: every handwritten line and found text that has a clean variant shows it instead. Each
## peer reads its own copy (like HurtCues.reduce_flashes); it is drawing only, never synced, and
## never changes the simulation. The shell sets it from GameSettings at launch and on every change.

## Clean variants instead of the swearing ones (default off: the Cuban voice swears on purpose).
static var soft: bool = false


## `normal`, or `clean` when soft speech is on and a clean variant was written.
static func pick(normal: String, clean: String) -> String:
	return clean if soft and not clean.is_empty() else normal
