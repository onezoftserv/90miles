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

var crossing: Crossing = null
var sail: CrossingSail = null
var is_seat: bool = false

var _cloth: SailCloth = SailCloth.new()
var _ridden: Vector2 = Vector2.ZERO
var _afloat: bool = true


func _ready() -> void:
	if not is_seat:
		z_index = MAST_Z


# la-balsa-se-mece: the mast and its cloth, drawing only.
func _process(delta: float) -> void:
	if is_seat or sail == null or not is_instance_valid(crossing):
		return
	var ride := CrossingRide.of(crossing)
	var changed: bool = _cloth.step(delta, look(), SailCloth.air_of(crossing), ride.roll(0) if ride != null else 0)
	if changed or _ridden != CrossingRide.at(crossing, global_position) or _afloat != crossing.integrity.intact():
		_ridden = CrossingRide.at(crossing, global_position)
		_afloat = crossing.integrity.intact()
		queue_redraw()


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
	if is_seat or sail == null or sail.state == CrossingSail.State.NONE:
		return
	if is_instance_valid(crossing) and not crossing.integrity.intact():
		return
	_cloth.draw(self, ART, _ridden + Vector2(0.0, ART_FOOT_PX))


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
