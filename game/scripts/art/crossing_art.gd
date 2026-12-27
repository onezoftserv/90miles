class_name CrossingArt
extends RefCounted
## What the crossing's looks share (art-sprite-polish D2; art-mood-pass D6-D8; art-crossing-hazards
## D5): pure reads of the crossing's synced state (its plan clock, its lateral position, its
## integrity, its leaks), the same on every peer. Drawing only; it never writes the crossing.

## The crossing's scroll wraps at this many px (Crossing.advance: two lengths of the 32 px water
## texture); the wake's frames step a whole number of times per wrap so the wrap never shows.
const SCROLL_WRAP_PX: float = 64.0
const CREST_FRAMES: int = 3
const BOW_FRAMES: int = 2
const STERN_FRAMES: int = 3
## The bow ripple's rows just north of the deck, and the stern V's start just under its south edge.
const BOW_ROWS: float = 3.0
const STERN_TUCK_PX: float = 2.0
## los-trastos-de-la-playa: how far a rider's board is drawn past its two tiles, at the nose and at the tail.
const BOARD_REACH_PX: float = 8.0
## The stern V's size, and the small one a board gets (the full V's top middle, so it is the same V).
const STERN_SIZE: Vector2 = Vector2(32.0, 24.0)
const SMALL_STERN_SIZE: Vector2 = Vector2(16.0, 12.0)
## art-crossing-hazards D2-D4: the frames in the rock's collar, the debris's and the leak's jet.
const ROCK_SURF_FRAMES: int = 3
const DEBRIS_SURF_FRAMES: int = 2
## la-mar-dibujada: the waterspout's frames, one turn, and its foot in a frame: the middle of its ring.
const SPOUT_FRAMES: int = 6
const SPOUT_FOOT: Vector2 = Vector2(28.0, 78.0)
## The sargassum's sheet: this many mats of its own shape, each this many frames.
const MAT_KINDS: int = 2
const MAT_FRAMES: int = 2
const MAT_MIDDLE: Vector2 = Vector2(40.0, 10.0)
const SPURT_FRAMES: int = 3


## The rects of `crossing`'s decks drawn now: each afloat board on a board route, else the shared
## deck while its vessel is intact (CrossingDeck and CrossingBoards draw on the same rule). Empty on
## a swim with no vessel and once the deck has sunk.
static func drawn_decks(crossing: Crossing) -> Array[Rect2]:
	var decks: Array[Rect2] = []
	if crossing == null or crossing.finished:
		return decks
	if crossing.is_board_route():
		for peer: int in crossing.boards:
			if (crossing.boards[peer] as VesselIntegrity).intact():
				decks.append(crossing.deck_rect_of(peer))
	elif crossing.integrity.intact():
		decks.append(crossing.deck_rect())
	return decks


## por-donde-viene-la-ola: the picture over `crossing`'s sea, in the crossing's coordinates: what the window, the
## zoom or the phone shows round the deck, where the camera is held, and never less than the sea. What comes over
## the sea or leaves over it does so past this edge; the sea's own rect is 24 tiles, for the rules, and ends in
## the open water of the picture. A camera that a blow shakes does not move it.
static func picture(crossing: Crossing) -> Rect2:
	var sea: Rect2 = crossing.sea_rect()
	if not crossing.is_inside_tree():
		return sea
	var port: Viewport = crossing.get_viewport()
	var size: Vector2 = (port.get_visible_rect().size / port.get_canvas_transform().get_scale()).ceil().max(sea.size)
	return Rect2(sea.get_center() - size * 0.5, size)


## art-mood-pass D6: the crests on `crossing`'s sea now, each {"at": its middle in the crossing's
## coordinates, "frame": 0 rising, 1 peak, 2 falling}.
static func crests(crossing: Crossing) -> Array[Dictionary]:
	if crossing == null:
		return []
	return crests_at(crossing, crossing.elapsed_s, CrossingRide.drawn_lateral(crossing))


## deriva-a-la-vista, la-balsa-se-mece: how far west the open water has slid under the vessel, in whole
## px: from the drift (the host's offset, run forward on clients), from paddling, and from what is left of
## the big swell's shove, wrapped at SCROLL_WRAP_PX so the sea's texture never shows a seam. The sea is
## moved by minus this, and the crests lattice by the whole way, so the vessel is seen going over the water.
static func sea_shift_px(crossing: Crossing) -> float:
	if crossing == null:
		return 0.0
	return fposmod(roundf(CrossingRide.drawn_lateral(crossing) * Crossing.TILE_PX), SCROLL_WRAP_PX)


## la-balsa-se-mece: how far a row of the wake `behind_px` astern lies from the vessel's middle, in whole px:
## on the vessel's track over the water, so the wake trails behind a turn; at most `most_px` either way.
static func wake_lean_px(crossing: Crossing, behind_px: float, most_px: int) -> int:
	var ride := CrossingRide.of(crossing)
	return clampi(ride.track_px(behind_px), -most_px, most_px) if ride != null else 0


## The crests at plan time `elapsed_s` with the vessel `lateral_tiles` off its line (its steering
## and, deriva-a-la-vista, its drift). A lattice of
## `crest_cell_tiles` cells is laid on the water, which drifts south with the scroll (the route's
## speed over the plan clock, unwrapped, so every peer agrees) and sideways against the vessel's
## lateral position, as the hazards do. Each cell shows at most one crest, in the time slots its
## hash passes `crest_density`; where in the cell and when in the slot come from the same hash.
static func crests_at(crossing: Crossing, elapsed_s: float, lateral_tiles: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if crossing == null or crossing.route == null or crossing.tuning == null or crossing.finished:
		return found
	var art := ArtTuning.standard()
	var cell: float = art.crest_cell_tiles * Crossing.TILE_PX
	var speed: float = crossing.tuning.scroll_tiles_per_s * Crossing.TILE_PX * crossing.route.speed_multiplier
	var drift := Vector2(-lateral_tiles * Crossing.TILE_PX, elapsed_s * speed)
	var sea: Rect2 = picture(crossing)
	var first := Vector2i(floori((sea.position.x - drift.x) / cell), floori((sea.position.y - drift.y) / cell))
	var last := Vector2i(floori((sea.end.x - drift.x) / cell), floori((sea.end.y - drift.y) / cell))
	for j: int in range(first.y, last.y + 1):
		for i: int in range(first.x, last.x + 1):
			var seed: int = TerrainArt.mix32(TerrainArt.mix32(i) ^ (j * 0x9e3779b1))
			var phase_s: float = float(seed % 1000) / 1000.0 * art.crest_slot_s
			var slot: int = floori((elapsed_s + phase_s) / art.crest_slot_s)
			if float(TerrainArt.mix32(seed ^ slot) % 10000) / 10000.0 >= art.crest_density:
				continue
			var offset := Vector2(4.0 + float((seed >> 8) % int(cell - 8.0)), 2.0 + float((seed >> 16) % int(cell - 4.0)))
			var at: Vector2 = Vector2(i, j) * cell + offset + drift
			if not sea.has_point(at):
				continue
			var through: float = fposmod(elapsed_s + phase_s, art.crest_slot_s) / art.crest_slot_s
			found.append({"at": at, "frame": mini(floori(through * CREST_FRAMES), CREST_FRAMES - 1)})
	return found


## la-balsa-se-mece, la-balsa-de-verdad: what a deck's or a board's picture has in the water, in the crossing's
## coordinates: past `deck`, the rect the rules know, on every side (DeckArt). What strikes a vessel, hangs on
## it or trails behind it is drawn against this; what counts is the rules' own.
static func drawn_hull(crossing: Crossing, deck: Rect2) -> Rect2:
	if crossing.is_board_route():
		# The board's own nose and tail reach past its 1x2 tiles.
		return deck.grow_individual(0.0, BOARD_REACH_PX, 0.0, BOARD_REACH_PX)
	var hull: Rect2 = DeckArt.hull(StructureArtData.standard().deck_frames(crossing.route), Rect2(deck.size * -0.5, deck.size))
	hull.position += deck.get_center()
	return hull


## Where the front edge of the picture of the hull on `deck` lies `aside_px` out from its middle, in the
## crossing's coordinates: what comes down the sea touches it there.
static func bow_y(crossing: Crossing, deck: Rect2, aside_px: float) -> float:
	var hull: Rect2 = drawn_hull(crossing, deck)
	var frames: SpriteFrames = null if crossing.is_board_route() else StructureArtData.standard().deck_frames(crossing.route)
	return hull.position.y + DeckArt.bow_back_px(frames, hull.size.x, minf(absf(aside_px), hull.size.x / 2.0))


## art-mood-pass D7: the wake of each drawn deck or board, each {"deck": its rect, "small": a board's,
## "bow": the bow ripple's rect along the hull's north edge, "stern": the stern V's rect trailing
## south, "bow_frame", "stern_frame"}. The hull is what the deck's picture has in the water
## (la-balsa-de-verdad, DeckArt), or the deck itself, and a round bow has a short ripple. The frames
## step with the scroll, so a faster route's wake runs faster; a sunk deck and a swim have none.
static func wakes(crossing: Crossing) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if crossing == null:
		return found
	var steps: int = ArtTuning.standard().wake_steps
	var step: int = floori(crossing.scroll_px() * steps / SCROLL_WRAP_PX)
	var small: bool = crossing.is_board_route()
	for deck: Rect2 in drawn_decks(crossing):
		var stern_size: Vector2 = SMALL_STERN_SIZE if small else STERN_SIZE
		var hull: Rect2 = drawn_hull(crossing, deck)
		var bow_px: float = hull.size.x if small else DeckArt.bow_px(StructureArtData.standard().deck_frames(crossing.route), hull.size.x)
		found.append({
			"deck": deck,
			"small": small,
			"bow": Rect2(hull.get_center().x - bow_px / 2.0, hull.position.y - BOW_ROWS, bow_px, BOW_ROWS),
			"stern": Rect2(Vector2(deck.get_center().x - stern_size.x / 2.0, hull.end.y - STERN_TUCK_PX), stern_size),
			"bow_frame": posmod(step, BOW_FRAMES),
			"stern_frame": posmod(step, STERN_FRAMES),
		})
	return found


## art-mood-pass D8: the part of a 16x16 item icon drawn on the water: the rows down to its waterline,
## `flotsam_cut_rows` above its lowest opaque row, but never fewer than `flotsam_min_rows` of it, so
## its silhouette and outline still read.
static func waterline_cut(image: Image, art: ArtTuning) -> Rect2i:
	var top: int = image.get_height()
	var lowest: int = -1
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a8 > 0:
				top = mini(top, y)
				lowest = maxi(lowest, y)
	if lowest < 0:
		return Rect2i(Vector2i.ZERO, image.get_size())
	var line: int = clampi(lowest - art.flotsam_cut_rows, top + art.flotsam_min_rows - 1, lowest)
	return Rect2i(0, 0, image.get_width(), line + 1)


## art-mood-pass D8: a floating piece's bob, 0 or 1 px, from its beat index and the plan clock.
static func bob(index: int, elapsed_s: float, art: ArtTuning) -> int:
	var phase: float = float(TerrainArt.mix32(index) % 1000) / 1000.0 * 2.0
	return 1 if fposmod(elapsed_s / art.flotsam_bob_s + phase, 2.0) >= 1.0 else 0


## art-crossing-hazards D5: the frame of a `frames`-frame hazard loop at plan time `elapsed_s`,
## stepped at `hazard_fps` and offset by `index` (a beat's index in the plan, a leak's place in the
## list), so neighbours never pulse together and every peer, a late joiner included, draws the same.
static func hazard_frame(index: int, frames: int, elapsed_s: float) -> int:
	return posmod(floori(elapsed_s * ArtTuning.standard().hazard_fps) + index, maxi(1, frames))


## art-crossing-hazards D1-D3: how rock or debris beat `beat` is drawn now (hazard_look_at at the
## crossing's own plan time and lateral position).
static func hazard_look(crossing: Crossing, beat: CrossingBeat) -> Dictionary:
	if crossing == null:
		return {}
	return hazard_look_at(crossing, beat, crossing.elapsed_s, crossing.steer.position)


## How rock or debris beat `beat` is drawn at plan time `elapsed_s` with the vessel `lateral_tiles`
## off its line: {"texture" (the body's art, as wide as the lane it hits), "at" (its top left in the
## Hazards node's coordinates), "surf" (its collar's frames), "surf_size" (one frame), "surf_at" (its
## top left), "surf_frame"}. The body stands in its lane where the crossing places the beat (Crossing's
## beat_center rule at that time and position), its bottom row, the waterline, half a tile south of it,
## and the collar centred on that row. Empty for any other beat or with no art.
static func hazard_look_at(crossing: Crossing, beat: CrossingBeat, elapsed_s: float, lateral_tiles: float) -> Dictionary:
	var hazards := _hazards_of(crossing)
	if hazards == null or beat == null or crossing.plan == null or crossing.tuning == null:
		return {}
	var texture: Texture2D = null
	var surf: Texture2D = null
	var frames: int = 1
	match beat.kind:
		CrossingBeat.Kind.ROCK:
			texture = hazards.rock_texture
			surf = hazards.rock_surf_texture
			frames = ROCK_SURF_FRAMES
		CrossingBeat.Kind.DEBRIS:
			texture = hazards.debris_texture
			surf = hazards.debris_surf_texture
			frames = DEBRIS_SURF_FRAMES
	if texture == null or surf == null:
		return {}
	var deck: Vector2 = crossing.deck_center()
	var place := Vector2(deck.x + (beat.lane - lateral_tiles) * Crossing.TILE_PX, deck.y - (beat.time_s - elapsed_s) * crossing.beat_speed_px())
	var centre: Vector2 = (place - hazards.global_position).round()
	var size: Vector2 = texture.get_size()
	# la-balsa-de-verdad: whatever its height, it comes out of the sea half a tile south of its beat.
	var at := Vector2(centre.x - floorf(size.x / 2.0), centre.y + Crossing.TILE_PX / 2.0 - size.y)
	var surf_size := Vector2(surf.get_width() / float(frames), surf.get_height())
	var line_y: float = at.y + size.y - 1.0
	return {
		"texture": texture,
		"at": at,
		"surf": surf,
		"surf_size": surf_size,
		"surf_at": Vector2(at.x - floorf((surf_size.x - size.x) / 2.0), line_y - floorf(surf_size.y / 2.0)),
		"surf_frame": hazard_frame(crossing.plan.index_of(beat), frames, elapsed_s),
	}


## la-mar-dibujada: how waterspout or sargassum beat `beat` is drawn now: {"texture", "region" (its
## frame), "at" (its top left in the Hazards node's coordinates), "near" (whether it is a
## spout south of the deck's middle, drawn over the vessel and not under it)}. A spout stands with its
## foot on the beat and turns a whole turn; a mat lies centred on it, its shape by its place in the
## plan. Empty for any other beat or with no art.
static func drift_look(crossing: Crossing, beat: CrossingBeat) -> Dictionary:
	var hazards := _hazards_of(crossing)
	if hazards == null or beat == null or crossing.plan == null:
		return {}
	var index: int = crossing.plan.index_of(beat)
	var texture: Texture2D = null
	var frames: int = 1
	var frame: int = 0
	var middle := Vector2.ZERO
	if beat.is_waterspout():
		texture = hazards.spout_texture
		frames = SPOUT_FRAMES
		frame = posmod(floori(crossing.elapsed_s * ArtTuning.standard().hazard_fps * 2.0) + index, frames)
		middle = SPOUT_FOOT
	elif beat.is_sargassum():
		texture = hazards.mat_texture
		frames = MAT_KINDS * MAT_FRAMES
		frame = posmod(index, MAT_KINDS) * MAT_FRAMES + posmod(floori(crossing.elapsed_s * ArtTuning.standard().hazard_fps / 4.0), MAT_FRAMES)
		middle = MAT_MIDDLE
	if texture == null:
		return {}
	var at: Vector2 = crossing.beat_center(beat)
	var size := Vector2(texture.get_width() / float(frames), texture.get_height())
	return {
		"texture": texture,
		"region": Rect2(Vector2(frame * size.x, 0.0), size),
		"at": (at - hazards.global_position).round() - middle,
		"near": beat.is_waterspout() and at.y > crossing.deck_center().y,
	}


## art-crossing-hazards D4: how the open leak at `leak_index` in the crossing's list is drawn now
## (spurt_look_at at the crossing's own plan time).
static func spurt_look(crossing: Crossing, leak_index: int) -> Dictionary:
	if crossing == null:
		return {}
	return spurt_look_at(crossing, leak_index, crossing.elapsed_s)


## How the open leak at `leak_index` in the crossing's list (the host's order, which every peer
## receives) is drawn at plan time `elapsed_s`: {"texture" (the jet's frames), "size" (one frame),
## "at" (its top left in the Hazards node's coordinates, so its bottom middle sits on the leak's
## place), "frame" (stepped by the clock, offset by its place in the list, so neighbours in the list,
## such as the leaks of the shared deck, never pulse together)}. Empty with no such leak or no art.
static func spurt_look_at(crossing: Crossing, leak_index: int, elapsed_s: float) -> Dictionary:
	var hazards := _hazards_of(crossing)
	if hazards == null or hazards.spurt_texture == null or leak_index < 0 or leak_index >= crossing.leaks.list.size():
		return {}
	var texture: Texture2D = hazards.spurt_texture
	var size := Vector2(texture.get_width() / float(SPURT_FRAMES), texture.get_height())
	var spot: Vector2 = (crossing.leak_position(crossing.leaks.list[leak_index]) - hazards.global_position).round()
	return {
		"texture": texture,
		"size": size,
		"at": Vector2(spot.x - floorf(size.x / 2.0), spot.y - size.y),
		"frame": hazard_frame(leak_index, SPURT_FRAMES, elapsed_s),
	}


# The crossing's Hazards node (crossing.tscn), which holds the hazards' art.
static func _hazards_of(crossing: Crossing) -> CrossingHazards:
	if crossing == null:
		return null
	return crossing.get_node_or_null(^"Hazards") as CrossingHazards
