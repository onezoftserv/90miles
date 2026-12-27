class_name SightPicture
extends Control
## las-postales: what the cay or the way off in focus on "Lo visto" looks like, over the words about it, held on the
## page by its corners as an ending's picture is. A cay seen has its postcard; one still to see, the place its
## postcard will have; a way off, its row's little scene three times the size, or its dark shape. quien-es-quien:
## somebody met, from head to feet, and somebody not met their shape. Drawing only. The same with exactly one player
## offline.

const EMPTY_TEXT: String = "¿?"
## A pixel of a little scene.
const SCENE_SCALE: float = 3.0
## The dark line around the picture.
const EDGE_PX: float = 1.0

@onready var blank: ColorRect = %Blank
@onready var picture: TextureRect = %Picture
@onready var mount: PhotoMount = %Mount
@onready var _question: Label = %Question


func _ready() -> void:
	_question.text = EMPTY_TEXT


## Shows `sight`; `scene` is the picture its row has, or a person's whole figure (VitrinaArt.of_person).
func show_sight(sight: Sight, seen: bool, scene: Texture2D, postales: Postales) -> void:
	var cay: bool = sight.family >= 0
	var postcard: Texture2D = postales.of_sight(sight) if postales != null else null
	picture.texture = postcard if cay and seen and postcard != null else scene
	var place: Vector2 = Postales.PICTURE if cay else scene.get_size() * SCENE_SCALE
	custom_minimum_size = place + Vector2.ONE * EDGE_PX * 2.0
	picture.visible = seen or not cay
	picture.modulate = Color.WHITE if seen or sight.npc.is_empty() else Color.BLACK
	# A cay nobody has taken a postcard of yet: its little scene in the middle of the place.
	picture.stretch_mode = TextureRect.STRETCH_SCALE if not cay or postcard != null else TextureRect.STRETCH_KEEP_CENTERED
	blank.visible = cay and not seen
	mount.empty = blank.visible


## la-libreta-de-vuelta: shows `photo` as it is, a pixel for a pixel.
func show_photo(photo: Texture2D) -> void:
	picture.texture = photo
	picture.modulate = Color.WHITE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	custom_minimum_size = photo.get_size() + Vector2.ONE * EDGE_PX * 2.0
	picture.visible = true
	blank.visible = false
	mount.empty = false
