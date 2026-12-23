class_name SailPoint
extends Interactable
## Where a rider works the tarp sail (vela-de-lona, crossing "Tarp sail"). The mast point stands on
## the deck: any rider aboard holds it to furl a set sail or set a furled one. The seat point is the
## lone rider's (the solo alternative to a mate at the mast): it follows a crossing's only rider and
## is offered only while the sail must be furled and the mast is out of their reach, above every
## other job aboard, for a longer hold. Both only report the hold; the host's CrossingSail decides.
## The mast point also draws the mast and the sail as this peer has it (drawing only): the
## sandbar's blue tarp hung square from a yard, set, furled on the yard or torn to strips, one frame
## each of the sail sheet (art-balsa), the mast's foot on the point; el-palo-arde: black rags on a charred
## yard once a bolt has burnt it. la-balsa-se-mece: SailCloth draws that frame as cloth in the wind, and the
## mast goes where the sea takes the planks it stands on (CrossingRide).

const ART: SpriteFrames = preload("res://assets/art/structures/raft_sail_frames.tres")
## The mast's foot is the sheet's bottom row.
const ART_FOOT_PX: float = 0.0
## Below the riders, above the deck and its fittings.
const MAST_Z: int = -18
## la-balsa-de-verdad: the cloth hangs on the far side of the mast, under the deck's own z and under a
## swimmer at its north edge, so a sail as wide as the raft never hides a head in the water. It is over the
## toldo's canvas (RaftFittingsLook.BEHIND), so its state is seen on a raft that has both.
const CLOTH_Z: int = -23

var crossing: Crossing = null
var sail: CrossingSail = null
var is_seat: bool = false

var _sail: SailCloth = SailCloth.new()
var _cloth: Node2D = null
var _ridden: Vector2 = Vector2.ZERO
var _afloat: bool = true


func _ready() -> void:
	if is_seat:
		return
	z_index = MAST_Z
	_cloth = Node2D.new()
	_cloth.name = &"Cloth"
	_cloth.z_index = CLOTH_Z - MAST_Z
	_cloth.draw.connect(_draw_cloth)
	add_child(_cloth)


# la-balsa-se-mece: the mast and its cloth in the wind, drawing only.
func _process(delta: float) -> void:
	if is_seat or sail == null or not is_instance_valid(crossing):
		return
	var ride := CrossingRide.of(crossing)
	var changed: bool = _sail.step(delta, look(), SailCloth.air_of(crossing), ride.roll(0) if ride != null else 0)
	if changed or _ridden != CrossingRide.at(crossing, global_position) or _afloat != crossing.integrity.intact():
		_ridden = CrossingRide.at(crossing, global_position)
		_afloat = crossing.integrity.intact()
		queue_redraw()
		_cloth.queue_redraw()
	_cloth.modulate.a = ClothSight.step(_cloth.modulate.a, _stands() and ClothSight.hides(crossing, cloth_rect()), delta)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(crossing) or sail == null:
		enabled = false
		return
	enabled = sail.workable(crossing) and not crossing.finished
	if is_seat:
		var rider := _lone_rider()
		if rider != null and not rider.intent.interact_held:
			global_position = rider.global_position


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or sail == null or not by is PlayerBody or not sail.workable(crossing):
		return false
	var rider_state: Crossing.Rider = crossing.rider_state(crossing.peer_of(by as PlayerBody))
	if rider_state != Crossing.Rider.ABOARD and rider_state != Crossing.Rider.TIED:
		return false
	if not is_seat:
		return true
	# The seat: the crossing's only rider, a sail that must come down, and no mast in reach.
	if by != _lone_rider() or not sail.must_furl(crossing) or not is_instance_valid(sail.mast):
		return false
	return (by as PlayerBody).global_position.distance_to(sail.mast.global_position) > InteractionPicker.REACH_PX


func prompt_id_for(_by: Node) -> StringName:
	return &"furl_sail" if sail != null and sail.state == CrossingSail.State.SET else &"unfurl_sail"


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


# The crossing's only rider, or null on a crossing of several.
func _lone_rider() -> PlayerBody:
	var riders: Array[int] = crossing.peers()
	return crossing.body_of(riders[0]) if riders.size() == 1 else null


func _draw() -> void:
	if _stands():
		PropLook.draw(self, ART, look(), ART_FOOT_PX, _ridden)


# The yard and its cloth, behind the mast.
func _draw_cloth() -> void:
	if _stands():
		_sail.draw(_cloth, ART, _ridden + Vector2(0.0, ART_FOOT_PX))


## Where the yard and its cloth are drawn, in the crossing's coordinates.
func cloth_rect() -> Rect2:
	var rect: Rect2 = SailCloth.rect_of(look())
	rect.position += global_position + _ridden
	return rect


# Whether there is a mast to draw: a sail aboard a vessel still afloat.
func _stands() -> bool:
	if is_seat or sail == null or sail.state == CrossingSail.State.NONE:
		return false
	return not is_instance_valid(crossing) or crossing.integrity.intact()


## The sail's frame for its state: set, furled, ripped or burnt (none when there is no sail).
func look() -> StringName:
	if sail == null:
		return &""
	match sail.state:
		CrossingSail.State.SET:
			return &"set"
		CrossingSail.State.FURLED:
			return &"furled"
		CrossingSail.State.RIPPED:
			var bolts: SeaLightning = crossing.lightning if is_instance_valid(crossing) else null
			return &"burnt" if bolts != null and bolts.sail_is_ash() else &"ripped"
	return &""
