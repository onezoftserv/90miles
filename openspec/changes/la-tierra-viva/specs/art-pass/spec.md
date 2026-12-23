## ADDED Requirements

### Requirement: What grows answers the wind
The trees, shrubs, low plants and brush of an island SHALL bend in the wind the palms lean in (`PalmWind.blow`), each about its own foot, in whole pixels, a few steps a second, and over a thicket, whose leaves are one canopy, the bend SHALL pass as a wave inside an outline that stands: downwind and steady in the trade wind, the other way and hardest in a storm's gusts, front by front as the palms do. In a weather whose data has a `breath`, small puffs SHALL cross the island to the east every few seconds and stir what they pass, turning a few of its leaves to their pale side; palms do not answer a puff. In a weather with no breath, and while a storm with a build-up is warned, no puff blows. The wind is a pure function of the day clock, the weather and the place, so every peer sees the same. It costs no node a plant. Drawing only, and the same with exactly 1 player, offline.

#### Scenario: The brisa bends the grass
- **GIVEN** one offline player on an island with grass, shrubs and palms, in the brisa
- **WHEN** a few seconds pass
- **THEN** grass and shrubs lean the way the palms do and swing about that lean, each plant in its own time, their feet where they were

#### Scenario: Dead air
- **GIVEN** one offline player on the same island in the calorón, or while a hurricane is warned
- **WHEN** a minute passes
- **THEN** no plant moves

#### Scenario: One gust for palms and grass
- **GIVEN** a squall over one offline player's island
- **WHEN** a gust crosses the view
- **THEN** the wind over the grass is the wind over the palms at every column of the view

### Requirement: What stands by itself bends in the wind
The casuarinas, the lighthouse's mango and the scarecrow SHALL bend in the wind that bends the trees and the grass beside them: they lean downwind, swing about that lean in whole pixels, slower the taller they are, and stand still in dead air. Their foot SHALL never move, and each tree of a picture that holds several swings in its own time. They still open round whoever stands behind them. With "Reducir destellos" on they lean and do not swing. Drawing only: the ground, who hides where and the simulation are untouched, and it is the same with exactly 1 player, offline.

#### Scenario: Solo, a squall over the storm key's casuarinas
- **GIVEN** one offline player beside the casuarinas in dead air, who sees them still
- **WHEN** a squall breaks
- **THEN** the trees lean to the west and swing, their feet where they were, and the player behind them is still seen

### Requirement: A rag on a pole answers the wind
The red rag that marks what somebody left far inland SHALL hang from its knot in still air, stir as a puff goes by, and fly from the side the wind comes from, faster in a storm, in the wind that bends the plants beside it. It is a few whole pictures, never bent or turned smoothly; its knot stays on its pole in every state of the thing it marks, and it is see-through where that thing is. Drawing only, and the same with exactly 1 player, offline.

#### Scenario: Solo, a brisa and a squall
- **GIVEN** one offline player by the raft that never left
- **WHEN** the brisa blows, and later a squall
- **THEN** the rag flies to the east in the brisa and to the west in the squall, and in dead air it hangs

### Requirement: Small life on an island
Every island SHALL show small living things, drawing only, from `small_life_tuning.tres`: shoals of small dark fish in the open shallows, that scatter from a player who wades near and gather again; butterflies on its flowers at dawn and by day, that leave a flower a player walks up to; dragonflies over its sweet water and pools by day and at dusk; cocuyos beside what grows at night, that go dark near a player and are never near a lit fire; and now and then by daylight a flock of small white birds that passes over the view and never comes down, its shadows crossing the ground. Where they live SHALL be laid by the island's art key, the same on every peer, at most one in each of the tuning's blocks. They SHALL stay out of rain, of a storm and of a storm's warning; the fish stay until it blows. They SHALL answer only to the view, the players, the lit fires, the hour and the weather, and never to a creature. They SHALL never be an entity, be synced, block a step, be offered to a player, be drawn at the size of an item, or change anything. Only what is near the view is stepped, and a part is drawn again only when it looks different. It works the same with exactly 1 player, offline.

#### Scenario: A solo player wades by
- **GIVEN** one offline player on a calm morning, at the shallows where a shoal rests
- **WHEN** they wade toward it
- **THEN** the fish dart apart away from them and gather again in open water farther on, and nothing the player can do or lose has changed

#### Scenario: Each in its hour
- **GIVEN** one offline player's island
- **WHEN** a morning, a night and a warned squall come
- **THEN** butterflies are out in the morning and no cocuyo; cocuyos at night and no butterfly; and nothing on the flowers or in the air once the squall is warned

#### Scenario: A hidden creature stays hidden
- **GIVEN** a shark under a shoal and a patrol in the brush by a flower, with one offline player far from both
- **WHEN** a minute passes
- **THEN** no fish and no butterfly does anything it would not do without them

### Requirement: A cloud's shadow crosses the ground
In fair weather the shadows of a few small clouds SHALL cross the land and the shallows to the east, slowly, in whole pixels, over whatever stands there and under the signs and names: all day in the trade wind, and in a calm only outside the midday heat. There SHALL be none at night, in rain, fog or the calorón, nor under a storm or its warning. Each is faint, at most a fifth of its colour, and fainter with "Reducir destellos". Where they are SHALL be a pure function of the day clock, so every peer sees the same, and they SHALL shade nobody: no meter reads them. They are a few pictures, not a pass over the screen.

#### Scenario: Solo, a morning and a noon
- **GIVEN** one offline player on open sand in calm weather
- **WHEN** the morning passes into the midday heat
- **THEN** a cloud's shadow crosses the sand now and then in the morning, and in the heat there is none

### Requirement: Water rings what stands in it
A ring SHALL open now and then, each in its own time, at the foot of whatever stands in the water while the ground under it is water: a dock's piles, a moored or stranded hull, a drowned tree and the mangrove's roots; in the mangrove's black water the ring is dark and bubbles come up. Where the foot is, is data of the piece of scenery (`DecorLook.water_feet`). Over a still pool a short light slides now and then by day, in fair weather and without "Reducir destellos". Drawing only, the same for 1 player.

#### Scenario: Solo, the tide leaves a hull dry
- **GIVEN** one offline player by a hull that stands in the shallows at high tide and on sand at low tide
- **WHEN** the tide goes out
- **THEN** rings open at its foot while it stands in water, and none once the ground there is dry

### Requirement: The tide creeps
At a turn of the tide the sea's edge SHALL run over the cells that turn, in whole pixels and along an uneven line of foam, from the water's side to the land's as it comes in and back as it goes out, and never jump a cell. A turn or a flood step the clock foresees SHALL be drawn in the six seconds before it, so the edge arrives as the ground turns, and the king tide, which comes with a turn, is foreseen with it; a rise nobody foresees (the hurricane's surge) in the three seconds after it, unless it is deep. Whoever comes to an island SHALL find the tide drawn as it stands, never a turn that was over before they came, and only what the sea takes or gives back moves its edge: not a plate of a deck that gives way, nor a cave's chamber that falls dry. What comes out of the sea SHALL be drawn wet and dry in steps over half a minute. A bush SHALL go under, or come out, as the edge passes its own cell, and the brush of a cell that keeps its ground SHALL never leave the picture, so what hides a body is always drawn over it. The ground rules read SHALL turn at the same moment, all at once, as before, and once the edge has run its way every tile and mask is what the whole ground drawn again would have. Drawing only, with nothing sent.

#### Scenario: Solo, the sea comes in over the band
- **GIVEN** one offline player on the band of a coast cay in the last seconds of low tide
- **WHEN** the turn comes
- **THEN** the edge of the foam comes up the sand and reaches the last cell as the ground under their feet turns to shallows, and not a cell turned before that

#### Scenario: Solo, the final bar floods
- **GIVEN** one offline player on the final bar, seconds before its next ring goes under
- **WHEN** the step comes
- **THEN** the sea has run over that ring, and only that ring, by then

#### Scenario: Solo, the surge reaches the thicket
- **GIVEN** one offline player hidden in the brush beside a ring of land the hurricane's surge takes
- **WHEN** the sea runs over that ring
- **THEN** the bushes there go under one after another, and the bush the player is in is drawn all the while

### Requirement: An item catches the light
A pick-up lying in the open SHALL show a small star on the brightest pixel of its icon for a third of a second every eight, each item in its own time. One that lies concealed SHALL never show it, nor any with "Reducir destellos" on. It says nothing of what the item is. Drawing only, the same for 1 player.

#### Scenario: Solo, two jugs on the sand
- **GIVEN** one offline player near two items laid one after the other, and a concealed one
- **WHEN** eight seconds pass
- **THEN** each of the two has caught the light once, not at the same moment, and the concealed one not at all

### Requirement: A sighting comes and goes
A carrier's picture SHALL not appear or vanish from one frame to the next where the party can watch: when its window opens a boat SHALL slide to its place from farther out over the water, and when it shuts slide off again; a dolphin pod SHALL surface one dolphin after another, each nose, back and tail and the ring it leaves, turning back at the end of its run, and leave by staying under. Whoever lands in the middle of its hour SHALL find it in its place. It SHALL be offered, called and used from the moment its window opens until it shuts, wherever it is drawn. Drawing only.

#### Scenario: Solo, the fishing boat's hour
- **GIVEN** one offline player on the shore a fishing boat is called from, before its hour
- **WHEN** the hour comes and later ends
- **THEN** the boat slides in from out at sea within five seconds, stays, and slides off within four; and it could be called from the first moment of its hour and not after the last

#### Scenario: Solo, landing at dawn
- **GIVEN** one offline player who lands while the dolphins' window is open
- **WHEN** the island is first drawn
- **THEN** the pod is already there, never more than two of the three up at once

## MODIFIED Requirements

### Requirement: Ambient wildlife scatters before a threat
Islands and crossings SHALL show ambient wildlife from `wildlife_tuning.tres`, drawing only: on an island each kind stands on free cells of its terrains (no pick-up, palm, spawn, bench, site, sign or decor cell; a set gap apart; clear of the landing spawn), on the same cells on every peer; on a crossing the flying kinds go along beside the vessel, each in its own way ("The gulls fly each their own way"). A kind is out only in its day phases. The wildlife SHALL never be a session entity, be synced, block a step, be interacted with or change any meter, inventory or creature.
Each peer SHALL read the threats from the host-synced state: every creature whose data has `scare_radius_tiles`, a patrol boat's dinghy while its squad is out (the boat's radius), a crossing's warned shark fins that were not shooed (the reef shark's radius), a waterspout on the crossing's sea (4 tiles) and a squall's blow, which comes from windward and reaches every one. An animal inside a threat's radius SHALL wait its own short reaction time and then get away along the line from the threat through itself: a flyer lifts and flies out of the picture, a burrower runs and digs in ("Shore animals leave and come back"). It stays gone while a threat reaches its spot and returns after the kind's `return_s` of calm. A player coming close SHALL only make it step or flutter aside, never scatter. Left alone, each animal SHALL stand, look about, do its kind's own beat (peck, lift its claws) and walk a few pixels, in its own time, inside its own tile; every distance to a threat or a player is measured from its spot, not from where it is drawn. A flyer SHALL come and go flying, its shadow left on the ground under it, and a burrower SHALL dig in and out picture by picture, never drawn squashed. When a kind's hours begin or end its animals SHALL come or go each at its own moment, and one whose spot the sea has covered (the king tide, a storm's surge), on each peer by its own ground, SHALL leave within a few seconds and come back once it is dry. One offline player sees the wildlife between them and a threat go off before the threat arrives.

#### Scenario: Solo, the raid comes
- **GIVEN** one offline player on an island with a small sand crab between them and a raid crab that marches at 3 tiles/s and scares 7 tiles
- **WHEN** the raid crab walks toward them
- **THEN** the sand crab runs away from the raid crab and digs in at least 1.5 s before the raid crab reaches its spot

#### Scenario: Only what is inside the radius
- **GIVEN** one offline player's island and a raid crab put down among the wildlife
- **WHEN** a second passes
- **THEN** exactly the animals that are out and within 7 tiles of it have scattered, each away from it; a land crab thief, whose file scares nothing, scatters none

#### Scenario: Solo crossing
- **GIVEN** one offline rider on a raft with a shark pass at 20 s
- **WHEN** the fin is warned
- **THEN** gulls flying beside the raft peel off away from the fin before the pass strikes; no meter and no integrity changed

#### Scenario: A player is not a threat
- **GIVEN** a shore gull and a player who walks up to it
- **WHEN** 2 s pass
- **THEN** the gull stepped aside, did not scatter, and returns to its spot when the player leaves

#### Scenario: Two gulls are never in step
- **GIVEN** one offline player's island with two gulls side by side and nothing near them
- **WHEN** a minute passes
- **THEN** each has stood, looked, pecked and walked at its own moments, and neither one's spot has moved

#### Scenario: The day ends on the shore
- **GIVEN** one offline player watching the shore's gulls at dusk
- **WHEN** their hours end
- **THEN** they lift off one after another and fly out, and none is gone from one frame to the next

#### Scenario: A lone rider's gulls and the storm
- **GIVEN** one offline rider on a raft with its gulls, a waterspout coming down a lane beside them and a squall later
- **WHEN** the spout comes within 4 tiles of a gull, and when the squall blows
- **THEN** that gull goes off away from the spout and the others stay, and the blow sweeps all of them off to leeward

#### Scenario: The sea comes over a gull's sand
- **GIVEN** one offline player on the sandbar on a king-tide run, gulls and small crabs on the open sand
- **WHEN** the king tide comes in
- **THEN** within a few seconds none is seen on the water, and after dusk they come back to the dry sand

### Requirement: Trees and plants on the ground
Grounds SHALL carry trees, shrubs and low plants of their own kind (red mangroves on prop roots in the mangrove, almácigo and mahogany in the hammock, sea grape, guano palm, hibiscus and buttonwood in the scrub, boulders and tufts on the rock), placed by the layout's hash on the island as it was built. They are drawing only: they block nothing, hide nobody, give nothing and burn nothing. None SHALL stand on a cell the island was drawn with, and no piece higher than its cell SHALL stand where it would cover one, up to three rows behind it. The tide SHALL not move them; a piece no higher than its cell, except in the mangrove, SHALL not be drawn while its cell is under water and SHALL be again once it is dry. A trail cut through a cell SHALL clear it. They answer the wind as "What grows answers the wind" says.

#### Scenario: The mangrove has mangroves
- **GIVEN** the mangrove, the lighthouse key, the storm key and the reef built for one offline player
- **WHEN** their ground is worked out twice
- **THEN** both times give the same pieces, between 2 and 10 tall ones for every hundred green cells, each on its own ground, none on or in front of a structure, a creature's place, a plant or an item of the layout

#### Scenario: The tide comes in
- **GIVEN** the same mangrove with some of its cells flooded
- **WHEN** the ground is drawn again, or for a player who joins then
- **THEN** the trees are the same

#### Scenario: The machete
- **GIVEN** a solo player who cuts a trail through a cell with a tree
- **WHEN** the cell is cut
- **THEN** that tree is gone and no other

#### Scenario: Grass under the king tide
- **GIVEN** one offline player on the sandbar on a king-tide run
- **WHEN** the king tide comes in, and then dusk comes
- **THEN** no low tuft is drawn on the water and the taller plants stand out of it, and at dusk every plant is where it was

### Requirement: Changing ground drawn without a freeze
When the ground of an island changes under the party (the day's tide, the king tide, the hurricane's surge, the final bar's flood), what is drawn SHALL be worked out off the main thread, SHALL differ in no tile or mask from drawing the whole ground again, and SHALL replace the old picture when it is ready, tile for tile. Over the cells that turned, the sea's edge SHALL run as "The tide creeps" says; everywhere else it is replaced in one step. The ground that rules read changes at once, whatever is drawn. The next island's drawing SHALL be worked out with the island, before the party lands on it. An island that is built again with the same ground SHALL be drawn from what was worked out for it before, while it is among the last kept.

#### Scenario: The tide goes out for one offline player
- **GIVEN** one offline player on the coast cay at high tide
- **WHEN** the tide turns
- **THEN** the band is land to their feet at once, no frame waits for the drawing, the water runs off the band within seconds, and then it is drawn as beach with its foam, the same as if the whole island had been drawn again

#### Scenario: Landing on a prepared island
- **GIVEN** the next island generated while the party was on this one
- **WHEN** the party lands
- **THEN** its ground is drawn from what was worked out then

#### Scenario: An island that begins again for one offline player
- **GIVEN** one offline player whose island begins again after a capture
- **WHEN** it is built
- **THEN** its ground is drawn from what was worked out the first time, and a ground that differs in one row is worked out for itself

### Requirement: A carrier keeps off the beach
A route's carrier that swims, sails or floats (the fishing boat, the dolphins, the stranded launch, the skiff, the rowboat, the family's boat) SHALL be drawn out from the shore cell it is called from, by the shortest step up to its own reach that leaves what floats of it wholly on water, or the one that leaves least of it ashore when none does: a boat's hull round its water line, a swimmer's whole picture. The ground SHALL be read at its driest, with every cell the tide uncovers at times as sand, whatever the tide is when the carrier comes into view, so that it lies in the same place on every screen and is not left on the sand when the sea goes down. A carrier that lies on the shore (a turtle being tended, the car on its drums) SHALL not move. The cell it is called from, and every rule read from it, SHALL stay the same. How it comes there and goes is "A sighting comes and goes". Drawing only.

#### Scenario: Solo, the boat off a straight beach
- **GIVEN** one offline player on a beach whose last cell of water is where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** all of its hull is drawn on the water, and it is called from the same place

#### Scenario: Solo, the boat comes in over a king tide
- **GIVEN** one offline player, the sea over the beach, and the fishing boat called at noon
- **WHEN** the sea goes down
- **THEN** all of the boat's hull is still on the water
