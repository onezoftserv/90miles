## ADDED Requirements

### Requirement: The VHF handset
The VHF handset (`vhf`, an oddity of weight 1 with one charge) SHALL offer one use, "Llamar" (call), held 3 s, that holds only on a far or final island (`docs/ITEMS.md`: "Call the Miami fisherman once, far chains only"): the island the party is on belongs to a chain of the far or the final band (islands 5 and 6 of a run: the storm key, the shipwreck, the last bar, the buoy). There the call sets the run flag `pescador_radio` and spends the handset, which is gone; every player then reads the fisherman's answer (coop-networking "A flag's line on every peer"). On a nearer island the use SHALL be refused, the handset kept, and the refusal says there is only static. A second handset called after him spends itself and changes nothing more. Solo: the same with one player.

#### Scenario: Solo, the call on the storm key
- **GIVEN** one offline player holding the handset on island 5, a storm key
- **WHEN** they hold "Llamar" for 3 s
- **THEN** `pescador_radio` is set, the handset is gone and the player reads the fisherman's answer

#### Scenario: Too close to Cuba
- **GIVEN** one offline player holding the handset on the coast cay
- **WHEN** they try to call
- **THEN** the use is refused with the static line, no flag is set and the handset is kept
