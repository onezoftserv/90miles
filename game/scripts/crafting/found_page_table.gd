class_name FoundPageTable
extends Resource
## The found texts a run lays out (recetas-de-oficio "A found page"), in
## game/resources/found_pages.tres. Loaded when asked for, never preloaded or kept in a static.

const STANDARD_PATH: String = "res://resources/found_pages.tres"

@export var pages: Array[FoundPage] = []

static var _standard: FoundPageTable = null


## The game's table.
static func standard() -> FoundPageTable:
	if _standard == null:
		_standard = load(STANDARD_PATH) as FoundPageTable
	return _standard
