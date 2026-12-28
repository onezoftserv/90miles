## MODIFIED Requirements

### Requirement: The squad comes ashore in its boat
While a squad's dinghy is on its way, every peer SHALL draw the squad in it, a figure a soldier, in the looks the soldiers will have: seated and pulling with the oars over water, out of it and hauling it over dry sand, with sand flying at the stern. The soldiers who come ashore SHALL be drawn stepping from the boat's side to their own places. When the boat leaves, each soldier SHALL walk round the hull, never through it, to a place of their own at its side and wait there; they haul it to the water with its bow where it lay, get in one after another and row it out, the way they came out, backwards. Where the tide has covered the landing meanwhile they get in the same way, one after another, from where each of them stood. No soldier is drawn standing in the hull while it lies on the sand, and none is drawn in two places or in none. A dinghy players stole is still drawn nowhere.

#### Scenario: A solo player watches them land
- **GIVEN** one offline player whose spot brings a squad
- **WHEN** the dinghy comes in, reaches the sand and lands
- **THEN** three soldiers row it, then haul it up the beach, then walk away from its side, and at no moment is the boat empty or does a soldier appear from nowhere

#### Scenario: Solo, they leave
- **GIVEN** exactly one offline player who watches a squad come back to its boat
- **WHEN** the last soldier is there and the boat rows out
- **THEN** each of the three stands at the hull's side, hauls it from there and then sits down in it, and from one frame to the next none of them, nor the bow, jumps

#### Scenario: Solo, the tide has come up
- **GIVEN** exactly one offline player who watches a squad whose landing the sea has covered since it came
- **WHEN** the squad leaves
- **THEN** the three get in one after another from the places where they stood at the hull, and from one frame to the next none of them jumps

### Requirement: Captives are led on their feet
A captive who is not downed SHALL be drawn on every peer standing and walking with their hands before them, never as a body dragged on its back, with a rope from their hands to the hand of the soldier who leads them, and sitting in the squad's boat while they are held in it. Whichever way they are led, down the picture as well, the figure SHALL be drawn so far from the soldier, behind him on the way or to one side of him, that he hides neither them nor the rope, in whole pixels and even steps, on the same side on every peer that saw the way so far; let go, it goes back to their own place, which the rules never moved. The rope goes when they are freed or sit in the boat, and stays while a squad that leaves takes them there. It is drawn from the soldier who leads them for whoever is caught, while the captain's scene plays as well.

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

#### Scenario: Solo, led down the beach
- **GIVEN** exactly one offline player who was caught north of the landing
- **WHEN** the soldier leads them south to the boat, toward the bottom of the picture
- **THEN** their face, their tied hands and the rope are seen all the way, the mark of the rope is over their head and not over his, and from one frame to the next the figure never jumps

#### Scenario: A guest is led
- **GIVEN** a host and a client, the client's player led down the picture
- **WHEN** both draw them
- **THEN** they are on the same side of the soldier on both screens

### Requirement: Whoever is in a guard's boat sits in it
Whoever is in the squad's dinghy or on the launch's deck, a captive or a swimmer hauled aboard, SHALL be drawn on every peer as a figure in the boat's own drawing, in their own look and clothing colours: over the hull and behind its near side, moving with it to the pixel, seated. A swimmer the launch pulls out of the sea SHALL be seen lifted over its side from where they swam, in at least three pictures, and then sit. On every peer that has them seated, whoever is freed from the beached dinghy SHALL get out over a side of its hull in the steps the squad gets in by, a dry side when there is one and one where nobody stands (whoever sits in the boat stands on neither), whoever is down lifted over it as they sat, their eyes shut, and be drawn standing beside it for as long as their place is in it; when they walk they go round the hull to their own place, never through it, and from one frame to the next they never jump, also when they run off in the instant they are freed. Caught again beside it, they get in from where they stand. Whoever is in a boat keeps their place in it for as long as they are there, whoever else gets out. If the boat goes meanwhile they are at their own place. The boat never opens round them, as it does for whoever is hidden behind it; once they are clear of it, or it is gone, pictures open round them again as round anybody. It is drawing only.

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

#### Scenario: Solo, freed in the dinghy
- **GIVEN** exactly one offline player seated in the beached dinghy, with dry sand on one side of it
- **WHEN** they are freed, stand still, and then walk off past the other side
- **THEN** they climb out over the dry side in several pictures, stand beside the hull with their own figure whole, go round it as they walk, and at no moment has the hull a hole

#### Scenario: Solo, off at once
- **GIVEN** exactly one offline player seated in the beached dinghy
- **WHEN** they are freed and run off from that very instant, to whichever side
- **THEN** they climb out over the side they began to, go round the hull when it lies between, are with their own place in a second or so, and from one frame to the next never jump

#### Scenario: Solo, caught again beside it
- **GIVEN** exactly one offline player who was freed from the beached dinghy and stands beside it
- **WHEN** they are caught there again
- **THEN** they climb back in from where they stand, on their feet or down, and sit in it once

#### Scenario: Two captives in one boat
- **GIVEN** a host and a client, both seated in the dinghy, or both on the launch's deck
- **WHEN** one of them is freed, and caught again
- **THEN** on both screens the other stays where they sit all the while, and nobody sits on anybody

#### Scenario: Freed by a friend
- **GIVEN** a host and a client, either of them seated in the dinghy
- **WHEN** they are freed
- **THEN** both screens show them climb out over the same side

### Requirement: The launch comes from the open sea
When a patrol boat begins its lap, ends it, or is sent home, every peer that watches SHALL draw it sail in from the open sea or out to it, over one to two seconds, in whole pixels and even steps, with its lamp and its light on the water. The boat's rule does not change: it is at its place when its lap begins, its light catches nobody on its way, and it is out of play from the instant it leaves. A launch that a raft's start calls from out of sight is at its place by its rule at once, and SHALL be drawn sailing in to it all the same, its dinghy coming with it at its side and showing no sooner than it. A peer that first sees a boat already there draws it there. Its dinghy SHALL be let down at a side of its hull, be taken up there again, and be at the landing when it always was. On neither way does it go through the launch: with the hull between them and the beach they row round an end of it, by the shortest way over water, whatever the tide is as one looks, out the way they came in, and a peer that first sees the dinghy half way sees it on that same way.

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

#### Scenario: Solo, a beach north of the launch
- **GIVEN** exactly one offline player on a beach whose launch lies off it to the south
- **WHEN** its dinghy brings the squad in and takes it back, with the player in it or not
- **THEN** it rows round an end of the launch both times, and nobody in it is ever hidden by the hull or drawn on its deck before they climb aboard

#### Scenario: A guest looks up half way
- **GIVEN** a host and a client who first sees the dinghy in the middle of its way
- **WHEN** both draw it
- **THEN** it is at the same place on both, its bow to the same side

### Requirement: What is over a figure goes where the figure is
What is written or marked over a player (the name tag, a speech bubble and its tail, the change floats, the marks over the head, the dots of one who sees what is not there, the chevron over one who is down, a prompt over them) SHALL stand over the figure as it is drawn, not over its place in the rules, wherever the two part: dragged, on the way over the side and back, held on to a hull, led on a rope, in a guard's boat or beside it, or swimming beside a hull whose picture is wider than its deck. What is written or marked over a creature (the scrap and the marks of a note, the window of a call) SHALL go with its figure by the same rule: over a soldier at the side of his boat, not over the middle of its hull. The rock of the sea is left out, so no words go up and down with it. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, beside the raft
- **GIVEN** one offline player in the water against the raft's side, drawn 12 px or more off their place
- **WHEN** they say something
- **THEN** the bubble's tail points at their head and not at the planks

#### Scenario: Solo, a soldier waits at the dinghy
- **GIVEN** exactly one offline player in hiding who watches a soldier stand at the side of the beached dinghy
- **WHEN** they take notes of him, and when he calls out
- **THEN** the scrap, the mark of his note and the tail of his window are over him, and nothing hangs over whoever sits in the boat
