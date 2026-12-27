## MODIFIED Requirements

### Requirement: The launch's strength warning
The launch prompt of a built raft or of a carrier ready to ride SHALL add the line "Débil: si caes, nadas poco." ("Weak: fall in, you won't last.") while the player reading it has less than 30 energy: a fall into the sea costs 10, and under 20 a swimmer is the sharks' first choice. Each peer reads its own player. While the player reading it has less Sed or Hambre than a body needs to mend (50) and carries something that really gives it (not what has rotted, nor sea water or rum, nor what they lack the tool to open, nor a plant the party has not named), the prompt SHALL also add "Come y toma antes de zarpar." ("Eat and drink before you sail."), since nothing in the bag can be used at sea. Neither line refuses the launch. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, straight from the build
- **GIVEN** one offline player with 12 energy beside their built raft
- **WHEN** the prompt is drawn
- **THEN** its lines include "Débil: si caes, nadas poco."; with 30 energy it does not

#### Scenario: Solo, thirsty with a coconut in the bag
- **GIVEN** one offline player with 40 thirst and a coconut beside their built raft
- **WHEN** the prompt is drawn
- **THEN** its lines include "Come y toma antes de zarpar."; with 80 thirst and 80 hunger, or with an empty bag, or with nothing but a rotten fish or a bottle of rum, it does not

### Requirement: A cure shows while it is needed
A strip slot SHALL wear a green frame that breathes once a second, and a small steady cross in its corner, while its item has a use that cures a status the player has now (an effect that cures that status), and SHALL drop both the moment the status ends. With "Reducir destellos" on, the frame SHALL hold steady instead. At sea, where no use is allowed, no slot SHALL wear them, and the player's balsero does not name the thing in the bag as the cure. It is drawing only: it reads the statuses every peer already has, so a solo player, the host and every client see it alike.

#### Scenario: A lone player bleeding with a sábila
- **GIVEN** one offline player carrying a sábila and a coconut, not bleeding
- **WHEN** they start to bleed
- **THEN** the sábila's slot wears the breathing frame and the cross, and the coconut's does not
- **AND** when the bleeding ends the frame and the cross are gone

#### Scenario: Solo, bleeding at sea
- **GIVEN** a lone rider on a crossing who bleeds and carries a sábila
- **WHEN** the strip is drawn
- **THEN** no slot wears the frame; it does once they are ashore

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" is on
- **WHEN** a slot shows a cure
- **THEN** its frame holds one alpha instead of breathing
