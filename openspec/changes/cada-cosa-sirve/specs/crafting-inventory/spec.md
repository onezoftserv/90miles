# crafting-inventory delta

## ADDED Requirements

### Requirement: Every item does something and says it
Every item of the catalog SHALL do something the run reads: a use, gear, a keepsake's effect, a tag or capability something reads, or a part in a recipe, a route, a quest or a tuning table. Every item SHALL say on its card what it is for, in Spanish and English: a description, or for a keepsake its effect. A test SHALL read the whole catalog and name the item that does neither. A lone player can use every one of them.

#### Scenario: A new item with nothing to do
- **GIVEN** an item added to the catalog that nothing reads
- **WHEN** the tests run
- **THEN** they fail with its id

### Requirement: The tire's sandals
A tire SHALL be cut into a pair of sandals anywhere, with no bench: its use takes 12 s, asks for a blade and a rope, and spends the tire and the rope. The bench recipe stays. One player does it alone.

#### Scenario: Solo, sandals on a beach
- **GIVEN** one offline player away from any bench with a tire, a rope and a knife
- **WHEN** they hold the tire's use for 12 s
- **THEN** they hold sandals, and the tire and the rope are spent

### Requirement: The expired pills
A player SHALL be able to swallow one of the expired pills: half the time it gives 30 health, 1 time in 10 it poisons, and otherwise nothing happens (`docs/ITEMS.md` "Expired medicine"). A Médico reads the label and is never poisoned. The host rolls. Doctor Alfredo's dose is unchanged. A lone player swallows theirs the same way.

#### Scenario: Solo, a good one
- **GIVEN** one offline player at 50 health who is no Médico
- **WHEN** they swallow a pill on a roll in the healing half
- **THEN** they have 80 health and one pill less

#### Scenario: Solo, a Médico
- **GIVEN** one offline Médico
- **WHEN** they swallow a pill on the roll that poisons others
- **THEN** they are not poisoned

### Requirement: The ration book burns
The ration book SHALL count as tinder for a fire, and stay worth its points to a trader. One player lights a fire with it alone.

#### Scenario: Solo, the book as tinder
- **GIVEN** one offline player with three driftwood, a lighter and a ration book, and no dry grass
- **WHEN** they build a fire
- **THEN** the fire is lit and the book is spent

## MODIFIED Requirements

### Requirement: The bicycle tube
The bicycle tube (`camara_bici`, `docs/ITEMS.md` Materials) SHALL be a material (weight 1, stacks to 4) that does nothing on its own. At a workbench, any player SHALL make one inner tube from 2 bicycle tubes and 1 cloth in 30 s ("Empatar cámaras de bici", `camaras_de_bici`). A lone player makes it as a party does.

#### Scenario: Solo, two bicycle tubes make an inner tube
- **GIVEN** one offline player at a workbench with 2 bicycle tubes and 1 cloth
- **WHEN** they make the recipe and the 30 s pass
- **THEN** they hold 1 inner tube and no bicycle tube or cloth

### Requirement: A use that changes nothing is refused
The host SHALL refuse a use, changing and spending nothing, when none of its effects would change anything for its subject. That means each meter it adds to is already at its cap, or less than 1 point from it (energy's starving cap included), each status it cures is absent, there is no effect of another kind (a revive, an item given or taken, a route, a flag, a delay, a change over time or a loss), and the item leaves no remainder. Solo the same, offline.

#### Scenario: Solo sábila with nothing to cure
- **GIVEN** a solo player, offline, at full health who is neither bleeding nor sunburnt and holds sábila
- **WHEN** the use reaches the host
- **THEN** nothing changes and the sábila stays

#### Scenario: A coconut that still feeds
- **GIVEN** a player with full thirst, hunger 80 and full energy, holding a knife and a coconut
- **WHEN** they drink it
- **THEN** hunger is 85, the coconut is gone and the knife has one use less

#### Scenario: Nearly full is full
- **GIVEN** a solo player whose thirst has drained to 99.9, with full hunger and energy, holding a knife and a coconut
- **WHEN** the use reaches the host
- **THEN** nothing changes and the coconut stays

#### Scenario: A remainder still counts
- **GIVEN** a solo player with full hunger and energy, holding a conch and no horn
- **WHEN** they eat it
- **THEN** the conch is gone and its horn is in the inventory

#### Scenario: A forged wasted use
- **GIVEN** a client whose player is at full thirst, hunger and energy and holds a coconut
- **WHEN** it sends that coconut's use anyway
- **THEN** the host changes nothing and the coconut stays

### Requirement: The conch leaves its horn
Eating the last bite of a conch SHALL leave its shell as a conch horn (*guamo*) in the eater's inventory, if it fits and they carry no horn yet (data, `ItemData.remainder_once`). The horn's one use, "Tocar", is repeatable and carries a noise of radius 15 tiles as data. A solo player gets and keeps the horn alone.

#### Scenario: A solo player keeps the shell
- **GIVEN** one offline player holding 1 conch
- **WHEN** they eat it
- **THEN** the conch is gone and they hold 1 conch horn

#### Scenario: A stack of conchs
- **GIVEN** one offline player holding 2 conchs
- **WHEN** they eat one
- **THEN** they hold 1 conch and 1 conch horn

#### Scenario: Solo, one horn is enough
- **GIVEN** one offline player holding a conch horn and 1 conch
- **WHEN** they eat the conch
- **THEN** they hold 1 conch horn and no second one
