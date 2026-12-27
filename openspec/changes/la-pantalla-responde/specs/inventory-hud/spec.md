## ADDED Requirements

### Requirement: The prompt walks to its place
When the interact prompt goes to another place over the same thing (from over the head to under the work as a hold starts, and back as it ends), its drawing SHALL walk there in about a tenth of a second instead of jumping. A prompt that appears, or that names another thing, SHALL rise 2 px into its place. A camera or a target that moves, and a prompt that gains or loses a line, are no jump. The prompt's rect SHALL be the final one from the first frame, so clicks, the pieces that keep clear of it and the press itself wait for nothing. A speech bubble that has to give way to the prompt SHALL walk to its new place too, and the change floats over a player SHALL start above a prompt that stands in their way. Drawing only. Solo the same.

#### Scenario: Solo, a hold starts
- **GIVEN** a solo player, offline, beside a palm with the prompt over it
- **WHEN** they hold interact
- **THEN** the prompt's drawing goes down past the player to its place under the work within 0.1 s, and the hold counts from the press

#### Scenario: Solo, walking past two things
- **WHEN** a solo player, offline, walks from one pick-up to the next
- **THEN** the prompt rises 2 px into its place over the second one

#### Scenario: Solo, what the climb cost
- **GIVEN** a solo player, offline, with the prompt over their head
- **WHEN** "-5 Energía" floats over them
- **THEN** it rises from above the prompt and no part of it is behind the prompt

### Requirement: A hold ends with a finish
When a timed hold is seen through, its full ring SHALL show in cream and 1 px bigger for 0.1 s where it was, even when the prompt goes with the work. With "Reducir destellos" on it keeps its sun yellow. A ring let go before its end SHALL drain in 0.1 s. The hold's own count SHALL not change: it is empty the moment the press is let go. Drawing only. Solo the same.

#### Scenario: Solo, the climb is done
- **GIVEN** a solo player, offline, holding interact on a palm
- **WHEN** the 2 s are up
- **THEN** the ring stands whole in cream for 0.1 s and the coconut is theirs on the same frame as before

#### Scenario: Solo, let go halfway
- **WHEN** a solo player, offline, lets go with the ring half full
- **THEN** the ring drains within 0.1 s and no coconut was taken

### Requirement: A refused item shakes and a spent one dips
When a use, a hand-over or a setting down of the selected item is refused, its icon in the strip SHALL shake sideways in whole pixels for about a seventh of a second, besides the line that says why. When a slot shows less of the same item than before (a smaller count, or a tool with fewer uses), its icon SHALL dip 2 px and come back within 0.1 s; when the last of it goes, its icon dips out of the slot and thins away. A gain keeps its hop, and the first showing after the strip is bound is no change. Drawing only. Solo the same.

#### Scenario: Solo, a stick is no food
- **GIVEN** a solo player, offline, with driftwood selected
- **WHEN** they press use
- **THEN** the driftwood's icon shakes and the notice row says why

#### Scenario: Solo, eating
- **GIVEN** a solo player, offline, with two coconuts in a slot
- **WHEN** they eat one, and then the other
- **THEN** the icon dips the first time, and the second time it dips out and the slot is empty
