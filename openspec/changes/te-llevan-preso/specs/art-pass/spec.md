## MODIFIED Requirements

### Requirement: The squad comes ashore in its boat
While a squad's dinghy is on its way, every peer SHALL draw the squad in it, a figure a soldier, in the looks the soldiers will have: seated and pulling with the oars over water, out of it and hauling it over dry sand, with sand flying at the stern. The soldiers who come ashore SHALL be drawn stepping from the boat's side to their own places. When the boat leaves, each soldier SHALL walk round the hull, never through it, to a place of their own at its side and wait there; they haul it to the water with its bow where it lay, get in one after another and row it out, the way they came out, backwards. No soldier is drawn standing in the hull while it lies on the sand, and none is drawn in two places or in none. A dinghy players stole is still drawn nowhere.

#### Scenario: A solo player watches them land
- **GIVEN** one offline player whose spot brings a squad
- **WHEN** the dinghy comes in, reaches the sand and lands
- **THEN** three soldiers row it, then haul it up the beach, then walk away from its side, and at no moment is the boat empty or does a soldier appear from nowhere

#### Scenario: Solo, they leave
- **GIVEN** exactly one offline player who watches a squad come back to its boat
- **WHEN** the last soldier is there and the boat rows out
- **THEN** each of the three stands at the hull's side, hauls it from there and then sits down in it, and from one frame to the next none of them, nor the bow, jumps

### Requirement: Captives are led on their feet
A captive who is not downed SHALL be drawn on every peer standing and walking with their hands before them, never as a body dragged on its back, with a rope from their hands to the soldier who leads them, and sitting in the squad's boat while they are held in it. The rope goes when they are freed or sit in the boat, and stays while a squad that leaves takes them there. It is drawn from the soldier who leads them for whoever is caught, while the captain's scene plays as well.

#### Scenario: A solo player is caught
- **GIVEN** one offline player in good health whom a soldier catches
- **WHEN** the soldier leads them to the boat
- **THEN** they walk behind it on a rope with their hands tied, and sit down in the boat

#### Scenario: A client sees the captive
- **GIVEN** a host and a client, the client's player caught
- **WHEN** both draw them
- **THEN** both show them on their feet with their hands tied, until they are freed

#### Scenario: Solo, while the captain talks
- **GIVEN** exactly one offline player whose capture scene has started
- **WHEN** the soldier leads them over the sand under it
- **THEN** they are drawn on their feet, on the rope, a step behind the soldier, to the boat

## ADDED Requirements

### Requirement: Whoever is in a guard's boat sits in it
Whoever is in the squad's dinghy or on the launch's deck, a captive or a swimmer hauled aboard, SHALL be drawn on every peer as a figure in the boat's own drawing, in their own look and clothing colours: over the hull and behind its near side, moving with it to the pixel, seated. A swimmer the launch pulls out of the sea SHALL be seen lifted over its side from where they swam, in at least three pictures, and then sit. The boat never opens round them, as it does for whoever is hidden behind it; once they have nothing more to do with it, or it is gone, pictures open round them again as round anybody. It is drawing only.

#### Scenario: Solo, in the dinghy
- **GIVEN** exactly one offline player seated in the beached dinghy
- **WHEN** the frame is drawn
- **THEN** the hull has no hole, the player sits over it and behind its near side, and their own body is not drawn a second time

#### Scenario: Solo, hurried off beside the hull
- **GIVEN** exactly one offline player on the rope beside the beached dinghy, not in it yet
- **WHEN** the scene is hurried to its end and the party lands on the next island
- **THEN** they are seen through a house they walk behind there

#### Scenario: Solo, hauled aboard
- **GIVEN** exactly one offline player whom the launch hauls out of the water
- **WHEN** it has them
- **THEN** they are lifted from the water over its side, sit on its deck, and do not walk on the spot while it sails

#### Scenario: A client sees the same
- **GIVEN** a host and a client, the client's player hauled aboard
- **WHEN** both draw the boat
- **THEN** both show the client's figure on the deck in the client's colours

### Requirement: The launch comes from the open sea
When a patrol boat begins its lap, ends it, or is sent home, every peer that watches SHALL draw it sail in from the open sea or out to it, over one to two seconds, in whole pixels and even steps, with its lamp and its light on the water. The boat's rule does not change: it is at its place when its lap begins, its light catches nobody on its way, and it is out of play from the instant it leaves. A launch that a raft's start calls from out of sight is at its place by its rule at once, and SHALL be drawn sailing in to it all the same, its dinghy coming with it at its side and showing no sooner than it. A peer that first sees a boat already there draws it there. Its dinghy SHALL be let down at the side of its hull that looks to the beach and be taken up there again, and be at the landing when it always was.

#### Scenario: Solo, it comes and goes
- **GIVEN** exactly one offline player on the beach, looking at the sea where the launch's lap begins
- **WHEN** the lap begins, and when it ends
- **THEN** the launch is seen to sail in and to sail out, and from one frame to the next it is never simply there or gone

#### Scenario: Solo, called by a raft
- **GIVEN** exactly one offline player on the beach by day, the launch away
- **WHEN** it sees them start the raft, and docks
- **THEN** it is seen to sail in from the open sea with its dinghy beside it, and the squad lands when it always did

#### Scenario: Solo, a squall
- **GIVEN** exactly one offline player who watches the launch as a squall breaks
- **WHEN** its captain calls everybody back and it goes home
- **THEN** it sails out to the open sea with its light, and its rule is out of sight from the instant it was before

#### Scenario: Solo, the dinghy goes down
- **GIVEN** exactly one offline player whose fire brings a squad
- **WHEN** the launch lowers its dinghy
- **THEN** it shows beside the hull, whole and dry, and rows from there

### Requirement: Soldiers stand in the water they are in
Every peer SHALL draw a shore soldier, the squad's crew at its boat, and a captive led on their feet, sunk to the depth of the water where they stand, by the same rule as a player: wading in the shallows, swimming where it is deep, a ring on the water round them and no shadow on it. It is drawing only.

#### Scenario: Solo, the bar under water
- **GIVEN** exactly one offline player on a sandbar that a spring tide has covered, with a squad ashore
- **WHEN** a soldier crosses the shallows
- **THEN** its legs are under the water, a ring goes with it and it throws no shadow; on dry sand it stands on its shadow as before

#### Scenario: Solo, led through the high water
- **GIVEN** exactly one offline player, caught while the tide covers the sand
- **WHEN** the soldier leads them to the dinghy
- **THEN** they go through the water as deep as the soldier does, and never on top of it
