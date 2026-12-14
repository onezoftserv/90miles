## ADDED Requirements

### Requirement: Later favours
A standing NPC's quests after its first SHALL be favours it takes by hand, each done once a run for the whole party. A player who has already met the NPC and for whom every step's conditions of an open favour hold SHALL see that favour's prompt line (`<quest>_prompt`); when several hold, the first open favour in the NPC's list is the one shown and the one paid. The hold SHALL make the host apply that favour's steps' `on_complete` effects to the player, pay its rewards to the player (an item that does not fit lies at the NPC's feet), mark it done, set the run flag `<quest id>_done`, tell every peer and every player who joins later, and play `<quest>_done` to the player. A first talk SHALL never take anything; but when the player holds, at that first talk, what a later favour asks for, the talk SHALL play that favour's `<quest>_offer` after the greeting in place of the first favour's offer. The first favour keeps the rules of "One favour". Solo: one player does any favour alone. Co-op: any one player does it, once, for the party.

#### Scenario: Solo, the later favour is shown
- **GIVEN** one offline player who has met Ramón, holds Ramón's photo and holds no driftwood
- **WHEN** the prompt is worded
- **THEN** it reads "Darle la foto a Ramón"

#### Scenario: Solo, met with the photo in hand
- **GIVEN** one offline player holding the photo who has not met Ramón
- **WHEN** they talk to him
- **THEN** the greeting is his photo greeting, the closing line comes from `ramon_la_foto_offer`, and the player still holds the photo

#### Scenario: The first open favour comes first
- **GIVEN** a player who has met Ramón and holds 2 driftwood and the photo, with neither favour done
- **WHEN** they complete the hold twice
- **THEN** the first hold pays the trap (`ramon_la_nasa_done`) and the second pays the photo (`ramon_la_foto_done`)

#### Scenario: A client knows
- **GIVEN** a host and a client (with 1 player the host's own record is the whole case)
- **WHEN** the client's player hands Ramón the photo
- **THEN** both peers hold the photo favour done and the flag `ramon_la_foto_done` is set on both

### Requirement: Joining by a favour
A favour's reward `JOIN_PARTY` SHALL make the NPC it names (its own NPC when it names none) join the party from where it stands once the talk's lines are said: its standing figure goes on every peer and its companion body appears beside the spot, as for a companion that joins by talking. An NPC whose own favour pays its joining SHALL never join on a talk, and SHALL stand by its own spawn rules: it takes no part in the companion lot and does not count toward the lot's three companions a run. The NPC needs a companion block; without one the reward does nothing. Solo: one player's hand-over is enough.

#### Scenario: Solo, he joins
- **GIVEN** one offline player on the last island who has met Ramón and holds the photo
- **WHEN** they hand it over
- **THEN** Ramón's standing figure is gone, his companion body stands beside his spot and follows the player, and the flag `companion_ramon_alive` is set

#### Scenario: A talk does not take him
- **GIVEN** one offline player on the first reef who meets Ramón with no photo
- **WHEN** they talk to him twice
- **THEN** he is still standing and has not joined

#### Scenario: Outside the lot
- **GIVEN** any run seed
- **WHEN** the companion lot is planned and the NPC keeper counts the companions that stood
- **THEN** Ramón is in neither

### Requirement: Ramón on the last island
A spawn rule SHALL be able to name the journey's last island (`last_island`); it holds only there, within its own island range. Ramón SHALL stand on the journey's last island from island 3 on, on any chain or handmade island, on the free dry cell 3 or more cells from the landing, besides his first reef and his cove; he stands on at most three islands of a run. Solo and co-op are the same.

#### Scenario: Solo, he waits at the end
- **GIVEN** one offline player on a journey of four islands
- **WHEN** they reach island 4
- **THEN** Ramón stands there, three or more cells from the landing

#### Scenario: Not on a short journey's coast cay
- **GIVEN** a journey of two islands whose last is the coast cay
- **WHEN** the party reaches it with no cove boat offered
- **THEN** Ramón does not stand there

### Requirement: La foto
Ramón's second favour, `ramon_la_foto` ("La foto"), SHALL ask for his son's photo (`foto_del_hijo`) held by the talking player, take it, and pay the player 1 bidón, set the flag `ramon_photo`, open the *Nudo del pescador* keepsake (`UNLOCK_KEEPSAKE`) and make Ramón join the party. The hand-over SHALL play `ramon_la_foto_done`, whose first line is "Rolandito. Mira cómo se ríe, el muy sinvergüenza. Nunca se quiso retratar serio." Joined, he SHALL be a companion with his own flask, one seat and no skill, and his talks SHALL play his companion lines (the `chat` entries for `companion_ramon_alive`). The photo SHALL stay with a rider who falls into the sea. Solo: one player finds the photo, hands it over and crosses with him.

#### Scenario: Solo, the photo
- **GIVEN** one offline player on the last island holding the photo, who has met Ramón
- **WHEN** they complete the hold
- **THEN** the photo is gone, they hold a bidón, `ramon_photo` and `keepsake_nudo_pescador` are set, the first line was "Rolandito. Mira cómo se ríe, el muy sinvergüenza. Nunca se quiso retratar serio." and Ramón joins

#### Scenario: Solo, his companion talk
- **GIVEN** Ramón joined in a 1-player offline run
- **WHEN** the player talks to him
- **THEN** the line comes from his companion chat, never his reef chat
