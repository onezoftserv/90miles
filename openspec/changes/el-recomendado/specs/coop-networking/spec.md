# Spec Delta

## ADDED Requirements

### Requirement: Every peer reads a player's own voice
When the host sets a background that has a `voice_dialogue_id`, it SHALL tell every other peer that player's peer id and the dialogue id, and tell them again whenever a peer joins; the player's background itself stays between the host and its owner. A receiver SHALL accept the message only from the host, drop an id that is not a dialogue file, keep it until that player's body has spawned if it has not yet, and use it only to pick that player's spoken lines. With exactly one player, offline, nothing is sent.

#### Scenario: The client reads the host's slogans
- **GIVEN** a host playing El Recomendado and a client playing a Médico
- **WHEN** the run starts and the host's player says quick-chat slot 5
- **THEN** on the client the bubble over the host's player reads "¡Atención: presencia de la autoridad competente!", and the client still does not know the host's background

#### Scenario: A forged voice is dropped
- **GIVEN** a client that holds the host's player's voice
- **WHEN** that body is told a voice id that is no dialogue file
- **THEN** the voice it holds is unchanged
