## MODIFIED Requirements

### Requirement: Quick chat
Players SHALL have a radial quick-chat, opened by holding the quick-chat button, with 8 phrases that say yes, give me water, watch out, come here, wait, help, thanks and let's go (¡Dale!, ¡Dame agua!, ¡Cuidao!, ¡Ven pa'cá!, ¡Espérate!, ¡Ayuda!, ¡Gracias, asere!, ¡Vámonos!). With a gamepad the right stick alone points at a phrase, never the mouse beside it, and with the stick at its centre nothing is picked; with "Un toque en vez de mantener la tecla" the phrase it pointed at stays picked for 1.5 s after the stick springs back. The phrases are content data. A picked phrase goes through the host, which shows it to every player as a speech bubble over the speaker, or over their crab while they walk as one; a player who is somewhere else (at sea, on the island left behind, waiting on the next shore) reads it with the speaker's name in the notice row. Each phrase also plays its short voice clip once that clip exists; recorded voice lines arrive with Milestone G. The wheel is a dial round the player's place on the HUD: a disc whose arrow points at the phrase that would be picked, and each phrase in a small window of its own as wide as its words, none touching another, with the world showing between them; the picked phrase has the selected slot's look, and a mouse over a phrase picks it. While it is open the interact prompt is hidden and a hold under way goes on. In solo the wheel is hidden: the button does nothing and no bubble shows (decided 2026-11-05).

#### Scenario: A warning
- GIVEN a player with the radial quick-chat open
- WHEN they pick ¡Cuidao!
- THEN every player sees a ¡Cuidao! speech bubble over that player, and its short voice clip plays if one exists for that phrase

#### Scenario: Rewording a phrase
- **WHEN** a writer changes a phrase in the quick-chat content file
- **THEN** the wheel and the bubbles show the new wording with no script change

#### Scenario: No quick chat in solo
- **GIVEN** a solo player
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens and no bubble shows

#### Scenario: The mouse beside the gamepad
- **GIVEN** a player on a gamepad whose mouse rests over ¡Dame agua!
- **WHEN** they hold the quick-chat button and let it go without touching the stick
- **THEN** nothing is said

#### Scenario: Room between the phrases
- **GIVEN** a player with the wheel open, in Spanish or English, with normal or large letters
- **WHEN** it is drawn
- **THEN** no phrase's window touches another's, the disc or the hint under them, and all lie inside the 640×360 view

#### Scenario: One hand
- **GIVEN** a player on a gamepad with one press instead of a hold
- **WHEN** they press the quick-chat button, point at ¡Ayuda!, let the stick go and press again within a second
- **THEN** every player sees ¡Ayuda! over them

#### Scenario: No voice call, one of them down
- **GIVEN** two friends with no call, on land or at sea, one of them on the ground
- **WHEN** that one picks ¡Dame agua! and, once up, ¡Gracias, asere!
- **THEN** the other reads each over them, or at the edge of the view when they are out of it on land

#### Scenario: From the crab
- **GIVEN** a client whose player died and walks as a crab
- **WHEN** they pick ¡Ven pa'cá!
- **THEN** the bubble, or the arrow at the edge of the view, is at the crab and not where they fell

#### Scenario: From the shore to the sea
- **GIVEN** two friends, one of them ashore and the other on a crossing
- **WHEN** the one ashore picks ¡Espérate!
- **THEN** the one at sea reads "Papo: ¡Espérate!" in the notice row

### Requirement: Every peer reads a player's own voice
When the host sets a background that has a `voice_dialogue_id`, it SHALL tell every other peer that player's peer id and the dialogue id, and tell them again whenever a peer joins; the player's background itself stays between the host and its owner. A receiver SHALL accept the message only from the host, drop an id that is not a dialogue file, keep it until that player's body has spawned if it has not yet, and use it only to pick that player's spoken lines. With exactly one player, offline, nothing is sent.

#### Scenario: The client reads the host's slogans
- **GIVEN** a host playing El Recomendado and a client playing a Médico
- **WHEN** the run starts and the host's player says quick-chat slot 5
- **THEN** on the client the bubble over the host's player reads "¡Espere su turno! ¡La cola se respeta!", and the client still does not know the host's background

#### Scenario: A forged voice is dropped
- **GIVEN** a client that holds the host's player's voice
- **WHEN** that body is told a voice id that is no dialogue file
- **THEN** the voice it holds is unchanged
