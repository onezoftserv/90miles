## MODIFIED Requirements

### Requirement: Capture staging
While `la_captura` plays, every peer SHALL stage it: black bars slide in at the top and bottom, fast and then settling, in whole pixels, and the run HUD hides all but the scene panel, the quick-chat wheel and the plates of what teammates say with it. It is one movement: while the bars come, the HUD thins away in four even steps over 0.2 s, the strip goes down as a copy, and the scene panel slides up 4 px into its place with the lower bar; at the end the bars, the panel and the HUD go back the same way. To everything that asks, a piece is hidden, or back, from the first frame, and each gets back the alpha it had. While a line is being written its speaker's portrait bobs one pixel, six times a second; it rests at a comma or a full stop and is still once the line is whole. The panel shows the speaker's 32×32 portrait, from the NPC's data, or for a player's plea that player's own figure, in the look they picked and their clothing colours. Each peer's view frames the boat that made the capture, and its landing while its squad is ashore. With no boat in sight the view stays. A capture by a cutter's ram at sea stands before the open sea instead, in the light of the hour, with that cutter (the guardacostas' or the American one) lying in the middle: the island the crossing left is not seen until the scene ends. The host tells every peer, and a joiner, which backdrop it is. A solo player sees the same staging.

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
