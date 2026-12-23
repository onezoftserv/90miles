class_name RunPrize
extends RefCounted
## el-premio-en-la-mano: one thing a run won for this install, as the run summary shows it: its picture,
## its name and what it is good for. Made at the run's end, on each peer from its own profile. Works the
## same with exactly one player offline.

enum Kind { ENDING, OFICIO, KEEPSAKE, LOOK, PLANTS, RECIPE, SIGHTS, PEOPLE, LANDED_AS }

const ENDING: String = "Final nuevo: %s."
const ENDINGS_READ: String = "Llevas %d de %d. La estampa quedó en Recuerdos."
const OFICIO: String = "Oficio nuevo: %s."
const OFICIO_WHERE: String = "El más duro de to's, pa'l que ya cruzó una vez. Escógelo en Tu oficio."
const KEEPSAKE: String = "Recuerdo nuevo: %s."
const KEEPSAKE_COMES: String = "Ya va en tu bulto."
const KEEPSAKE_WAITS: String = "Escógelo en Recuerdos."
const LOOK: String = "Pa' tu pinta: %s."
const LOOK_WHERE: String = "Pruébatela en Tu pinta."
const PLANTS: String = "Ya conoces: %s."
const PLANTS_KEPT: String = "La próxima vez no hay quien te haga el cuento."
const RECIPE: String = "Aprendiste a hacer: %s."
const RECIPE_KEPT: String = "Eso no se olvida ni con ron."
const SIGHTS: String = "Primera vez en: %s."
const SIGHTS_KEPT: String = "Y todavía queda mar por ver."
const PEOPLE: String = "Gente nueva: %s."
const PEOPLE_KEPT: String = "Se van a acordar de ti, pa' bien o pa' mal."
## antes-de-zarpar: the first landing with an oficio.
const LANDED_AS: String = "Primera llegada de %s."
## cada-oficio-cumple: the same for a player who had died before the party landed.
const LANDED_AS_WITHOUT: String = "Primer viaje de %s que llega."
const LANDED_LEFT: String = "Te quedan %d oficios por pasar al otro lado."
const LANDED_LEFT_ONE: String = "Te queda un solo oficio por pasar al otro lado."
const LANDED_LEFT_NONE: String = "Ya pasaste con to's. ¿Y ahora qué vas a inventar?"
## The head of a look, on its sheet's first frame.
const HEAD: Rect2 = Rect2(8.0, 2.0, 16.0, 16.0)

var kind: Kind = Kind.KEEPSAKE
var id: StringName = &""
## The thing's own name, or the names of several ("noni, hicaco").
var thing: String = ""
## What it is good for.
var use: String = ""
var icon: Texture2D = null
## cada-oficio-cumple: of a landing this peer's player did not live to see.
var without: bool = false


## "Recuerdo nuevo: Nudo del pescador."
func title() -> String:
	var line: String = [ENDING, OFICIO, KEEPSAKE, LOOK, PLANTS, RECIPE, SIGHTS, PEOPLE, LANDED_AS_WITHOUT if without else LANDED_AS][kind]
	return Habla.t(line) % thing


static func _make(of_kind: Kind, of_id: StringName, name_shown: String, words: String, picture: Texture2D) -> RunPrize:
	var made := RunPrize.new()
	made.kind = of_kind
	made.id = of_id
	made.thing = name_shown
	made.use = words
	made.icon = picture
	return made


static func ending(id_read: StringName, name_shown: String, read: int, total: int) -> RunPrize:
	return _make(Kind.ENDING, id_read, name_shown, Habla.t(ENDINGS_READ) % [read, total], null)


## The hard oficio that a first landing opens.
static func oficio(data: BackgroundData) -> RunPrize:
	return _make(Kind.OFICIO, data.id, Habla.field(data, "name"), Habla.t(OFICIO_WHERE), data.portrait)


## antes-de-zarpar: the first landing as `data`, with `left` oficios that have not landed yet. `died`: this
## peer's player did not make it to the landing.
static func landed_as(data: BackgroundData, left: int, died: bool = false) -> RunPrize:
	var words: String = Habla.t(LANDED_LEFT) % left if left > 1 else Habla.t(LANDED_LEFT_ONE if left == 1 else LANDED_LEFT_NONE)
	var made := _make(Kind.LANDED_AS, data.id, Habla.field(data, "name"), words, data.portrait)
	made.without = died
	return made


## `comes`: it is already chosen for the next run.
static func keepsake(data: KeepsakeData, comes: bool) -> RunPrize:
	var where: String = Habla.t(KEEPSAKE_COMES if comes else KEEPSAKE_WAITS)
	return _make(Kind.KEEPSAKE, data.id, Habla.field(data, "name"), _joined([Habla.field(data, "effect"), where]), data.sprite)


static func look(part: LookPart) -> RunPrize:
	var head: AtlasTexture = null
	if part.sheet != null:
		head = AtlasTexture.new()
		head.atlas = part.sheet
		head.region = HEAD
	return _make(Kind.LOOK, part.id, Habla.field(part, "name"), Habla.t(LOOK_WHERE), head)


## The plants `ids`, in one prize; null for none.
static func plants(ids: PackedStringArray) -> RunPrize:
	return _items(Kind.PLANTS, ids, PLANTS_KEPT)


## The recipes `ids`, in one prize; null for none.
static func recipes(ids: PackedStringArray) -> RunPrize:
	var names := PackedStringArray()
	var picture: Texture2D = null
	for id_kept: String in ids:
		var recipe := GameState.content.get_entry(&"recipes", StringName(id_kept)) as RecipeData
		if recipe == null:
			continue
		names.append(Habla.field(recipe, "name"))
		picture = recipe.icon if picture == null else picture
	return _make(Kind.RECIPE, StringName(ids[0]), ", ".join(names), Habla.t(RECIPE_KEPT), picture) if not names.is_empty() else null


## The islands of `families` (DataEnums.ChainFamily) seen for the first time, in one prize; null for none.
static func sights(families: Array[int]) -> RunPrize:
	var names := PackedStringArray()
	for family: int in families:
		var name_shown: String = family_name(family)
		if not name_shown.is_empty():
			names.append(name_shown)
	return _make(Kind.SIGHTS, &"sights", ", ".join(names), Habla.t(SIGHTS_KEPT), null) if not names.is_empty() else null


## The people `ids` met for the first time, in one prize; null for none.
static func people(ids: Array[StringName]) -> RunPrize:
	var names := PackedStringArray()
	for npc: StringName in ids:
		var data := GameState.content.get_entry(&"npcs", npc) as NpcData
		if data != null:
			names.append(Habla.field(data, "name"))
	return _make(Kind.PEOPLE, &"people", ", ".join(names), Habla.t(PEOPLE_KEPT), null) if not names.is_empty() else null


## What an island of `family` is called in the middle of a sentence: "el cayo del faro".
static func family_name(family: int) -> String:
	for id_known: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id_known) as ChainData
		if chain != null and chain.family == family:
			return _mid_sentence(Habla.field(chain, "name"))
	for id_known: StringName in GameState.content.list_ids(&"islands"):
		var layout := GameState.content.get_entry(&"islands", id_known) as IslandLayoutData
		if layout != null and layout.chain_family == family and not layout.off_graph:
			return _mid_sentence(Habla.field(layout, "name"))
	return ""


static func _mid_sentence(text: String) -> String:
	return text.left(1).to_lower() + text.substr(1)


static func _items(of_kind: Kind, ids: PackedStringArray, kept: String) -> RunPrize:
	var names := PackedStringArray()
	var picture: Texture2D = null
	for item_id: String in ids:
		var item := GameState.content.get_entry(&"items", StringName(item_id)) as ItemData
		if item == null:
			continue
		names.append(Habla.field(item, "name").to_lower())
		picture = item.sprite if picture == null else picture
	return _make(of_kind, StringName(ids[0]), ", ".join(names), Habla.t(kept), picture) if not names.is_empty() else null


static func _joined(parts: Array[String]) -> String:
	var said := PackedStringArray()
	for part: String in parts:
		if not part.is_empty():
			said.append(part)
	return " ".join(said)
