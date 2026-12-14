## ADDED Requirements

### Requirement: Caridad asks at night
After a player's first meeting with Caridad, a talk of theirs with her at night (20:00 to 06:00) under a clear sky SHALL end with her asking them to point at Polaris, and when that talk runs to its last line the sky panel SHALL open on that player's screen at her house. A clear sky is a clear weather with the norte not yet greyed (the norte's cloud level). She asks only when that player may count a find now (fewer than three, two in-game hours since their last, not held after a wrong pick), and never when the talk's last line opens a choice or the talk asks or pays one of her favours: the letter's choice, the kerosene's thanks and the letter's ask come first and she asks at the next talk. Her first ask (`caridad_leccion_ask_1`, `caridad_leccion_ask_2`) tells how: Polaris is not the brightest star but the one that does not move; the two stars at the lip of the Dipper point to it at five times their gap; with the Dipper under the sea, Cassiopeia's W. A later ask is one line (`caridad_leccion_again_1`). Otherwise her talk ends with one line of hers: by day, to a player with no find yet, that she will test them at night (once a player, `caridad_leccion_tonight_1`); at night under clouds, that there is no lesson under this sky (`caridad_leccion_cloudy_1`); at night too soon or while held, to let the sky turn (`caridad_leccion_wait_1`). A player with three finds hears none of these. Her lesson lines are hers: a teacher's standard Spanish, no digits, at most four rows. Solo: one player is asked, points, and hears every line alone.

#### Scenario: Solo, asked at night
- **GIVEN** one offline player who has met Caridad on the lighthouse key, at 22:00 under a clear sky, with no finds
- **WHEN** they talk to her again and the talk runs to its end
- **THEN** her talk ends with `caridad_leccion_ask_1` and `caridad_leccion_ask_2`, and the sky panel is open on their screen

#### Scenario: Come back at night
- **GIVEN** one offline player who has met Caridad, at 10:00, with no finds
- **WHEN** they talk to her, and then talk to her again
- **THEN** the first talk ends with `caridad_leccion_tonight_1`, the second does not, and no sky panel opens

#### Scenario: Under the norte's clouds
- **GIVEN** one offline player who has met Caridad, at 22:00, with the island's norte at its cloud level
- **WHEN** they talk to her
- **THEN** her talk ends with `caridad_leccion_cloudy_1` and no sky panel opens

#### Scenario: The letter's choice comes first
- **GIVEN** a player at night under a clear sky whose talk with Caridad ends on the letter's question with Alfredo along
- **WHEN** the talk runs to its end
- **THEN** none of her lesson lines plays and the choice panel opens, not the sky panel

#### Scenario: A favour's talk is the favour's
- **GIVEN** one offline player who has met Caridad, at 22:00 under a clear sky, carrying both drums
- **WHEN** they talk to her, and then talk to her again
- **THEN** the first talk holds her thanks and the letter's ask and no lesson line, and the second ends with her ask

#### Scenario: Not at the first meeting
- **GIVEN** one offline player meeting Caridad for the first time at 22:00 under a clear sky
- **WHEN** the talk runs to its end
- **THEN** it holds her greeting and *El queroseno*'s offer and no lesson line

### Requirement: Three finds of Polaris
Each player SHALL have their own count of finds, 0 to 3, kept for the run. A pick of Polaris in the sky panel SHALL count one find when that player's last find was at least two in-game hours (60 s) before (any first find counts), so the three may fall on one night or on several. The third find SHALL lift that player's Navegación two levels at once and make Navegación one of their own skills for the rest of the run (endings-progression "A skill taught by a lesson"). A pick of any other star SHALL count nothing and hold that player for one in-game hour (30 s): no ask from her and no sky from her charts opens for them until it passes. In front of her, her answer names the mistake: one of the pole's guardians (Kochab, Pherkad) `caridad_leccion_wrong_guard`, one of the brightest stars (Capella, Vega, Deneb, Dubhe, Alioth, Alkaid) `caridad_leccion_wrong_bright`, any other `caridad_leccion_wrong`; each find has her line: the first `caridad_leccion_found_1` (with or without her charts, see below), the second `caridad_leccion_found_2`, the third `caridad_leccion_found_3`. With her charts the player says the result in a bubble on their own screen: a find, a wrong pick, too soon, or clouds, in Cuban speech. A player with three finds may still look; Polaris then counts nothing and they say they know where it is. Solo: one player makes all three finds.

#### Scenario: Solo, the whole lesson in one night
- **GIVEN** one offline player with Navegación 0 and no finds, at Caridad's side at 21:00 under a clear sky
- **WHEN** they point at Polaris there, again with her charts at 23:00, and again at 01:00
- **THEN** after the first they hold `cartas_de_caridad`, after the second their count is 2, and after the third their Navegación is 2 and stops at 5

#### Scenario: Too soon
- **GIVEN** a player whose last find was at 21:00
- **WHEN** they use her charts at 22:30, and again at 23:00
- **THEN** at 22:30 no sky opens and they say the wait line; at 23:00 the sky opens

#### Scenario: A guardian
- **GIVEN** a player at Caridad's side with the sky panel open from her ask
- **WHEN** they point at Kochab
- **THEN** her answer is `caridad_leccion_wrong_guard`, their count is unchanged, and she does not ask them again until 30 s have passed

#### Scenario: Polaris after the third
- **GIVEN** a player with three finds
- **WHEN** they look with her charts at night and point at Polaris
- **THEN** their count and Navegación are unchanged and they say they know where it is

### Requirement: Caridad's charts
The first player of the run whose find is made in front of Caridad SHALL get her charts (`cartas_de_caridad`): into their inventory, or at her feet when it is full; her answer to that find is `caridad_leccion_found_1` with the charts. Any later first find in front of her gives none and her answer says one of their people already holds them. Her charts SHALL chart like the charts (the Gulf Stream route's charts, the map) and SHALL have one use, "Mirar el cielo", which at night under a clear sky opens the sky panel for whoever holds them, anywhere, with no shapes drawn; a pick there counts for that player as in front of her. By day or in rain the use is refused with its own words; under the norte's clouds the player says so and no sky opens. The plain charts (`charts`) are unchanged. Her charts are never island loot, have no trade value and are lost overboard like paper. Solo: the one player gets them at the first find and finishes with them.

#### Scenario: Her charts teach a teammate
- **GIVEN** a host whose player made the first find and a client whose player never talked to Caridad, holding her charts, at night under a clear sky
- **WHEN** the client's player uses "Mirar el cielo" and points at Polaris
- **THEN** the client's player has one find and the host's player still has one

#### Scenario: One set of charts
- **GIVEN** a party whose host player already got her charts
- **WHEN** a second player makes their first find in front of her
- **THEN** no second `cartas_de_caridad` appears and her answer says their people already hold them

#### Scenario: A full pack
- **GIVEN** one offline player whose inventory has no room, at their first find in front of her
- **WHEN** the find counts
- **THEN** `cartas_de_caridad` lies at her feet

#### Scenario: By day
- **GIVEN** one offline player holding her charts at 10:00
- **WHEN** they try "Mirar el cielo"
- **THEN** the use is refused with "Las estrellas salen de noche." and no sky opens

### Requirement: The night sky panel
The sky panel SHALL show the northern sky as seen from the Straits (24° N): Polaris at the pole; the Big Dipper, Cassiopeia, the Little Dipper, Capella, Vega and Deneb at their true places, each drawn by its brightness; faint stars from the run seed, never within six degrees of the pole; and the sea below the horizon, which hides every star under it. The sky SHALL turn 15° an in-game hour around Polaris, from an orientation set by the run seed, so the Dipper may be under the sea, and SHALL keep turning while the panel is open. Each opening SHALL aim the view a little differently, so Polaris is not at the same place on the panel twice. The arrows (the gamepad's pad) move a highlight to the nearest star in that direction (it starts on the brightest star in view that is not Polaris), interact points at the highlighted star and closes the panel, and pause closes it with nothing picked. Opened by her first ask to a player, the panel draws the Dipper's and Cassiopeia's shapes and a line from the pointers toward the pole (from Cassiopeia's middle star when the Dipper's pointer is under the sea); opened by a later ask, the shapes only; opened from her charts, neither; never the Little Dipper's shape. Nothing in the panel changes the game: the pick is an ask to the host. The panel never pauses the run and closes when its player goes down, leaves the island or walks out of her reach (from her ask). Solo: the same.

#### Scenario: Polaris does not move
- **GIVEN** the sky of one opening
- **WHEN** it turns two in-game hours
- **THEN** Polaris is where it was and every other named star has turned 30° around it

#### Scenario: The Dipper under the sea
- **GIVEN** a first ask at a turn of the sky where Dubhe is below the horizon
- **WHEN** the panel draws
- **THEN** Dubhe is not drawn and the guide runs from Cassiopeia's middle star toward Polaris

#### Scenario: Never the same spot
- **GIVEN** two openings on the same night a minute apart
- **WHEN** both are drawn
- **THEN** Polaris sits at a different place on the panel in each

#### Scenario: Polaris is not the brightest
- **GIVEN** the star catalogue
- **WHEN** the named stars are compared
- **THEN** Capella, Vega, Deneb, Dubhe, Alioth and Alkaid are brighter than Polaris and Kochab is nearly as bright

#### Scenario: Pointing and closing
- **GIVEN** the panel open with a highlight on a star
- **WHEN** the player presses right, then interact
- **THEN** the highlight moved to the nearest star to its right, the pick of that star went to the host and the panel closed; pressing pause instead sends nothing

### Requirement: The lesson is the host's
The count of finds, the hold after a wrong pick and her charts SHALL be decided on the host. An opening of the sky (her ask or her charts' use) gives the player's peer the sky it may answer; the pick of a star is an ask. The host SHALL take a pick only from a player who can act, for the sky last opened for them tonight, of a star that sky holds, and, for a sky from her ask, standing within 3 tiles of her; it spends that sky. Any other pick changes nothing and is not answered. Her answers go to that player alone; the bubble lines are shown on that player's own peer. No message lets a client report a find or a level; a level reaches every peer through the practice state. Solo: one offline peer is the host and nothing is sent.

#### Scenario: A client points
- **GIVEN** a host and a client, the client's player at Caridad's side at night with the sky open from her ask
- **WHEN** the client points at Polaris
- **THEN** the host counts their first find, the client's player gets her charts, her answer plays on the client alone

#### Scenario: Picks that are not taken
- **GIVEN** a client whose sky was opened by her ask
- **WHEN** it sends a pick after walking out of her reach, a second pick after the first was taken, a pick of a star no sky holds, or a pick from the night before
- **THEN** the host changes nothing for any of them

#### Scenario: Solo, nothing sent
- **GIVEN** one offline player
- **WHEN** they are asked, point at Polaris and get her charts
- **THEN** every step ran on their one peer with no network message
