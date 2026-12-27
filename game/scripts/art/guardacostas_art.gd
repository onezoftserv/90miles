class_name GuardacostasArt
extends Resource
## art-guardacostas D5: the coast guard's art in one place, as CreatureArt is for the creatures. The
## launch's frames (`move` and `idle`, side-on, bow toward +x) with the pixel of its roof lamp, which
## sits on the boat's position and is the searchlight's apex; the cutter's frames on the crossing (a-bordo); the dinghy's frames (`row` and
## `beached`) with the point of its keel that sits on the dinghy's position; and the soldiers' looks,
## composed like a player's (LookComposer) and dealt by the number in a soldier's node name, so every
## peer gives a soldier the same look. Art data only: nothing here changes the simulation.

const STANDARD_PATH: String = "res://assets/art/creatures/guardacostas_art.tres"

## The launch: `move` and `idle`, each cell `hull_cell` pixels.
@export var hull_frames: SpriteFrames = null
@export var hull_cell: Vector2i = Vector2i(112, 76)
## The searchlight's lens inside a hull cell (bow toward +x, not mirrored): barcos-de-verdad stands it on
## a post on the deck amidships, so the boat's position is over the middle of the hull it moves.
@export var hull_lamp_px: Vector2i = Vector2i.ZERO
## barcos-de-verdad: the hull's frame row the sea comes up to, 0 for a picture drawn whole.
@export var hull_water_row: int = 0
## del-agua-a-la-balsa: the launch seen from its ends, `_up` from the stern as it goes away and `_down` from the bow
## as it comes: the pixel on the boat's position (x, y) and the row the sea comes up to (z), as PatrolData has them.
@export var hull_up_px: Vector3i = Vector3i.ZERO
@export var hull_down_px: Vector3i = Vector3i.ZERO
## te-llevan-preso: where whoever it caught sits on its deck, the first of them first, and its near rail over them, inside
## a cell seen from the side, from the stern and from the bow, as `dinghy_rail` has it.
@export var hull_deck: Array[Vector2i] = []
@export var hull_deck_up: Array[Vector2i] = []
@export var hull_deck_down: Array[Vector2i] = []
@export var hull_rail: PackedVector2Array = PackedVector2Array()
@export var hull_rail_up: PackedVector2Array = PackedVector2Array()
@export var hull_rail_down: PackedVector2Array = PackedVector2Array()
## The dinghy: `row` and `beached`, each cell `dinghy_cell` pixels.
@export var dinghy_frames: SpriteFrames = null
@export var dinghy_cell: Vector2i = Vector2i(56, 40)
## The keel's middle inside a dinghy cell (bow toward +x, not mirrored): the point on its position.
@export var dinghy_foot_px: Vector2i = Vector2i.ZERO
## barcos-de-verdad: the row the sea comes up to while it is rowed, and where its crew sit in a cell (the
## gunwale under each one's chest): the first pulls the oars with their back to the bow, the next look out.
@export var dinghy_water_row: int = 0
@export var dinghy_seats: Array[Vector2i] = []
## la-gente-tambien: its near rail inside a cell, from the stern to the bow: what is under it is drawn over
## whoever sits in the boat (NearSide).
@export var dinghy_rail: PackedVector2Array = PackedVector2Array()
## The soldiers' looks; a soldier named `Creature<n>` takes look n mod their count.
@export var soldier_looks: Array[PlayerLookData] = []
## a-bordo: the cutter on the crossing (CrossingCutterLook): `call` (its lamp blinking, lit then dark),
## `sweep` (lit), `chase` (the siren lit then dark, with bow foam) and `leave` (foam), side-on with
## the bow toward +x, each cell `cutter_cell` pixels; the searchlight's lens pixel inside a cell (bow
## toward +x, not mirrored), where the beam drawn in code starts.
@export var cutter_frames: SpriteFrames = null
@export var cutter_cell: Vector2i = Vector2i(160, 96)
@export var cutter_lamp_px: Vector2i = Vector2i.ZERO
## la-avioneta: the American cutter's sheet, frame for frame the same shape (cell, lens and water row).
@export var american_cutter_frames: SpriteFrames = null
## The cutter's frame row the sea comes up to (the water-line shader cuts the rows under it).
@export var cutter_water_row: int = 86

static var _standard: GuardacostasArt = null
var _hull_top: float = NAN


## The shipped coast guard art.
static func standard() -> GuardacostasArt:
	if _standard == null:
		_standard = load(STANDARD_PATH) as GuardacostasArt
	return _standard


## The number in a node name such as `Creature12` (its trailing digits), or 0 without any.
static func node_number(node_name: String) -> int:
	var digits: String = ""
	for i: int in range(node_name.length() - 1, -1, -1):
		var c: String = node_name[i]
		if c < "0" or c > "9":
			break
		digits = c + digits
	return digits.to_int() if not digits.is_empty() else 0


## The look of the soldier whose node is named `node_name`, or null without looks.
func soldier_look(node_name: String) -> PlayerLookData:
	if soldier_looks.is_empty():
		return null
	return soldier_looks[posmod(node_number(node_name), soldier_looks.size())]


## Where the hull's cell is drawn from so its lamp pixel covers the boat's position, mirrored or not.
func hull_offset(mirrored: bool) -> Vector2:
	var lamp_x: int = hull_cell.x - 1 - hull_lamp_px.x if mirrored else hull_lamp_px.x
	return -Vector2(lamp_x, hull_lamp_px.y)


## a-bordo: the cutter's lens inside a cell drawn from its top-left corner, mirrored (bow toward -x) or not.
func cutter_lamp(mirrored: bool) -> Vector2:
	var lamp_x: int = cutter_cell.x - 1 - cutter_lamp_px.x if mirrored else cutter_lamp_px.x
	return Vector2(lamp_x, cutter_lamp_px.y)


## Where the dinghy's cell is drawn from so its keel's middle is on its position, mirrored or not.
func dinghy_offset(mirrored: bool) -> Vector2:
	var foot_x: int = dinghy_cell.x - 1 - dinghy_foot_px.x if mirrored else dinghy_foot_px.x
	return -Vector2(foot_x, dinghy_foot_px.y)


## The top of the drawn hull over the boat's position (its topmost opaque row in the first `idle`
## frame, which the lamp's row is measured against).
func hull_top_y() -> float:
	if is_nan(_hull_top):
		_hull_top = -float(hull_lamp_px.y)
		if hull_frames != null and hull_frames.has_animation(&"idle"):
			var frame: Texture2D = hull_frames.get_frame_texture(&"idle", 0)
			if frame != null:
				var used: Rect2i = frame.get_image().get_used_rect()
				_hull_top = float(used.position.y - hull_lamp_px.y)
	return _hull_top
