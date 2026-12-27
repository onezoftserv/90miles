## MODIFIED Requirements

### Requirement: A crab has the music of the beach
A dead player who walks as a crab is ashore, beside somebody who stayed, whomever they had watched before. For them the run's tunes, the danger, the patrol's march, the beds of the sea and the weather, the place beds (the surf, the growth, the lagoon and each ground's own), the island's fires, nightfall, hurricane and lightning, the camp's radio, a Músico's song and the motors SHALL be those of the island, and what is near SHALL be measured from where the crab is. They SHALL hear neither the march, the motor, the loudhailer, the siren nor `lost_them` of a cutter on a friend's crossing, nor how that crossing ends, nor a song played aboard it. A dead player who watches a friend at sea and is no crab SHALL go on hearing with that friend. Alone there is nobody to be a crab beside, and nothing changes with exactly one player, offline. It SHALL be read from what the peer already draws: no synced property and no RPC.

#### Scenario: A cutter far out
- **GIVEN** three players, of whom one is dead and had watched the second, who has sailed, and walks as a crab beside the third
- **WHEN** a cutter comes for the second, chases them and loses them, and they land
- **THEN** the crab's player hears none of it, and has the island's tune

#### Scenario: A boat of that beach
- **GIVEN** the same crab
- **WHEN** a patrol boat of the island comes near it, and then a soldier runs after somebody beside it
- **THEN** it has the boat's march, and then the danger's tune

#### Scenario: The sound of that beach
- **GIVEN** the same crab beside the sea, a fire and a bench at work, by day
- **WHEN** this peer reads what its player hears
- **THEN** the surf, the fire's crackle and the radio are asked for at the crab's distance from each, and as night falls its sound is played; and before the player walked as a crab none of them was

### Requirement: Place beds stop off the island and never change the simulation
A player who rides a crossing, is dead with nobody to watch, or has no body SHALL hear none of the three place beds; whoever watches a teammate hears those of the place that teammate is in ("Whoever watches hears"), and a crab those of the beach it walks on ("A crab has the music of the beach"). The place beds SHALL read only the terrain and the tile listened from, SHALL write nothing to the session or its players, and SHALL add no synced property and no RPC.

#### Scenario: A dead player
- **GIVEN** a player near the sea who dies, with nobody else in the run to watch
- **WHEN** the peer reads its state
- **THEN** the three loops are asked down to 0

#### Scenario: Same run with and without them
- **GIVEN** the same solo run stepped twice with the same intents, once with the place beds and once without
- **WHEN** every frame's simulation state is compared
- **THEN** it is equal on every frame

### Requirement: A real threat starts the danger stem
Each peer SHALL work out, from state the host already syncs, whether a real threat is engaged on its own player, and SHALL ask the audio service for the danger stem at its level while its danger state is on, eased as "A danger that is far eases" says, and at 0 while it is off. The danger stem is whichever of the danger's tunes has the turn ("The danger has two tunes"), or the hunt while all there is to fear is people who look ("People who look are heard on tiptoe"). A threat is: a creature in a state the tuning lists as near, within the tuning's reach of the player; a creature in a state the tuning lists as island-wide, anywhere, while the player is not riding a crossing; on the crossing the player rides, a warned shark fin that was neither shooed nor killed, until the tuning's linger after its strike time (the tiger counts as shooed once she turns because the small shark that stood for her was killed); or, there too, a creature within that reach that has bitten and waits to bite again (the tuning's `water_states`), while any rider is in the water. A warning (a raid gathered at its nest, a patrol boat on its lap or on the horizon, a dinghy rowing in) SHALL NOT be a threat. A player who watches a teammate hears that teammate's danger ("Whoever watches hears"), and a crab the beach's ("A crab has the music of the beach"); one who is dead with nobody to watch, or has no body, hears none. This SHALL work the same with exactly one player, offline.

#### Scenario: A patrol alert, solo
- **GIVEN** one offline player on an island whose patrol boat goes on alert
- **WHEN** the alert has lasted the enter delay
- **THEN** the danger stem is asked for at its level: the hunt if the boat searches, a tune of the danger if its light is on the player

#### Scenario: A chase out of reach
- **GIVEN** a crab chasing someone more than the engage reach from this peer's player
- **WHEN** the peer reads its state
- **THEN** it is not a threat to this peer

#### Scenario: A fin beside the raft
- **GIVEN** a rider on a crossing whose shark pass was warned
- **WHEN** the fin was not shooed and its strike is not more than the linger behind
- **THEN** it is a threat; a shooed fin is not

#### Scenario: Solo, in the water with a hammerhead
- **GIVEN** one offline player who fell in from a raft that a hammerhead follows
- **WHEN** it bites, swims off for its eight seconds, and comes back to bite again
- **THEN** the danger's tune plays from its first stalk without a stop; and once the player is back aboard it is asked down to 0 `sea_calm_after_s` later

#### Scenario: Solo, a shark killed before its pass
- **GIVEN** one offline player on a crossing whose shark was warned, and the danger's tune that it brought
- **WHEN** they kill it before it strikes
- **THEN** it is a threat no more, and the tune is asked down to 0 `sea_calm_after_s` later
