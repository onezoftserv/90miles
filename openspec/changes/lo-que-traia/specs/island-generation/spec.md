## MODIFIED Requirements

### Requirement: The low-tide chamber
An island whose layout has shaded cells on rock (the reef's limestone cave) SHALL get an inner chamber: up to `chamber_cells` (3) joined rock cells, each 2 to 4 tiles from the cave's shade, outside the shade, reachable on foot from the first landing cell and clear of everything that stands on the island, picked from the layout's rows and the island's place in the journey so every peer picks the same cells. At low tide the chamber is dry rock and its cache, a crevice on its first cell, can be searched with a `cache_hold_s` (4 s) hold, once: the host lays `cache_rolls` (2) different rows of `cache_loot` beside it, the same whoever searches, and every client and any later joiner sees it searched. At high tide the chamber is deep water and the cache cannot be searched. When the chamber floods, the host charges each living player standing in it: `caught_meters` (energy -12, morale -8) at once and, with chance `sweep_chance` (0.5), `sweep_units` (1) of what is in their hand, which is left as a pick-up in the chamber with the uses and the freshness it had. What is worn is on the body, not in the hand, and stays; a sealed bundle stays in the hand, since no pick-up carries what is inside. A tide mark stands on a rock cell beside the chamber and shows the waterline and the warning steps. An island with no such cave (the sandbar, the coast cay, the journey's first reef) has no chamber. All of it works for exactly 1 player offline: one player searches alone and, caught, swims out alone.

#### Scenario: Reef chambers
- **GIVEN** generated reefs at island 4 for run seeds 1 to 12
- **WHEN** each chamber is worked out
- **THEN** every reef with a cave has a chamber of 1 to 3 rock cells 2 to 4 tiles from the shade, reachable on foot, holding no pick-up, with a mark cell beside it, and a reef without a cave has none

#### Scenario: Searched only at low tide, solo
- **GIVEN** 1 player, offline, beside the crevice at high tide
- **WHEN** they hold interact for 4.5 s, then the tide turns low and they hold again
- **THEN** nothing is laid at high tide; at low tide the two rolled rows lie beside the crevice, it cannot be searched again, and nothing was sent

#### Scenario: Staying past the turn, solo
- **GIVEN** 1 player, offline, standing in the chamber at low tide with 2 rope in hand, energy and morale 80, and a sweep roll of 0
- **WHEN** the tide turns high
- **THEN** energy is 68 and morale 72, the player carries 1 rope, 1 rope lies in the chamber, and the cell under the player is deep water

#### Scenario: A client's player is caught on the host
- **GIVEN** a host and a client, the client's player in the chamber and the host's on the shore
- **WHEN** the tide turns high
- **THEN** only the client's player pays, on the host; the client's own keeper charges no one

#### Scenario: A joiner finds the cache searched
- **GIVEN** a host whose cache was searched
- **WHEN** a player joins
- **THEN** the cache is searched on the joiner's peer

#### Scenario: What was in hand floats as it was, solo
- **GIVEN** 1 player, offline, in the chamber with a machete of 2 uses or a rotten raw crab in hand, and a sweep roll of 0
- **WHEN** the tide turns high
- **THEN** the pick-up in the chamber has 2 uses, or is rotten

#### Scenario: A jaba and worn gear stay, solo
- **GIVEN** 1 player, offline, in the chamber with a tied jaba, or the worn military belt, in the selected slot, and a sweep roll of 0
- **WHEN** the tide turns high
- **THEN** they still have it, the jaba with what is inside, and nothing is left floating
