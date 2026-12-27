## MODIFIED Requirements

### Requirement: Taken captives
When the squad leaves with captives, or the cutter rams a vessel, while a free player is left, each captive SHALL be taken: out of play like a rider waiting on the next shore (unhurt, meters frozen, their body unseen where it waits), with every item gone except keepsakes, and with their secret items laid on the landing beach (for a rammed rider, the beach of the island they left). They are drawn only in the guard's boat that has them, for as long as it is in sight ("The arrest is seen to its end"); whoever is rammed at sea, or taken with no dinghy out, is out of the picture at once. A taken captive has left the island for Split parties. A player a squad rowed away SHALL be set ashore again on that island 60 s later (data), on every peer: on a landing cell nobody stands on, in play and free, with the bag they were left, thirst at least 70 and hunger at least 50 (data), and, the first time that player is set ashore on that island, a jabita of 2 milordos and 1 compote (data). The host waits past that time while no free, connected player is on the island, while a squad is out or a raid is warned or marching there, and while the taken player is disconnected. The others read that they were taken, also one who is being rowed away with them; from when their view turns to a teammate until they are back their own HUD counts the time left; when they are back, everybody reads it. If the party leaves first they land with it on the next island loaded, as a rammed rider always does, and they join a later whole-party capture. No landing SHALL leave a player captive. Solo never gets here: a lone rider rammed is a whole-party capture. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: Taken, and back on the next island
- **GIVEN** a host and a client, the client's player taken with a knife, 2 rope and the Foto de la familia keepsake
- **WHEN** the host's player crosses to the coast cay within those 60 s
- **THEN** both players land on the coast cay, and the client's player holds only the Foto

#### Scenario: The compass stays behind
- **GIVEN** a host and a client, the client's player sitting captive with the broken compass
- **WHEN** the squad leaves and takes them
- **THEN** the compass lies on the landing beach on the host, and every peer sees it there

#### Scenario: The island empties
- **GIVEN** a 2-player run whose first player waits on the coast cay's shore, and whose second player is taken on the sandbar
- **WHEN** the squad has left
- **THEN** the coast cay loads, and both players land on it

#### Scenario: Rammed while a teammate is ashore
- **GIVEN** a host and a client, the client's player rammed with rope and the broken compass while the host's player is on the island
- **WHEN** the host's player later crosses
- **THEN** no scene played at the ram, the compass was laid on the beach left behind, and the client's player lands on the next island free, without the rope

#### Scenario: No gas for the transfer
- **GIVEN** a host and a client, the client's player rowed away with 2 rope 60 s ago, the host's player on their feet on the island and no squad out
- **WHEN** the time is up
- **THEN** both peers show the client's player on the landing beach, in play, without the rope and with 2 milordos and a compote, and both read that they are back

#### Scenario: One jabita an island
- **GIVEN** a player who has been set ashore once on this island
- **WHEN** they are rowed away and set ashore there again
- **THEN** they come back with an empty bag; on another island they are given a jabita again

#### Scenario: Nobody to come back to
- **GIVEN** a 3-player run on one island: one player waits on the next shore, one is downed, and one was rowed away more than 60 s ago
- **WHEN** nothing changes
- **THEN** the player rowed away stays out of play, and is set ashore once the downed player is back on their feet

#### Scenario: One player alone
- **GIVEN** a solo run
- **WHEN** a soldier captures the player
- **THEN** it is a whole-party capture and `la_captura` plays, and nobody is rowed away or waits

#### Scenario: Taken, and seen only in the boat
- **GIVEN** a host who is free and a client whom the squad has seated in its dinghy
- **WHEN** the squad rows out
- **THEN** the client is unhurt and their meters stand still, nobody is drawn on the landing, and both peers see them in the dinghy and then on the launch's deck, until it sails out of sight

#### Scenario: Two taken together
- **GIVEN** a host who is free and two clients seated in one dinghy
- **WHEN** the squad rows out with both
- **THEN** each of the two reads on the way that the other was taken, and their HUD counts the time left once their view has turned to the host

#### Scenario: Down when they were taken
- **GIVEN** a host who is free and a client who went down in the beached dinghy a second ago
- **WHEN** the squad rows out with them
- **THEN** no arrow over the landing sends the host there

### Requirement: Capture staging
While `la_captura` plays, every peer SHALL stage it: black bars slide in at the top and bottom, fast and then settling, in whole pixels, and the run HUD hides all but the scene panel, the quick-chat wheel and the plates of what teammates say with it. It is one movement: while the bars come, the HUD thins away in four even steps over 0.2 s, the strip goes down as a copy, and the scene panel slides up 4 px into its place with the lower bar; at the end the bars, the panel and the HUD go back the same way. To everything that asks, a piece is hidden, or back, from the first frame, and each gets back the alpha it had. While a line is being written its speaker's portrait bobs one pixel, six times a second; it rests at a comma or a full stop and is still once the line is whole. The panel shows the speaker's 32×32 portrait, from the NPC's data, or for a player's plea that player's own figure, in the look they picked and their clothing colours. Each peer's view frames the boat that made the capture, whichever other boat sails by nearer, and its landing while its squad is ashore; the framed place is a place of the world, brought back towards this peer's own captive for as long as they would otherwise be out of the picture, and nothing that moves the player's body moves the view. Only a captive holds the view: whoever was dead before it, or is down and nobody's captive, sees the boat and the captives, wherever their own body lies. The boat that made the capture is the one that has somebody: the one this player sits in before any other, then the one whose squad has somebody, then the one with somebody on its deck, and only then one whose squad is out with nobody. A peer that hears who was caught, or that it was its own player, after the scene has begun SHALL see the view go over from where it is, without a jump. With no boat in sight the view stays. A capture by a cutter's ram at sea stands before the open sea instead, in the light of the hour, with that cutter (the guardacostas' or the American one) lying in the middle: the island the crossing left is not seen until the scene ends. The host tells every peer, and a joiner, which backdrop it is. A solo player sees the same staging.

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

#### Scenario: A friend who is down sees it too
- **GIVEN** a host and a client, the client's player down far inland and nobody's captive
- **WHEN** the host's player, the last one free, is caught on the beach
- **THEN** the client's view goes to the boat and its landing, and not to the place where they lie

#### Scenario: Two launches, and a dead friend
- **GIVEN** a host and a client, the client's player dead, one launch's squad ashore with nobody in its hands
- **WHEN** a second launch hauls the host's player, the last one free, out of the water
- **THEN** both peers' views are on the second launch

#### Scenario: Solo, told late
- **GIVEN** exactly one offline player far from the boat, and a view that has gone to the boat before it is known that they are its captive
- **WHEN** it is known
- **THEN** the view goes back towards them step by step, and never jumps

### Requirement: The launch waits for the scene
While `la_captura` plays before an island, the boat that has anybody it caught SHALL lie still where it is, on every peer's screen: its lap, its squall and its time to hand over a swimmer do not run, and it, its light and whoever sits on its deck do not move there. It has whoever its squad leads, seats or rows out, whoever it hauled aboard, and whoever it took before the scene, for as long as they sit on its deck: until it is out of sight or they are set ashore. Every other boat, and the squad's own row, goes on, and is seen to on every peer. After the scene its rules go on from where they stopped, and a boat that comes round again waits for nobody it took on an earlier lap. The solo rule is the same.

#### Scenario: Solo, a long scene
- **GIVEN** exactly one offline player caught, a launch docked with 5 s of its lap left, and a scene that lasts 60 s
- **WHEN** the scene is read to its end without a press
- **THEN** the launch is still in sight at the end of it

#### Scenario: Solo, no scene
- **GIVEN** exactly one offline player who gets away
- **WHEN** nothing is played
- **THEN** the launch sails on with its lap as before

#### Scenario: A guest reads slowly
- **GIVEN** a host and a client, both caught and sat on the launch's deck
- **WHEN** the scene goes on for a minute
- **THEN** on both screens the launch lies at the same place all the while, with both of them on its deck, and its light does not go round

#### Scenario: A friend taken before
- **GIVEN** a host and a client, the client rowed out to the launch, or hauled out of the water by it, while the host was free, and the launch on its lap with them on its deck
- **WHEN** the host goes down or dies, and the captain's scene plays
- **THEN** the launch lies where it is till the scene ends, in a squall too

#### Scenario: Another boat
- **GIVEN** a scene about one of an island's two launches
- **WHEN** the other is on its lap
- **THEN** it sails on, and a client sees it where the host has it

## ADDED Requirements

### Requirement: Whoever the squad took is in its boat for every peer
A peer that joins, or comes back, while the guard has somebody SHALL see them where the others do, from the first pictures in which it draws the boat: seated in the dinghy that is on its way out, or on the launch's deck, captives of the scene that plays and friends taken while the others play on alike. Nobody SHALL be left standing on the landing meanwhile, or be shown in a boat other than the one whose squad set them down there. Where players stole the dinghy, and the squad goes aboard with no row, the captives of the scene sit on the deck as well. Two things a joiner is not told and does not see: whoever is only down in the scene, and a swimmer handed over before it joined. Nothing new is sent. Alone and offline nobody joins, and the lone captive is seated by their own peer as before.

#### Scenario: Joining while they are rowed
- **GIVEN** a host alone, caught, whose scene plays while the dinghy is half way to the launch
- **WHEN** a client joins
- **THEN** the client sees the host's figure sit in the dinghy, nobody on the landing, and then the figure climb over to the launch's deck

#### Scenario: Joining when they are aboard
- **GIVEN** the same scene, the captive on the launch's deck
- **WHEN** another client joins
- **THEN** it sees them sit there at once, and the launch lie still with them

#### Scenario: Joining while a friend is taken
- **GIVEN** a host who is free, a client whom the squad is rowing out, and no scene
- **WHEN** a third player joins
- **THEN** they see the client in the dinghy, then on the deck until the launch is out of sight, and on its next lap nobody

#### Scenario: Two launches off one beach
- **GIVEN** two launches whose squads have used the same landing, and a captive whom one of them rowed out
- **WHEN** a player joins
- **THEN** the captive sits on that one's deck, and nobody on the other's

#### Scenario: Solo, nobody joins
- **GIVEN** exactly one offline player, caught
- **WHEN** the squad rows out with them
- **THEN** they sit in the dinghy and then on the deck, one figure in one boat
