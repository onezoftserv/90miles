## ADDED Requirements

### Requirement: Caridad at the keeper's house
Caridad (`npcs/caridad.tres`) SHALL stand at the keeper's house (POI `keepers_house`) of the lighthouse key (chain `lighthouse_caridad`) every time the party lands there, at most once a run, on whichever island of the journey the key is. She is an important NPC with handwritten lines (`dialogue/caridad_talk.tres`): she greets, chats one line a talk after the first, offers *El queroseno* at the first meeting, and greets a player who is a *Maestro* as a colleague. Her look is her own: an old woman in the naval academy's faded navy, grey-white hair in a bun. Her voice is formal and precise, never swears (so her lines need no clean variant), says "¡Mira que tú eres bruto!" with love, corrects how people speak, and quotes José Martí with his own words only, never invented ones. The first meeting writes one line about her in the player's libreta, picked from the run seed and the player's slot. Solo: one player meets her, hears every line and gets the libreta line.

#### Scenario: Solo, she is home
- **GIVEN** one offline player on a journey whose second island is the lighthouse key
- **WHEN** the party lands on that island
- **THEN** Caridad stands within 2 tiles of the keeper's house's cell, and talking to her plays her greeting and then `caridad_el_queroseno_offer`

#### Scenario: Not on another island
- **GIVEN** a journey with no lighthouse key
- **WHEN** the party lands on each of its islands
- **THEN** Caridad stands on none of them

#### Scenario: A colleague
- **GIVEN** one offline player whose background is *Maestro*
- **WHEN** they meet her
- **THEN** her greeting is the Maestro's own greeting

### Requirement: Alfredo at the keeper's house
Doctor Alfredo SHALL also stand at the keeper's house of the lighthouse key when the party lands there before he has stood anywhere else that run (his own once-a-run limit), so a party can take him along before the letter; where the companion lot places him is unchanged. He joins on a talk as he does elsewhere. Solo: one player meets him there and he joins them.

#### Scenario: Solo, both at the house
- **GIVEN** one offline player on a journey whose second island is the lighthouse key, Alfredo not met before
- **WHEN** the party lands on that island
- **THEN** Alfredo stands within 3 tiles of the keeper's house's cell beside Caridad, and a talk with him has him join

### Requirement: El queroseno
Caridad's first favour, *El queroseno* (`caridad_el_queroseno`), SHALL ask for two drums of kerosene (`bidon` ×2). When it is first asked on the key, the host SHALL lay two `bidon` pick-ups for it on shallows beside deep water within 18 tiles of her, at least 5 tiles apart when the island allows (the rules of "What a favour lays"). A player holding two drums sees "Darle los bidones a Caridad"; the hand-over SHALL take the two drums from that player (any two: one they carried before counts) and set the run flag `caridad_lamp`, and she plays her `caridad_el_queroseno_done` lines, which tell the party to look back at the light on the last crossing. When a player whose background is *Maestro* is standing in the session at the hand-over, she SHALL also give her medal: the keepsake *Medalla de la Caridad* opens in every player's profile when the run ends (the la-foto keepsake flag), and her done lines include the medal. The drums SHALL keep every other use: a party may keep them for the almendrón or the wreck's motor instead. Solo: one player fetches the two drums and hands them over; a solo *Maestro* earns the medal alone.

#### Scenario: Solo, the ask lays two drums
- **GIVEN** one offline player who has just met Caridad
- **WHEN** her offer plays
- **THEN** two `bidon` pick-ups lie on shallows within 18 tiles of her

#### Scenario: Solo, the lamp is lit
- **GIVEN** that player holding 2 drums
- **WHEN** they hand them to her
- **THEN** both drums are gone, the run flag `caridad_lamp` is set, her done lines play, and the keepsake flag of the medal is not set

#### Scenario: A Maestro in the party
- **GIVEN** a player holding 2 drums and another player, standing, whose background is *Maestro*
- **WHEN** the first player hands the drums over
- **THEN** `caridad_lamp` and the medal's keepsake flag are both set

#### Scenario: A downed Maestro does not count
- **GIVEN** the only *Maestro* of the party is downed
- **WHEN** another player hands the drums over
- **THEN** `caridad_lamp` is set and the medal's keepsake flag is not

### Requirement: A reward with conditions
A reward of a standing NPC's favour that names conditions SHALL be paid only when its conditions hold at the hand-over, tested against the player who hands it over (a condition scoped to any player tests every standing player of the session); a reward whose conditions fail is skipped and the rest of the favour is paid as usual. A reward with no conditions is always paid. Solo: the conditions are tested against the one player.

#### Scenario: Skipped, the rest paid
- **GIVEN** a favour whose rewards are a flag and a keepsake gated on a *Maestro*, and a party with no *Maestro*
- **WHEN** a player pays it
- **THEN** the flag is set, the keepsake flag is not, and the favour is done

### Requirement: La carta
Once *El queroseno* is paid, Caridad SHALL ask in turn for *La carta* (`caridad_la_carta`): to carry a letter to her brother Octavio in Hialeah. The favour asks for nothing and can never be asked before the lamp is lit. A player who has heard the offer sees "Llevar la carta de Caridad"; taking it SHALL give that player the letter `carta_de_caridad` and set the run flag `caridad_carta`, and she plays her `caridad_la_carta_done` lines. The letter SHALL weigh 0.05, never be island loot, be kept overboard, have no use and no trade value, and read as a sealed envelope in her hand. Her brother died in 2003; she does not know. Solo: one player takes the letter.

#### Scenario: Solo, asked right after the lamp
- **GIVEN** one offline player who hands Caridad the two drums
- **WHEN** that talk plays
- **THEN** it plays `caridad_el_queroseno_done` and then `caridad_la_carta_offer`

#### Scenario: Solo, the letter is taken
- **GIVEN** that player after that talk
- **WHEN** they talk to her again
- **THEN** they hold `carta_de_caridad`, `caridad_carta` is set and her `caridad_la_carta_done` lines play

#### Scenario: Never before the lamp
- **GIVEN** a player meeting Caridad for the first time with the lamp unlit
- **WHEN** the talk plays
- **THEN** no line of `caridad_la_carta_offer` plays

### Requirement: Telling Caridad
While Doctor Alfredo is with the party, the talk that gives the letter SHALL add Alfredo's whisper (he knew Octavio in Hialeah and buried him in 2003) and end with a choice: tell her (`caridad_verdad`) or keep quiet (`caridad_callado`). Telling SHALL set the run flag `caridad_verdad` and play her `caridad_la_carta_told` lines; keeping quiet SHALL set `caridad_callado` and play `caridad_la_carta_kept`. Either way the letter stays with the party. A player who closes the choice without picking SHALL be asked again at their next talk with her while Alfredo is with the party and neither flag is set; once one is set the choice is never offered again that run. Without Alfredo nobody in the game knows, and no choice is offered. Solo: the one player picks; Alfredo is a companion, so a solo player with him along gets the same choice.

#### Scenario: Solo, with Alfredo along
- **GIVEN** one offline player with Alfredo in the party who takes the letter
- **WHEN** the talk runs to its last line
- **THEN** one line was Alfredo's, under his name, and a choice of two opens

#### Scenario: Telling her
- **GIVEN** that choice open
- **WHEN** the player picks telling her
- **THEN** `caridad_verdad` is set, her `caridad_la_carta_told` lines play and the player still holds the letter

#### Scenario: Asked again
- **GIVEN** a player who closed that choice without picking
- **WHEN** they talk to her again with Alfredo still along
- **THEN** the talk ends with the same choice

#### Scenario: No Alfredo, no choice
- **GIVEN** a party without Alfredo
- **WHEN** a player takes the letter
- **THEN** no choice opens and neither flag is set

### Requirement: Choices in a talk
A dialogue state MAY end with one to three choices, each with words in Spanish and English, conditions, effects and the state whose lines follow. When a talk with a standing NPC runs to its last line on the peer of the player who talked, and the state that holds that line has choices whose conditions hold for that player, a choice panel SHALL open on that player's HUD at the NPC: the NPC's name, one row per choice, and the keys. Up and down move the highlight, interact asks the host for the highlighted choice, pause closes the panel and picks nothing; it also closes as the trade panel does (out of reach, downed, the HUD taken). The host SHALL accept the ask only from a player who can act, has met the NPC, stands within 3 tiles of it, and whose last talk with that NPC ended on that line, for a choice of that line's state whose conditions hold for them; then it applies the choice's effects to that player and the NPC says the choice's next lines to them alone, and that offer is spent (the last of those lines is what a later choice may answer). Any other ask changes nothing. An NPC that trades keeps its trade panel after a talk and opens no choices. Solo: the ask is a local call and the one player picks. Co-op: only the player who talked picks; run flags the choice sets reach every peer.

#### Scenario: Solo, a pick
- **GIVEN** one offline player whose talk ended on a line whose state has two choices that hold for them
- **WHEN** they pick the second
- **THEN** its effects apply to them and its next lines play in their talk panel

#### Scenario: Closing picks nothing
- **GIVEN** that panel open
- **WHEN** the player presses pause
- **THEN** the panel closes and no effect applied

#### Scenario: A client's stale ask is refused
- **GIVEN** a host and a client whose player's last talk with the NPC ended on a line with no choices
- **WHEN** the client asks for a choice of an earlier talk's line
- **THEN** the host applies nothing and says nothing

#### Scenario: Out of reach, or a choice the line lacks
- **GIVEN** a player whose talk ended on a line with choices
- **WHEN** they ask from 4 tiles away, or ask for a choice that line does not have
- **THEN** the host applies nothing and the offer stands

#### Scenario: One pick per offer
- **GIVEN** a player who has picked a choice
- **WHEN** they ask for a choice of the same line again without a new talk
- **THEN** the host applies nothing

### Requirement: Another voice in a talk
A line of a standing NPC's talk whose speaker is another NPC SHALL show under that NPC's name and with that NPC's portrait; every other line (the NPC's own, the narrator's, the player's) shows under the talk's NPC as before. Solo: the same.

#### Scenario: Alfredo's whisper
- **GIVEN** a talk with Caridad holding a line whose speaker is Alfredo
- **WHEN** that line shows
- **THEN** the panel names Alfredo and shows his portrait, and the next line of hers names Caridad again

### Requirement: A companion with the party
The condition "NPC in party" SHALL hold when the companion it names has joined the party this run, is alive, and stands with the party on the island the tested player is on; it fails before the companion joins and once it died, was left behind or stayed. A negated one holds in exactly the other cases. Solo: the companion is with the one player.

#### Scenario: Alfredo along
- **GIVEN** one offline player whom Alfredo has joined, on an island with him
- **WHEN** "NPC in party: alfredo" is tested for them
- **THEN** it holds, and it fails for "NPC in party: papo"

#### Scenario: Left behind
- **GIVEN** Alfredo was left behind on the island before
- **WHEN** the condition is tested on the next island
- **THEN** it fails
