## ADDED Requirements

### Requirement: Ya tienes expediente
With Ya tienes expediente a run SHALL begin with one photo on file, the one on the ID card, and SHALL get one more when the plane or the drone sees somebody ("The plane takes pictures", "The drone takes pictures"). Photos are the party's, not one player's, and each camera SHALL hold one of them at the most until a crossing spends it: a second one by the same camera says how they came out and adds none. A crossing that is not the last SHALL spend every photo there is as it is launched ("A cutter for each photo"). The prompt of every way off the island, but on the last, SHALL say how many there are, and nothing when there are none. A run put down SHALL keep them, and so does an island begun again. Every run has a file number, worked out from the run's number, between 1000 and 9999.

It does not go with Operativo nacional, which has the same answer (hide), nor with Temporada ciclónica, whose squalls keep planes, drones and cutters in. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first crossing
- **GIVEN** one offline player with Ya tienes expediente on island 1 with the raft ready
- **WHEN** they look at it and launch
- **THEN** the prompt says "Tienen tu foto del carné.", the Cuban cutter comes on that crossing, and with everybody aboard tied it passes by

#### Scenario: Solo, put down and gone on with
- **GIVEN** one offline player photographed by the plane on island 3 who saves and leaves
- **WHEN** they go on with the run the next day
- **THEN** the launch prompt says there is one photo, and the next crossing meets an American cutter

#### Scenario: Solo, twice by the same plane
- **GIVEN** one offline player with a photo of the plane's, set down on island 3 after an arrest
- **WHEN** the plane takes another
- **THEN** the row says how they came out and that they already had one, and the prompt still says 1

#### Scenario: Solo, the last crossing
- **GIVEN** the same player on the last bar
- **WHEN** they launch
- **THEN** the crossing is the one it would have been without the medida

### Requirement: The plane takes pictures
It is the exception to "The patrol plane", "What the plane sees" and "The box" (`island-generation`) and, for the plane, to "What a heading says of the island" (`journey`). With this medida the plane SHALL come on every island its bands fit, from island 3 on, once in each stay, as soon as it is day and the weather lets it, at its moment after the landing. No roll is asked, one visit does not keep it from the next island, and neither does a heading that sells the plane; such a heading never reads as spent. It SHALL make one pass, heard as long before as today, over a player who is out on the island. It SHALL see within 11 tiles (data) whoever today's plane would see for its spot time, or a fire that is lit. What it sees is one photo: it drops no box, sets nothing that today's plane sets, and goes. The photo, the plane's and the drone's, SHALL be seen as one and never as a shot: one blink under the camera, and round whoever is in it the corners of a camera's screen, that end as the white border of a print. Its lines SHALL say how the photo came out, to whoever is in it, and to the others who is.

A lit fire, for the plane and for the drone, is one that a player of the run laid. Somebody else's signal fire, scrub that smokes, a lamp, a torch, a stick in a hand and the raft's stove and lamp are nobody's photo; when the neighbor's fire is all there was, the row SHALL say so. With exactly 1 player, offline, the same.

#### Scenario: Solo, in the open
- **GIVEN** one offline player on a reef by day with the card's photo spent on the first crossing
- **WHEN** the plane passes and they stand on the sand
- **THEN** there is one photo on file, no box falls, and the row says how they came out

#### Scenario: Solo, under something
- **GIVEN** the same player who hears it and crouches in the scrub, with no fire lit
- **WHEN** it passes over
- **THEN** there is no photo, and the row says that it took a picture of the sand

#### Scenario: Solo, the pot gives them away
- **GIVEN** one offline player under a roof with a fire of theirs lit eight tiles away
- **WHEN** the plane passes over them
- **THEN** there is one photo, and the row says it is the fire's

#### Scenario: Solo, the neighbor's fire
- **GIVEN** one offline player with Ni un fósforo too, in the scrub, their own fire out and the neighbor's burning
- **WHEN** the plane passes over both
- **THEN** there is no photo, and the row says that the file is the neighbor's

#### Scenario: Solo, landed by night
- **GIVEN** one offline player who lands on island 3 at night and stays until the morning
- **WHEN** the day begins
- **THEN** the plane comes within its moment, once, and not again in that stay

### Requirement: The drone takes pictures
It is the exception to "The drone over the far islands" (`island-generation`). With this medida the drone SHALL come on island 2 and on every island of the mid and the far band, by night only, once in each stay, at its moment after the landing or after dark, and not on the last bar nor on the buoy. Its moment SHALL wait while the plane is there, and while a raid is warned or out. It flies as today, with one turn over the place in 12 s (data) in the place of 18. It SHALL take one photo of whoever it has in the open within its sight for 1 s (data) together, or of a lit fire, and go on its way. Whoever is hidden, under a roof, in a dry pit, swimming or under the water is not in the open; whoever wades is. It cannot be waved at and brings no fisherman.

In the place of the wave the prompt SHALL offer to pose, from the moment the drone is heard and at any distance, to whoever is in the open, until their photo is taken. It has no length of its own: whoever is holding it as the photo is taken SHALL get 5 of Ánimo. With two or more on the island, when every living player there is in the photo and poses, each SHALL get 10, and the row says it is a group photo.

Whoever sleeps in the open SHALL be woken as it comes, and so SHALL whoever sleeps under a roof with a lit fire within its sight of them; under a roof with none, nobody is. With exactly 1 player, offline, the same, and posing gives its 5.

#### Scenario: Solo, asleep by the fire
- **GIVEN** one offline player asleep on the sand beside their fire on island 4
- **WHEN** the drone comes
- **THEN** they wake with the line about the buzzing, and have the seconds it takes to arrive to put the fire out and get under the scrub

#### Scenario: Solo, posing
- **GIVEN** one offline player in the open who holds the prompt from the moment they hear the drone
- **WHEN** it has had them for one second
- **THEN** there is one photo more on file, 5 more of Ánimo, and the row says they came out well

#### Scenario: Solo, in the water
- **GIVEN** the same player with no fire lit, who swims out as it comes
- **WHEN** it has circled its 12 s over them, head up or not
- **THEN** it leaves with no photo

#### Scenario: Solo, crabs and drone
- **GIVEN** one offline player with La venganza del cangrejo too, on island 4 at dark
- **WHEN** the raid is warned at the drone's moment
- **THEN** the drone comes after the crabs have gone home

#### Scenario: Four in one picture
- **GIVEN** four players in the open, three of them posing
- **WHEN** the photo is taken
- **THEN** the three get 5 of Ánimo each, and all four read whose photo it is; had the fourth posed too, 10 each

### Requirement: A cutter for each photo
It is the exception to "The American cutter", "The radio brings the cutter" and "The cutter closes the coast" (`crossing`), and, with two, to "The cutter's sweep", "The cutter's chase and ram" and "What was read is what comes"; and, in the wave behind what a cutter pushes, to "Crossing rocks and debris look" (`art-pass`), whose foam is never white. With this medida a crossing that is not the last SHALL meet: with no photo of the plane's or the drone's, the Cuban cutter, if it is the first of the run (the card's photo) or if anything brings it today; with one, the American one in its place, as today; with two, two American ones. The two are never of different countries, and a report that called the Cuban one is spent all the same.

With one it is today's beat: the window, the sweep, the chase, tying down, the dark side. With two, both SHALL sweep in the same window, one from each side, so that no lane is dark: whoever is tied is not seen, as today, and a raft that is seen is reached. Where the vessel has no lash point (the board, a swim) only one SHALL come, and on the board the row SHALL say so; every other vessel can have two, under tow or motor too. A squall keeps them in port as today, and a crossing too short for them opens with a row that says so; the photos are spent.

The sea SHALL not be cleared for them. Driftwood that falls inside the window SHALL stay where it was. Rocks, sharks, swells and waterspouts that fall inside it SHALL come at the nearest free time outside it, or else in the place of a plain piece that one can pick up; what fits nowhere is left out. A free time is as far from every other beat as the plan asks of any two, after the calm start, before the reef and outside a squall's blow; a beat keeps its kind and its lane, and the bottle, the bale and the encounters stay. And each cutter SHALL push one piece of driftwood ahead of it, that comes down the raft's own line (lane 0, where the current takes it back whenever nobody paddles), while the light sweeps, and does what any does. So paddling for the dark also gets one out of its way, and tying down does not. The host plans it once and sends it. It SHALL be told from the driftwood that was already there: another log, on the front of a white wave up to 48 px wide that hits nothing.

While fog takes the light, as today, no beam shines, nobody is seen and a chase is lost at its end; and no piece is pushed: one that has not come into sight by then stays away for good, and one that has goes on.

While a beam lies on the vessel, every peer SHALL see the open eye over each living rider who is loose and the closed one over each who is tied, placed as "Hidden mark" (`inventory-hud`) places its own. The interact prompt stays in its place under the hull (`inventory-hud`, "The prompt never covers a player"), under the beam too, for there it covers no eye; the hole's own (`balsa-de-segunda-mano`) stays 32 px under the deck's middle. Nobody may take the cutters for ships that shoot: what shines SHALL be a cone of light with no line in it, and with a photo on file somebody SHALL stand on the bow with the photo held up over the rail, at night in its own colours, where neither the crossing's strip nor its words cover it once the chase has closed in.

The lines of `lines.md` SHALL come before today's, which fill in for the rest. What a capture by either costs and gives is as today. With exactly 1 player, offline, the same.

#### Scenario: Solo, two photos
- **GIVEN** one offline player photographed by the plane and the drone on island 4
- **WHEN** they cross to island 5 on the raft
- **THEN** two American cutters come at once, one from each side; tied to the mast for the ten seconds of the sweep the player is not seen, and two pieces of driftwood hit the raft

#### Scenario: Solo, one photo and the paddle
- **GIVEN** one offline player with one photo who paddles four tiles to the dark side as the cutter is called, and holds the raft there
- **WHEN** the light sweeps
- **THEN** they are not seen, and the piece it pushes goes by in the lane they left

#### Scenario: Solo, seen between two
- **GIVEN** two photos and the player loose at the paddle as both lights cross
- **WHEN** they have been lit for the spot time
- **THEN** there is no dark side to paddle to, and after the chase they are taken aboard, to the island before the one they left, with what a capture by the Americans gives today

#### Scenario: Solo, am I tied already
- **GIVEN** one offline player at the paddle with a cutter's light on the raft
- **WHEN** they finish tying down with the light still there
- **THEN** the open eye over them has become the closed one, and it goes with the light

#### Scenario: Four aboard, who is loose
- **GIVEN** two photos and four aboard at night, three of them tied
- **WHEN** both lights cross on the raft
- **THEN** all four see three closed eyes and one open, over the one who is loose

#### Scenario: Solo, two photos and fog
- **GIVEN** one offline player with two photos on a raft, in fog that comes before the cutters and stays
- **WHEN** the ten seconds of the sweep go by with the player loose
- **THEN** the two come and no light shines, the player is not seen, no piece is pushed, and both photos are spent

#### Scenario: Solo, fog in the chase
- **GIVEN** the same player seen by both, the second piece not yet in sight
- **WHEN** fog comes in before the chase ends
- **THEN** both lose the raft at its end, nobody is taken aboard, and the second piece does not come

#### Scenario: Solo, a photo and a report
- **GIVEN** one offline player at the lighthouse, reported by the launch of six o'clock and photographed by the plane
- **WHEN** they cross
- **THEN** one cutter comes, the American, and on the crossing after that none is left over

#### Scenario: Solo, the sea has its rocks
- **GIVEN** 1,000 numbers of a crossing with one photo
- **WHEN** each is planned with the medida and without any cutter
- **THEN** the two have the same rocks, driftwood, sharks and swells but for what fits nowhere and for the piece the cutter pushes, no rock, shark nor swell is inside the window, and what was outside it is where it was, but for the plain pieces that gave their place

#### Scenario: Solo, on a surfboard
- **GIVEN** one offline player with two photos who leaves island 5 on a board
- **WHEN** the window comes
- **THEN** one cutter comes, the row says that one will do, and paddling to the dark side saves them as today
