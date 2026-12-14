## ADDED Requirements

### Requirement: Looking up at the night sky
An item use whose action is LOOK_UP ("Mirar el cielo") SHALL, when it completes on the host, open Caridad's lesson sky for its user (npcs-dialogue "Caridad's charts"), and SHALL spend nothing and apply no other effect. Its conditions decide when it may run. A refused LOOK_UP use SHALL say why in its own words on the HUD: a failed night condition "Las estrellas salen de noche.", a failed clear-weather condition "Con el cielo tapado no se ve na'."; any other refusal keeps its usual words. Solo: the same, on the one peer.

#### Scenario: Solo, at night
- **GIVEN** one offline player holding Caridad's charts at 22:00 under a clear sky
- **WHEN** they use "Mirar el cielo"
- **THEN** the sky panel opens on their screen and the charts are still in their inventory, whole

#### Scenario: In the rain
- **GIVEN** one offline player holding Caridad's charts at 22:00 in rain
- **WHEN** they try "Mirar el cielo"
- **THEN** the use is refused with "Con el cielo tapado no se ve na'."

### Requirement: An effect lifts a skill
An effect of kind ADD_SKILL_LEVEL SHALL raise its subject's skill (`skill`) by `amount` levels at once, on the host, never past that skill's cap (endings-progression "A skill taught by a lesson"); with the param `own` the skill first becomes one of the subject's own for the rest of the run. With the target PARTY or ALL_PLAYERS every player of the session is lifted. A skill that does not grow, a subject with no practice, a dead subject or an amount under one changes nothing. Its words in an effect line are the skill's menu name and the levels ("Navegación +2"). Solo: the one player is lifted.

#### Scenario: Two levels, own
- **GIVEN** a player with Navegación 1 who is not a Maestro
- **WHEN** an ADD_SKILL_LEVEL effect of Navegación, amount 2, param `own` lands on them
- **THEN** their Navegación is 3 and stops at 5

#### Scenario: Under the cap without own
- **GIVEN** a player with Pesca 2 whose background does not own it
- **WHEN** an ADD_SKILL_LEVEL effect of Pesca, amount 2, lands on them
- **THEN** their Pesca is 3, the cap of a skill not their own

#### Scenario: Its words
- **GIVEN** an item use whose one effect is ADD_SKILL_LEVEL of Navegación, amount 2
- **WHEN** its effect line is read
- **THEN** it reads "Navegación +2"
