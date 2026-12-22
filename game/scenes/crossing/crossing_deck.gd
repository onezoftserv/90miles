class_name CrossingDeck
extends Sprite2D
## The crossing's deck (art-pass "Crossing look", "Raft site and raft"; design.md D18, T5, T8): the
## raft frame StructureArt picks for the vessel's integrity, centred on the deck so it covers the
## deck rect, and nothing once the deck has sunk or on a swim with no vessel. A car route draws the
## car instead, the fishing boat's deck on a boat route and La Vieja's back on a turtle route, each
## by its share of the route's vessel integrity (vessel-car-board D3, D4), or a route's own deck where
## StructureArtData.route_decks names it (deriva-a-la-vista: wreck-repair's mended launch); a
## board route has no shared deck, its boards are CrossingBoards'. Its lowest rows are
## drawn through the water-line shader, so the logs and tubes sit in the sea with a ripple along
## them instead of lying on it. la-balsa-se-mece: it rides the sea as CrossingRide has it, by its
## offset and VesselHull's shader; the node stays on the deck rect. It only reads its parent, every
## frame, so a client and a late joiner show the integrity they received; it is `Deck` in
## crossing.tscn, at z -20.

## The frame row the sea comes up to: the ripple row, with the fading rows under it.
@export var water_line_row: int = 26
@export var foam_color: Color = Color.WHITE

var frame_name: StringName = StructureArt.NO_FRAME
var _art: StructureArtData
var _frames: SpriteFrames


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_art = StructureArtData.standard()
	material = VesselHull.water(foam_color)
	_follow()


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	var crossing := get_parent() as Crossing
	var shown: StringName = StructureArt.NO_FRAME
	if crossing != null and crossing.route != null and crossing.integrity.intact():
		var frames := frames_for(_art, crossing.route)
		if frames != _frames:
			_frames = frames
			frame_name = StructureArt.NO_FRAME
		shown = StructureArt.vessel_frame(crossing.integrity.value, crossing.integrity.maximum)
	visible = shown != StructureArt.NO_FRAME and _frames != null and _frames.has_animation(shown)
	if not visible:
		frame_name = StructureArt.NO_FRAME
		return
	position = crossing.deck_center()
	if shown != frame_name:
		frame_name = shown
		VesselHull.show_frame(self, _frames.get_frame_texture(shown, 0), water_line_row)
	var ride := CrossingRide.of(crossing)
	if ride != null:
		VesselHull.ride(self, ride.moved(0), ride.roll(0), water_line_row, ride.water_px(0))


## The frames of the deck `route`'s riders stand on.
static func frames_for(art: StructureArtData, route: RouteData) -> SpriteFrames:
	if art == null:
		return null
	# deriva-a-la-vista: a route's own deck (the mended launch) before its vessel's.
	if art.route_decks.has(route.id):
		return art.route_decks[route.id]
	match route.vessel:
		DataEnums.Vessel.CAR:
			return art.car
		DataEnums.Vessel.BOAT:
			return art.boat
		DataEnums.Vessel.TURTLE:
			return art.turtle
	return art.raft
