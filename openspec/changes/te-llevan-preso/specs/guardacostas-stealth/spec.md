## MODIFIED Requirements

### Requirement: Capture staging
While `la_captura` plays, every peer SHALL stage it: black bars slide in at the top and bottom, fast and then settling, in whole pixels, and the run HUD hides all but the scene panel, the quick-chat wheel and the plates of what teammates say with it. It is one movement: while the bars come, the HUD thins away in four even steps over 0.2 s, the strip goes down as a copy, and the scene panel slides up 4 px into its place with the lower bar; at the end the bars, the panel and the HUD go back the same way. To everything that asks, a piece is hidden, or back, from the first frame, and each gets back the alpha it had. While a line is being written its speaker's portrait bobs one pixel, six times a second; it rests at a comma or a full stop and is still once the line is whole. The panel shows the speaker's 32×32 portrait, from the NPC's data, or for a player's plea that player's own figure, in the look they picked and their clothing colours. Each peer's view frames the boat that made the capture, whichever other boat sails by nearer, and its landing while its squad is ashore; the framed place is a place of the world, brought back towards this peer's own captive for as long as they would otherwise be out of the picture, and nothing that moves the player's body moves the view. A player who was dead before it sees the same: their own body, which nobody takes, does not hold the view. With no boat in sight the view stays. A capture by a cutter's ram at sea stands before the open sea instead, in the light of the hour, with that cutter (the guardacostas' or the American one) lying in the middle: the island the crossing left is not seen until the scene ends. The host tells every peer, and a joiner, which backdrop it is. A solo player sees the same staging.

#### Scenario: A solo player's capture is staged
- **GIVEN** a solo player caught by a soldier on the sandbar
- **WHEN** `la_captura` starts
- **THEN** the bars slide in, the meters, strip, marks and chips are hidden, the panel shows Rodríguez's portrait, and the view frames the docked boat and the beached dinghy

#### Scenario: The plea shows the pleader
- **GIVEN** a host and a client in a whole-party capture, the client's player pleading
- **WHEN** the plea line shows
- **THEN** both peers show the client's figure in its clothing colours as the portrait, with the client's name

#### Scenario: The HUD comes back
- **GIVEN** a solo player whose capture scene is playing
- **WHEN** the scene ends
- **THEN** the bars slide out and the run HUD shows again as before the scene

#### Scenario: Solo, rammed at sea
- **GIVEN** a solo player whose raft the American cutter rams
- **WHEN** Lieutenant Delgado's scene plays
- **THEN** behind it is the open sea with the white cutter, and no island and no other boat

#### Scenario: Solo, one movement
- **GIVEN** a solo player whose capture scene starts
- **WHEN** 0.2 s have passed
- **THEN** the meters were seen at three, two and one quarters and are gone, the panel is in its place, the bars are most of the way in, and no text of the scene came later than before

#### Scenario: Solo, the officer talks
- **GIVEN** a solo player reading Rodríguez's line as it is written
- **WHEN** the line reaches a full stop, and then its end
- **THEN** his portrait rests for a moment at the full stop, goes on, and is still at the end

#### Scenario: Solo, a picked look
- **GIVEN** exactly one offline player who picked a woman's body, caught by the coast guard
- **WHEN** a line of hers shows
- **THEN** its portrait is her figure, not the first seat's man

#### Scenario: Solo, seated in the dinghy
- **GIVEN** exactly one offline player led to a dinghy on the other side of the island from where they were caught
- **WHEN** the soldier seats them in it, and when the boat rows out with them
- **THEN** the view moves no faster than it was moving, and at every moment of the scene the captive, or the boat they sit in, is inside the picture

#### Scenario: Solo, two launches
- **GIVEN** exactly one offline player in the hands of one launch's squad, while a second launch sails by nearer to them
- **WHEN** the captain's scene plays
- **THEN** the view is on the first one and its landing, and does not go off with the second

#### Scenario: A dead friend sees it too
- **GIVEN** a host and a client, the client's player dead far inland
- **WHEN** the host's player, the last one free, is caught
- **THEN** the client's view goes to the boat and its landing, as the host's does

## ADDED Requirements

### Requirement: The arrest is seen to its end
While `la_captura` plays on an island, every peer SHALL go on drawing everybody whom it took out of play there. Whoever the guard caught is led on their rope to the dinghy, seated in it, rowed to the launch and seated on its deck; whoever was down or disconnected and is nobody's captive lies where they fell until the scene ends, and goes with the party as before. They are all out of play from the first frame as before: no meter, no AI, no save, no HUD and no count of who is alive or caught counts them, and nothing collides with them. Nothing speaks for them or names them where their body waits meanwhile: no spoken thought, no speech bubble, no name with its health strip and no arrow to them shows until they are in play again; what they say with the quick chat in the scene is read once, on its plate. The scene never waits for the row: a press hurries it on as before, and the pictures end with it. A friend whom a squad takes while the others play on SHALL be drawn in the dinghy until it is at the launch, and then on the launch's deck while it lies there, on every peer, however far behind the host's word that peer draws them; their own view turns to a teammate only then. When the guard sets a whole party down on the same island, the picture closes in the dark of a short fade and opens on the party standing on the landing beach.

#### Scenario: Solo, taken to the launch
- **GIVEN** exactly one offline player caught by a soldier on the cay
- **WHEN** the captain's scene plays and nothing is pressed
- **THEN** the player is drawn in every frame of it: walking on a rope to the dinghy, sitting in it, and sitting on the launch's deck, while `left_island` is true from the first

#### Scenario: Solo, hurried
- **GIVEN** exactly one offline player whose scene plays while they are still led over the sand
- **WHEN** they press through every line and say no
- **THEN** the scene ends as it does today and the party travels, with nobody left drawn on the beach behind it

#### Scenario: A friend is taken
- **GIVEN** a host who is free and a client whom the squad has seated in its dinghy
- **WHEN** the squad rows out
- **THEN** both peers see the client in the boat until it is at the launch, and the client's view turns to the host only after it, with a short fade

#### Scenario: The last one in, on their own screen
- **GIVEN** a client who is the last captive led to the dinghy, and whose screen still draws them a step from it when it pushes off
- **WHEN** the squad rows out
- **THEN** the client's screen shows them in the boat from that frame on, whichever side they came by

#### Scenario: A hurt friend leaves no name behind
- **GIVEN** a host who is free and a client with 70 health whom the squad has seated in its dinghy
- **WHEN** the squad rows out
- **THEN** the host sees the client's figure in the boat, and no name, no health strip, no bubble and no arrow on the beach

#### Scenario: Solo, a thirsty captive
- **GIVEN** exactly one offline player whose thirst falls under a step as they are caught
- **WHEN** the captain talks
- **THEN** no line of theirs shows over the beach

#### Scenario: Solo, set down a second time
- **GIVEN** exactly one offline player whom the captain lets go on the same island
- **WHEN** the scene ends
- **THEN** the picture goes dark, and opens on the player standing on the landing beach with nobody walking backwards through the bars

### Requirement: The launch waits for the scene
While `la_captura` plays, the boat that has anybody it caught SHALL stay where it lies on the host: its lap, its squall and its time to hand over a swimmer do not run. Every other boat, and the squad's own row, goes on. After the scene its rules go on from where they stopped. The solo rule is the same.

#### Scenario: Solo, a long scene
- **GIVEN** exactly one offline player caught, a launch docked with 5 s of its lap left, and a scene that lasts 60 s
- **WHEN** the scene is read to its end without a press
- **THEN** the launch is still in sight at the end of it

#### Scenario: Solo, no scene
- **GIVEN** exactly one offline player who gets away
- **WHEN** nothing is played
- **THEN** the launch sails on with its lap as before
