## MODIFIED Requirements

### Requirement: Freshness on the item line
The item line SHALL name the state of the selected stack after the item's name when it is not fresh: "Pescado crudo (pasao)", "Pescado crudo (podrío)"; in English "(turning)" and "(rotten)". The effect line SHALL show what the use gives in that state. Every slot's icon SHALL be tinted for pasado and for podrido food, dimmed or not, and the slot SHALL carry one wisp of smell for pasado and two for podrido, so its state is read without its colour. A fresh stack and an item that never spoils show exactly as before. Solo: one offline player reads it the same.

#### Scenario: A turned fish says so
- **GIVEN** one offline player whose selected slot holds raw fish that is pasado
- **WHEN** the strip draws
- **THEN** the item line begins "Pescado crudo (pasao)" and the effect line reads hunger +15

#### Scenario: What to eat first
- **GIVEN** one offline player on a full stomach, with a fresh crab, one that is pasado and a mango that is podrido
- **WHEN** the strip draws
- **THEN** the pasado crab is tinted and carries one wisp, the mango two and the fresh one none, though the crabs are dimmed

### Requirement: A cure shows while it is needed
A strip slot SHALL wear a green frame that breathes once a second, and a small steady cross in its corner, while its item has a use that cures a status the player has now (an effect that cures that status), and SHALL drop both the moment the status ends. With "Reducir destellos" on, the frame SHALL hold steady instead. It is drawing only: it reads the statuses every peer already has, so a solo player, the host and every client see it alike.

#### Scenario: A lone player bleeding with a sábila
- **GIVEN** one offline player carrying a sábila and a coconut, not bleeding
- **WHEN** they start to bleed
- **THEN** the sábila's slot wears the breathing frame and the cross, and the coconut's does not
- **AND** when the bleeding ends the frame and the cross are gone

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" is on
- **WHEN** a slot shows a cure
- **THEN** its frame holds one alpha instead of breathing
