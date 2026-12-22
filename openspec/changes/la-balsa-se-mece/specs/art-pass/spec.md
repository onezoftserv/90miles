## MODIFIED Requirements

### Requirement: Raft site and raft
The raft build site SHALL show its stage: a rope round four stakes while empty, the deposited materials once any are in (tubes, a drum, planks and a door), and a half-built frame from half its work; once built, the raft replaces it. The raft SHALL be one 96×64 sprite set, a home-made balsa of inner tubes, drums, planks and a door under two poles, used on the beach, a beached raft included, and as the crossing deck: whole above 66 integrity, worn from 66, breaking from 33; at 0 the deck is gone from the crossing at once and what is drawn is the raft going down ("A broken vessel goes down in stages"). On the beach, the site's frames and the raft are drawn shifted toward the land beside the site by an art-data offset, so the hull rests on the sand, and the half-built frame and the raft have a wide soft shadow under the hull while the marked site and its materials have none; the structure itself, its interaction and the crossing deck do not move. On a crossing the deck's picture rides the sea ("The vessel rides the sea"); the deck itself stays on its rect. With exactly 1 player the same stages show.

#### Scenario: A solo build
- **GIVEN** a solo player at the empty raft site
- **WHEN** they deposit every material, work half the build and then finish it
- **THEN** the site shows the outline, then the materials, then the half-built frame, and then the whole raft in its place

#### Scenario: Damage states
- **GIVEN** a raft on the crossing at integrity 100
- **WHEN** it drops to 60, to 30 and to 0
- **THEN** the deck shows worn, then breaking, and then no deck, because it sank, its two halves going under where it was

#### Scenario: The hull rests on the sand
- **GIVEN** the sandbar and the coast cay built for one offline player, each with a built raft at its site
- **WHEN** the raft's look is drawn
- **THEN** its frame is moved toward the land beside the site by the art data's offset, the opaque pixels of its bottom rows lie over land cells, and the structure's own position is unchanged

#### Scenario: The shadow follows the stage
- **GIVEN** a solo player's raft site
- **WHEN** it is marked, holds materials, is half built and is built
- **THEN** it has no shadow while marked or holding materials, and the wide shadow under the hull once half built and once it is the raft

#### Scenario: The crossing deck does not move
- **GIVEN** a solo raft crossing
- **WHEN** the deck is drawn
- **THEN** its node stands on the crossing's deck rect exactly as before, with no beach offset, and its picture is moved from there only by the ride's step

### Requirement: Crossing look
The crossing SHALL draw the same sea in its deep-water step, scrolling with the crossing's own scroll and sliding sideways, in whole pixels, as the vessel is rowed or drifts, under everything in the crossing; the raft deck by its integrity, above the sea and under every rider; and riders in the water cut at the water line. A swimmer north of a drawn deck's or board's top edge, within its span, SHALL be drawn under that deck, so only their head shows above the planks; a swimmer beside it or south of it is drawn over it. A client and a late joiner draw it from the crossing state they already receive. A solo crossing looks the same.

#### Scenario: A solo raft crossing
- **GIVEN** a solo player who launched the raft
- **WHEN** the crossing runs and a squall throws them in
- **THEN** the open sea scrolls with the crossing, the deck shows the raft at its integrity, and the player is drawn over the sea, cut at the water line beside it

#### Scenario: Riders and the shark over the sea and the deck
- **GIVEN** a host and a client in a raft crossing with one rider aboard, one thrown in and the shark passing that swimmer
- **WHEN** both draw the crossing
- **THEN** on both peers the rider aboard is drawn over the deck, and the swimmer and the shark over the sea

#### Scenario: A solo swimmer north of the deck
- **GIVEN** a 1-player raft crossing, offline, whose player swims 1 px north of the deck's top edge, within its span
- **WHEN** the crossing is drawn
- **THEN** the player is drawn after the sea and before the deck, and once they swim to 1 px east of the deck, or climb aboard, they are drawn after it again

#### Scenario: A lone rower sees the sea slide
- **GIVEN** one offline player on a raft who rows east for a second
- **WHEN** the crossing is drawn
- **THEN** the sea and its crests have gone west by as many whole pixels as the vessel went east, as have the rocks on it

### Requirement: Life on the open sea
The crossing SHALL draw crests on its sea in the deep water's own colours, never white, so none reads as a fin; a wake at the bow and stern of the hull as it is drawn, for the shared vessel and for each intact board, none for a sunk deck or a swimmers' route. A wake trails along the track the vessel left on the water, so it leans to the side the vessel came from and straightens on a straight course. And each flotsam piece as its item riding a waterline, or as a plank, readable as loot. All of it follows the scroll and lateral position every peer receives, and nothing is synced. A solo crossing looks the same.

#### Scenario: A solo raft crossing has crests and a wake
- **GIVEN** one offline player on a raft crossing at integrity 100
- **WHEN** the crossing is drawn
- **THEN** crests are shown on the sea under the wake, every crest pixel a deep-ramp colour or the deep glint, none white, and a wake is shown at the north and south edges of what the raft's picture has in the water, under the deck

#### Scenario: No wake when there is no vessel
- **GIVEN** one offline player on a swimmers' route, and later a raft crossing whose deck has sunk
- **WHEN** each crossing is drawn
- **THEN** no wake is shown in either

#### Scenario: A solo player sees a coconut to grab
- **GIVEN** one offline player on a raft crossing whose plan carries a coconut down lane 3
- **WHEN** the coconut is in view
- **THEN** it is drawn from the coconut's own icon with at least 9 of its rows above its waterline and a ring at the line, and its grab point is where the piece is

#### Scenario: Same sea on every peer
- **GIVEN** a host and a client in a raft crossing
- **WHEN** both draw it at the same plan time, scroll and lateral position
- **THEN** both show the same crests and the same wake

#### Scenario: A lone rower's wake leans
- **GIVEN** one offline player on a raft on a straight course, its wake straight behind it
- **WHEN** they row east for a second, and then stop
- **THEN** the wake bends west, farther the farther astern, by whole pixels and never past the deck's sides, and is straight again once the turn is astern

### Requirement: Crossing rocks and debris look
The crossing SHALL draw each rock and each piece of debris on the sea from its own hand-drawn art: an outlined body exactly as wide as the lane it hits, at the vessel's pixel scale, standing in its lane with its waterline half a tile south of the place the crossing gives it, whatever its height, with a foam collar at its waterline that reaches at most 2 px past it a side. Each outline ring and collar reaches 3:1 on the deep ground, and no hazard uses the fin's white foam. A rock is at least 24 px tall, nearly a person. One whose lane meets the vessel falls behind its place over the last 4 s before its time, so that it is drawn touching the front edge of the hull's picture in the moment in which the crossing counts the hit ("Blows and what they throw up"). One that the crossing lets by is drawn on its place, or, where the hull's picture is wider than its deck and it would slide over it, drifts clear of the picture over those 4 s, by a pixel a step at most, and back once it is astern. A solo crossing draws the same.

#### Scenario: A solo raft crossing's rock and debris
- **GIVEN** one offline player on a raft crossing whose plan brings a rock in one lane and debris in another
- **WHEN** both are on the sea
- **THEN** each is drawn from its art, in its lane, its bottom row 8 px south of the place the crossing gives it, its outlined body exactly its lane's width, with a collar at its waterline in light foam colours that are not white

#### Scenario: Readable on deep water
- **GIVEN** the rock, the debris and their collars
- **WHEN** their contrast is measured against the deep ground
- **THEN** each outline ring and each collar reaches at least 3:1

#### Scenario: Solo, a rock that only just goes by
- **GIVEN** one offline player on the balsa and a rock in the lane beside the deck, which the crossing lets by
- **WHEN** it comes level with the raft and goes on
- **THEN** it is never drawn over the raft's tubes, it has moved aside by whole pixels and never by a jump, it is back on its place when it leaves the raft astern, and the raft lost nothing

### Requirement: Crossing leak look
The crossing SHALL draw each open leak as a jet of water rising from a dark crack, at the leak's place, over the deck and under the riders. A leak that opens while the player watches bursts out in three steps, a third of its jet a step; one already open when they came is whole. The jet goes with the planks as they ride. A solo crossing draws the same.

#### Scenario: A solo raft crossing's leak
- **GIVEN** one offline player aboard a raft crossing with an open leak
- **WHEN** it is drawn
- **THEN** a jet rising from a dark crack is drawn at the leak's place, over the deck and under the rider

#### Scenario: A leak opens in front of a lone rider
- **GIVEN** one offline player aboard a raft crossing
- **WHEN** a rock opens a leak
- **THEN** the jet is up by a third, then by two thirds, then whole within a quarter of a second, always on the plank it came from

### Requirement: Crossing hazard frames and drawing only
The hazards' collar and jet frames SHALL step with the crossing's plan clock, so every peer, a late joiner included, draws the same frame at the same moment. The hazards' drawing changes nothing the crossing simulates: a hazard's hit width, lane, timing, warning lead and drain stay the crossing's, and nothing drawn moves a hazard's own lane, place or time: only the picture of a rock or of debris that meets the vessel is held off and led round it ("Blows and what they throw up"). A solo crossing behaves the same.

#### Scenario: The same frames on every peer
- **GIVEN** a host and a client in a raft crossing with a rock on the sea and an open leak
- **WHEN** both draw it at the same plan time
- **THEN** both show the same collar frame and the same jet frame at the same places

#### Scenario: Drawing changes nothing the crossing simulates
- **GIVEN** a solo raft crossing with rocks, debris and a leak
- **WHEN** it runs with the hazards drawn and again with their drawing turned off
- **THEN** the vessel's integrity, the riders' states and every hazard's lane and time are the same in both runs

### Requirement: Ambient wildlife scatters before a threat
Islands and crossings SHALL show ambient wildlife from `wildlife_tuning.tres`, drawing only: on an island each kind stands on free cells of its terrains (no pick-up, palm, spawn, bench, site, sign or decor cell; a set gap apart; clear of the landing spawn), on the same cells on every peer; on a crossing the flying kinds go along beside the vessel, each in its own way ("The gulls fly each their own way"). A kind is out only in its day phases. The wildlife SHALL never be a session entity, be synced, block a step, be interacted with or change any meter, inventory or creature.
Each peer SHALL read the threats from the host-synced state: every creature whose data has `scare_radius_tiles`, a patrol boat's dinghy while its squad is out (the boat's radius), a crossing's warned shark fins that were not shooed (the reef shark's radius), a waterspout on the crossing's sea (4 tiles) and a squall's blow, which comes from windward and reaches every one. An animal inside a threat's radius SHALL wait its own short reaction time and then get away along the line from the threat through itself: a flyer lifts and fades, a burrower runs and digs in. It stays gone while a threat reaches its spot and returns after the kind's `return_s` of calm. A player coming close SHALL only make it sidestep, never scatter. One offline player sees the wildlife between them and a threat go off before the threat arrives.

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

#### Scenario: A lone rider's gulls and the storm
- **GIVEN** one offline rider on a raft with its gulls, a waterspout coming down a lane beside them and a squall later
- **WHEN** the spout comes within 4 tiles of a gull, and when the squall blows
- **THEN** that gull goes off away from the spout and the others stay, and the blow sweeps all of them off to leeward

### Requirement: Raft fittings and the sail are drawn as themselves
Each fitting shown on a raft, beached or at sea, SHALL be drawn from its own frame of the raft fittings sheet (the toldo's awning over the crew's heads, the defensas' old tyres, the clavazón's planks, the float drum and the stuffed tube), never from the icon of the item it is made from; a fender on the deck's right half is drawn mirrored. The tarp sail SHALL be drawn from a frame of the sail sheet for its state: set, furled or ripped, and nothing when the vessel has no sail or has sunk; pieces of that frame are moved by whole pixels as cloth ("The sail is cloth"), and it is never repainted. The mast SHALL be drawn on the deck, under the riders; the yard and its cloth, a frame of their own, behind the deck, and the awning and the stuffed tube behind the deck too, so a sail as wide as the raft never covers its crew or a swimmer at its edge. The awning SHALL be drawn behind the sail's cloth and in another colour, so the sail's state is seen on a raft that has both. A sail a bolt has set alight burns along its yard, over the crew's heads and never on them. Fittings, mast, sail, stove and all else on the planks take the ride's step. Drawing never changes the raft, the crossing or the sail, and the same holds with exactly 1 player, offline.

#### Scenario: A raft fitted for the crossing
- **GIVEN** a beached raft with the toldo, the defensas, the clavazón, the drum and the stuffed tube
- **WHEN** it is drawn
- **THEN** it shows seven frames of the fittings sheet, the right fender mirrored, and no item icon

#### Scenario: The sail through a squall
- **GIVEN** a raft at sea with the tarp sail
- **WHEN** the sail is set, then furled, then ripped
- **THEN** the mast draws `set`, `furled` and `ripped` in turn, and behind the deck its cloth draws the frame of the same state

#### Scenario: A solo crossing under sail
- **GIVEN** a single offline player on a raft with the toldo, the defensas and the tarp sail
- **WHEN** the crossing is drawn and the sail is furled
- **THEN** the deck shows the awning and two fenders, the mast draws the furled sail with its cloth in front of the awning, and the sail, the integrity and the fittings are unchanged by drawing

### Requirement: The waterspout and the sargassum
A crossing's waterspout and its sargassum mats SHALL be drawn from pictures of their own, hand-made in the master palette with no pure white, which is the shark fin's. The waterspout is a twisting column that turns as it comes, its foot on the beat's point and the ring of spray round it as wide as the lane it hits; north of the deck's middle it is drawn behind the vessel, south of it before the vessel and its riders. A mat is as wide as its lane, lies on the sea under the vessel and rocks; two in a row in the plan have different shapes. One that passes under the vessel holds it ("The sargassum holds the vessel"). Every peer draws the same from the plan, with nothing rolled or sent. Drawing only; with exactly 1 player, offline, it is the same.

#### Scenario: A spout goes by
- **GIVEN** one offline player on a raft and a waterspout in the next lane
- **WHEN** it comes from the north and passes
- **THEN** its foot is on its beat all the way, it stands behind the raft while it is ahead and before it once it is past

#### Scenario: Two mats
- **GIVEN** one offline player on a raft with two mats of sargassum coming, one after the other
- **WHEN** both are on the sea
- **THEN** each covers its five tiles and they do not have the same shape

### Requirement: The big swell's crest
The big swell SHALL be drawn as a breaking wave the whole height of the sea in view, foam behind it and its dark face the way it goes, with no gap along its lip. Its lip SHALL be at the deck's near side as the swell lands. After that it rolls on the same way under the vessel and dies away within two seconds. The vessel rises on it, rolls over it and settles behind it ("The vessel rides the sea"), and the sea slides to where the shove has put the vessel in 0.6 s, not in one frame. Drawing only: when it lands and whom it throws are the crossing's. With exactly 1 player, offline, it is the same.

#### Scenario: One comes from the west at a lone rider
- **GIVEN** one offline player on a raft and a swell called from the west
- **WHEN** it comes, lands and passes
- **THEN** a wave facing east reaches the deck's west side as the raft is shoved, goes on under the deck thinner and thinner, and is gone, the raft up on it by 7 pixels at most, its west side up first, and level again behind it

## ADDED Requirements

### Requirement: The vessel rides the sea
On a crossing every hull, the shared deck or each rider's board, SHALL be drawn riding the sea: it rises and sinks and rolls in whole pixels, in steps read from the crossing's clock and plan. It is a slow wave on an easy sea, a harder one while the weather has the sea up and in the 12 s before a squall's blow, and a faster and harder one in the blow; the count of waves SHALL never jump from one to the next. The big swell SHALL lift and roll it as it goes under, a row of boards one after another. A roll moves each column of the hull's picture by whole pixels round its middle while the water line stays where the sea is; the picture is never turned, scaled or repainted. How far each vessel moves is data: a car less than a raft, and a board does not roll.
One answer, `CrossingRide.at(crossing, point)`, SHALL say how far a thing on the planks at a point is drawn from its place, and the deck, the boards, the mast and its sail, the stove, the fittings, the leaks, the fisherman, the companions, a creature on a rider's head and the riders aboard all take it. It works for any picture of any vessel. No body, node, rect or point of the crossing moves, nothing is sent, and a late joiner's hull is on the same step for the same clock. The ride is motion, not a flash: it stays with "Reducir destellos" on. A solo crossing rides the same.

#### Scenario: A lone rider on an easy sea
- **GIVEN** one offline player on a raft with a mast, a stove and a leak
- **WHEN** 7 s of an easy sea go by
- **THEN** the deck, the mast, the stove, the leak and the player are drawn moved by the same whole pixels at every step, one pixel up or down and one of roll at most, and the player's body, the mast's point and the deck's rect have not moved

#### Scenario: The sea gets up
- **GIVEN** one offline player on a raft with a squall 20 s ahead
- **WHEN** it is 12 s away, and then blows
- **THEN** the raft rides harder, and then harder and faster, and no step is more than two pixels from the one before it but for the blow itself

#### Scenario: Any vessel
- **GIVEN** crossings by raft, by boat, by car, on the turtle and on boards, each with one offline player
- **WHEN** each is drawn through a whole cycle
- **THEN** each rides within what the tuning gives its vessel, the boards ride out of step with one another and none of them rolls

#### Scenario: The same step on both screens
- **GIVEN** a host and a client in a raft crossing
- **WHEN** both draw it at the same plan time
- **THEN** both show the deck on the same step and the same roll

### Requirement: Blows and what they throw up
When something strikes a hull, or a wave breaks over it, every peer SHALL show it in the frame in which the crossing counts it. A rock: the hull is thrown back off it and settles in under half a second, a splash and splinters fly from where it struck, and the rock goes round the hull on the side nearer to it and on astern. Debris: a lighter blow, and it comes apart in two halves that go under. A squall's blow: spray over the windward side, water across the planks and the hull thrown to leeward. A waterspout: the hull is spun about in place with water over all of it. The big swell: water breaks over the side it comes from and runs across. A loss of integrity at once that none of these explains (a shark, the tiger, a boarding boat): the hull jolts away from it. The camera of a rider aboard shakes with each, by "Temblor", and by half for a blow on another's board.
`CrossingHits` SHALL tell the kind and the place of each (`struck`). It reads the plan, the clock and the integrity that each peer has; nothing is sent, and one who comes later is shown nothing that is over. With "Reducir destellos" on, the splashes are drawn fainter and nothing blinks. Nothing drawn here changes a hit, a time, a lane or a loss. With exactly 1 player, offline, it is the same.

#### Scenario: A lone rider hits a rock
- **GIVEN** one offline player on a raft and a rock in a lane that meets it a tile east of its middle
- **WHEN** its time comes
- **THEN** the rock is drawn touching the bow, water and splinters fly, the raft recoils west and is level again within half a second, the rock goes by along its east side, and the raft lost what the crossing says and nothing more

#### Scenario: Debris and one that goes by
- **GIVEN** one offline player on a raft, debris in its lane and a rock two tiles clear of it
- **WHEN** both have passed
- **THEN** the debris is in two halves that sank astern, and the rock never left its place

#### Scenario: Two screens, one rock
- **GIVEN** a host and a client on a raft and a rock that hits it
- **WHEN** both draw it
- **THEN** each shows one blow, once, and the rock goes round the same side on both

#### Scenario: Who comes later
- **GIVEN** one offline player whose crossing's looks are built after a rock struck
- **WHEN** they are drawn
- **THEN** no splash, no recoil and no splinter is shown

### Requirement: A broken vessel goes down in stages
A hull that a player sees break SHALL not be gone in a frame: the raft comes apart in two halves that go under from the break outward, a board snaps across, a boat and the car go down by one end, and La Vieja dives head first; the water boils where they went. Of a raft its planks and the sail's rag, of a board a plank and a rag, of a boat its planks come up and are carried astern; the car and the turtle leave nothing. While a raft can still be floated again, a tube, a plank and a log SHALL stay where it sank to say so, and when it is, it comes up out of the water in steps. The rules have already taken the deck away: no one can stand on, reach or take any of it. `CrossingWreck` tells when a hull broke and when the water closed over it (`broke_up`, `went_under`). One who comes later sees only what still floats. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's raft breaks
- **GIVEN** one offline player on a raft with a sail, all it needs to be floated again still possible
- **WHEN** its integrity comes to 0
- **THEN** its two halves part and are under within 2 s, bubbles rise, planks and the sail's rag drift astern and go under, and a tube, a plank and a log stay

#### Scenario: Floated again
- **GIVEN** that wreck
- **WHEN** the player lashes it together again
- **THEN** what floated is gone and the raft comes up from under the water in steps to where it rides

#### Scenario: Coming to a wreck
- **GIVEN** a raft that broke before a player joined
- **WHEN** they first see it
- **THEN** a tube, a plank and a log float there and nothing goes down again

### Requirement: The sail is cloth
A set sail SHALL be drawn as cloth in the air there is: its belly breathes by one or two whole pixels in a light air and is fuller in a wind, the whole cloth ripples from a squall's warning to the end of its blow, and it hangs narrow and still in a weather whose air stands still. Furling and setting SHALL take three steps, a sail that tears goes in shreds with bits of tarp blown to leeward, and torn rags stir. The yard sways a pixel against a heavy roll. The sail's picture is moved in pieces and never repainted, and which sail there is stays the crossing's to say; a change that happened before the player came is shown done. With "Reducir destellos" on the flying bits are left out. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's sail in a squall
- **GIVEN** one offline player on a raft with the sail set in a light air
- **WHEN** a squall is warned, the player furls the sail, and sets it again after the blow
- **THEN** it breathes, then ripples, then goes up to the yard in three steps, and comes down again in three

#### Scenario: No wind
- **GIVEN** one offline player on a raft with the sail set and the fog down
- **WHEN** 5 s go by
- **THEN** the sail hangs still, narrower than with a wind in it

### Requirement: The sargassum holds the vessel
While a mat of sargassum holds a hull, tufts of it SHALL hang at its bow and sides, caught one after another as the mat goes under, a step behind the hull as it rides; its wake is half as long and its bow makes no ripple. In the last moments of the hold the tufts let go one by one, pass under the hull and are left astern. How long it lasts is the crossing's own hold, read from the plan; a mat that goes by catches nothing. `CrossingWeed` tells the first catch and the last tuft gone (`caught`, `let_go`). With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's raft runs into weed
- **GIVEN** one offline player on a raft and a mat in its way
- **WHEN** it catches the raft and the crossing's hold runs out
- **THEN** six tufts hang on the raft within a second, its wake is short all the while, and they have all let go when the hold is over and the wake is whole again

#### Scenario: One that misses
- **GIVEN** one offline player on a raft and a mat clear of its sides
- **WHEN** it goes by
- **THEN** nothing hangs on the raft and its wake does not change

### Requirement: The gulls fly each their own way
The gulls that go along with a vessel SHALL each beat its wings at its own pace, glide between beats for its own time, and drift in a slow round about its place at its own height, so no two flap as one; each leaves a small shadow on the water. Every 12 to 20 s one of them SHALL go over the vessel to its other side in 1.5 s and stay there. All of it is each peer's own drawing: where a gull keeps station and what scares it do not depend on it, nothing is sent and no game die is rolled. With exactly 1 player, offline, it is the same.

#### Scenario: A lone rider watches the gulls
- **GIVEN** one offline player on a raft with three gulls beside it
- **WHEN** 30 s go by with no threat
- **THEN** the gulls' frames are seldom the same, each has glided, each stayed within 10 pixels of its place but for one or two that went over the raft and stayed on the other side
