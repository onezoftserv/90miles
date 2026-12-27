## MODIFIED Requirements

### Requirement: The norte's grey sky
From the cloud level in the data (`norte_tuning.tres` `cloud_from_level`, 2) the sky SHALL close over: while the norte level on the sky is at it or above, a solar still and a drying rack count no sun (`crafting-inventory` "The solar still", "Drying rack"; they keep what they counted), and the sky's CanvasModulate colour is multiplied by the data's `cloud_tint` (drawing only). Below the cloud level, and on a new island, the sun is as before. Clients read the level from the sky's state, so they draw the same sky. The solar charger, too, SHALL be refused under it, with its line on having no sun (`crafting-inventory`). Nothing else reads the grey sky: no meter, creature, crossing or other structure; but the patrol boat that would stop to swim does not anchor under it (island-generation "The patrol that stops"), and Caridad asks for no star (npcs-dialogue "Caridad asks at night"). With exactly 1 player, offline, the same holds.

#### Scenario: Solo's still under the grey sky
- **GIVEN** one offline player's still on a reef in clear day
- **WHEN** the norte reaches level 2
- **THEN** the still counts no sun, the screen is greyed by the cloud tint, and at level 1 or 0 it counted and the screen was as before

#### Scenario: A rack under the grey sky
- **GIVEN** a drying rack with raw fish hung at norte level 2 in clear day
- **WHEN** twice the fish's drying time passes
- **THEN** the fish is not dry

#### Scenario: Solo's charger under the grey sky
- **GIVEN** one offline player with the solar charger in hand on a reef, by day, in a calm weather
- **WHEN** the norte is at level 2 and they try to charge
- **THEN** it is refused for having no sun, and at level 1 it charges
