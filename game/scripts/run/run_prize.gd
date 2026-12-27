class_name RunPrize
extends RefCounted
## el-premio-en-la-mano: one thing a run won for this install, as the run summary shows it: its picture,
## its name and what it is good for. Made at the run's end, on each peer from its own profile. Works the
## same with exactly one player offline.

enum Kind { ENDING, OFICIO, KEEPSAKE, LOOK, PLANTS, RECIPE, SIGHTS, PEOPLE, LANDED_AS, WAYS }

const ENDING: String = "Final nuevo: %s."
const ENDINGS_READ: String = "Llevas %d de %d. La estampa quedó en Recuerdos."
const OFICIO: String = "Oficio nuevo: %s."
const OFICIO_WHERE: String = "El más duro de to's, pa' quien ya cruzó una vez. Escógelo en Tu oficio."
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
## lo-que-te-falta: the count's own words change by thirds of the way, so the same line is not read run after run.
const SIGHTS_KEPT: String = "Van %d de %d. Y todavía queda mar por ver."
## a-las-claras: a third of the cays takes several runs, so both have a line for each number that follows another.
const SIGHTS_MANY: Array[String] = ["Van %d de %d. Ya sabes más que el mapa de la escuela.", "Van %d de %d. Hay quien da clases de geografía con menos.",
	"Van %d de %d. A este paso te ponen de guía de turismo."]
const SIGHTS_MOST: Array[String] = ["Van %d de %d. Los que faltan se 'tán escondiendo de ti.", "Van %d de %d. Los que faltan ya se enteraron de que vienes.",
	"Van %d de %d. Ya las gaviotas te preguntan el camino."]
const SIGHTS_ALL: String = "Ya no te queda cayo por pisar."
## lo-visto: the first time off a cay some other way than the raft.
const WAYS: String = "Otra manera de salir: %s."
const WAYS_KEPT: String = "Van %d de %d. La balsa 'tá celosa."
const WAYS_MANY: String = "Van %d de %d. La balsa ya ni pregunta a qué hora llegas."
const WAYS_MOST: String = "Van %d de %d. La balsa ya 'tá saliendo con otra gente."
const WAYS_ALL: String = "Ya saliste de to' las maneras. Na' más te falta la visa."
const PEOPLE: String = "Gente nueva: %s."
const PEOPLE_KEPT: String = "Llevas %d de %d. Se van a acordar de ti, pa' bien o pa' mal."
const PEOPLE_MANY: String = "Llevas %d de %d. Ya hay quien pregunta por ti en los cayos."
const PEOPLE_MOST: String = "Llevas %d de %d. Conoces a más gente que el cartero."
const PEOPLE_ALL: String = "Ya conoces a to' el mundo. Ahora te toca colar el café."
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
## la-vitrina: the first of the new cays or ways off, for its little picture.
var first_sight: Sight = null
## cada-oficio-cumple: of a landing this peer's player did not live to see.
var without: bool = false
## recien-llegao: it is the last of its kind: every cay, every way off, everybody met, a landing with every oficio.
var completes: bool = false


## "Recuerdo nuevo: Nudo del pescador."
func title() -> String:
	var line: String = [ENDING, OFICIO, KEEPSAKE, LOOK, PLANTS, RECIPE, SIGHTS, PEOPLE, LANDED_AS_WITHOUT if without else LANDED_AS, WAYS][kind]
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
	# Nobody cheers over a death: the last of its kind is a small prize for whoever did not live to see it.
	made.completes = left <= 0 and not died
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


## The cays `seen_now` for the first time, in one prize, with how many there are `of` all (LoVisto.count, this
## run's counted); null for none.
static func sights(seen_now: Array[Sight], of: Vector2i) -> RunPrize:
	return _first_times(Kind.SIGHTS, &"sights", seen_now, of, [SIGHTS_KEPT, SIGHTS_MANY[of.x % SIGHTS_MANY.size()], SIGHTS_MOST[of.x % SIGHTS_MOST.size()], SIGHTS_ALL])


## lo-visto: the ways off used for the first time, the same.
static func ways(used_now: Array[Sight], of: Vector2i) -> RunPrize:
	return _first_times(Kind.WAYS, &"ways", used_now, of, [WAYS_KEPT, WAYS_MANY, WAYS_MOST, WAYS_ALL])


## lo-que-te-falta: `of.x` of `of.y` in the words that go with it: `lines` holds the one of each third of the way,
## with both numbers, and last the one for all of them, with none.
static func how_many(of: Vector2i, lines: Array[String]) -> String:
	if of.x >= of.y:
		return Habla.t(lines[-1])
	@warning_ignore("integer_division")
	return Habla.t(lines[of.x * (lines.size() - 1) / of.y]) % [of.x, of.y]


static func _first_times(of_kind: Kind, id_made: StringName, sights_new: Array[Sight], of: Vector2i, lines: Array[String]) -> RunPrize:
	var names := PackedStringArray()
	for sight: Sight in sights_new:
		names.append(LoVisto.mid_sentence(sight.name))
	if names.is_empty():
		return null
	var made := _make(of_kind, id_made, ", ".join(names), how_many(of, lines), null)
	made.completes = of.x >= of.y
	made.first_sight = sights_new[0]
	return made


## The people `ids` met for the first time, in one prize, with how many there are `of` all (LoVisto.people, this run's
## counted); null for none.
static func people(ids: Array[StringName], of: Vector2i) -> RunPrize:
	var names := PackedStringArray()
	for npc: StringName in ids:
		var data := GameState.content.get_entry(&"npcs", npc) as NpcData
		if data != null:
			names.append(Habla.field(data, "name"))
	if names.is_empty():
		return null
	var made := _make(Kind.PEOPLE, &"people", ", ".join(names), how_many(of, [PEOPLE_KEPT, PEOPLE_MANY, PEOPLE_MOST, PEOPLE_ALL]), null)
	made.completes = of.x >= of.y
	# quien-es-quien: the face of the first of them, as the page has it.
	made.first_sight = Sight.new()
	made.first_sight.npc = ids[0]
	return made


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
