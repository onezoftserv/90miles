class_name LoVistoPage
extends HBoxContainer
## lo-visto: the third side of the Recuerdos page: on the left the cays of the journey and the ways off one,
## the ones this player has seen by name and the others as "¿?", a cay with the mile it stands at; on the
## right what the focused one is, or where to look for it (LoVisto). A list longer than the page scrolls
## with the focus. la-vitrina: each row has its little picture, a dark shape while it is still to see, and each
## heading a cell for every one of its list. las-postales: over the words stands what the focused one looks like.
## quien-es-quien: last, everybody a run may meet: who they are once met, and before that where and how to find them.
## The same with exactly one player offline; in co-op each peer reads its own profile.

const ISLES_HEADING: String = "Cayos: %d de %d"
const WAYS_HEADING: String = "Maneras de salir: %d de %d"
const PEOPLE_HEADING: String = "Gente: %d de %d"
const UNSEEN_NAME: String = "¿?"
const UNSEEN_AT: String = "¿? · milla %d"
## lo-que-te-falta: the three totals, in view wherever the list is.
const NOTE: String = "Cayos: %d de %d · Más abajo, maneras de salir: %d de %d y gente: %d de %d"
const NOTE_ALL: String = "Ya lo viste todo. Ahora te toca contarlo."

## What the rows show, top to bottom, cays first.
var sights: Array[Sight] = []

var _perfil: Perfil = null
var _isles: Array[Sight] = []
var _ways: Array[Sight] = []
var _people: Array[Sight] = []
# Loaded with the page and not before: eighteen pictures that only it shows.
var _postales: Postales = null

@onready var scroll: ScrollContainer = %SightsScroll
@onready var about: Label = %SightAbout
@onready var words: Label = %SightWords
@onready var title: Label = %SightTitle
@onready var picture: SightPicture = %SightPicture
@onready var _list: VBoxContainer = %Sights


## Lists what `perfil` has seen and has not.
func show_profile(perfil: Perfil) -> void:
	_perfil = perfil
	if _postales == null:
		_postales = load(Postales.STANDARD_PATH) as Postales
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_isles = LoVisto.isles()
	_ways = LoVisto.ways()
	_people = LoVisto.people(perfil)
	sights.clear()
	_add_group(ISLES_HEADING, _isles)
	_add_group(WAYS_HEADING, _ways)
	_add_group(PEOPLE_HEADING, _people)
	scroll.scroll_vertical = 0


func _add_group(heading: String, group: Array[Sight]) -> void:
	var label := Label.new()
	label.theme_type_variation = &"PanelLabel"
	var so_far: Vector2i = LoVisto.count(group, _perfil)
	label.text = Habla.t(heading) % [so_far.x, so_far.y]
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_list.add_child(label)
	AfterWords.put(label, LevelBar.small(so_far.y, so_far.x))
	for sight: Sight in group:
		sights.append(sight)
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = true
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.text = _row_text(sight)
		button.theme_type_variation = &"" if LoVisto.seen(sight, _perfil) else RecuerdosScreen.LOCKED_LOOK
		button.focus_entered.connect(describe.bind(sight))
		if not LoVisto.seen(sight, _perfil):
			button.pressed.connect(RecuerdosScreen.refuse)
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
		MenuLook.follow_ring(scroll, button)
		var seen: bool = LoVisto.seen(sight, _perfil)
		RowPicture.show_on(button, RecuerdosScreen.ART.of_sight(sight, seen), not seen and not sight.npc.is_empty())


func _row_text(sight: Sight) -> String:
	if LoVisto.seen(sight, _perfil):
		return sight.name
	var mile: int = LoVisto.first_mile(sight)
	return Habla.t(UNSEEN_AT) % mile if sight.family >= 0 else Habla.t(UNSEEN_NAME)


## The rows, one per entry of `sights`.
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _list.get_children():
		if child is Button and not child.is_queued_for_deletion():
			found.append(child as Button)
	return found


## Shows what `sight` is, or where to look for it.
func describe(sight: Sight) -> void:
	var seen: bool = LoVisto.seen(sight, _perfil)
	var scene: Texture2D = RecuerdosScreen.ART.of_sight(sight, seen) if sight.npc.is_empty() else RecuerdosScreen.ART.of_person(sight.npc)
	picture.show_sight(sight, seen, scene, _postales)
	title.text = sight.name if seen else Habla.t(UNSEEN_NAME)
	about.text = sight.about if seen else ""
	about.visible = seen
	words.text = LoVisto.words(sight, _perfil, _isles)


## The focus goes to the first one still to see, or to the first of all.
func take_focus() -> void:
	var shown: Array[Button] = buttons()
	if shown.is_empty():
		return
	var at: int = maxi(sights.find_custom(func(sight: Sight) -> bool: return not LoVisto.seen(sight, _perfil)), 0)
	shown[at].grab_focus()
	# From the top, heading included, when the row is in sight so.
	scroll.set_deferred(&"scroll_vertical", 0)
	_bring_into_view(shown[at])


# The rows have their places only once the page has been laid out. A press comes before the frame's own signal,
# and the layout after it, so it takes two of them.
func _bring_into_view(row: Button) -> void:
	var tree := get_tree()
	await tree.process_frame
	await tree.process_frame
	if is_instance_valid(row) and row.has_focus():
		scroll.ensure_control_visible(row)
		MenuLook.show_ring(scroll, row)


## The line under the page, in the player's language.
func note() -> String:
	var so_far: Array[int] = []
	var missing: bool = false
	for group: Array[Sight] in [_isles, _ways, _people] as Array[Array]:
		var share: Vector2i = LoVisto.count(group, _perfil)
		so_far.append_array([share.x, share.y])
		missing = missing or share.x < share.y
	return Habla.t(NOTE) % so_far if missing else Habla.t(NOTE_ALL)
