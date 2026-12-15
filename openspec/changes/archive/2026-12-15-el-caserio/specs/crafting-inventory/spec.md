# Spec Delta

## ADDED Requirements

### Requirement: The grapefruit and its steak
The grapefruit (`toronja`, `docs/ITEMS.md` Food) SHALL be a food: eaten, it gives 5 hunger and takes 2 thirst ("Amarga"). Set on a lit fire's sticks it roasts in 20 s into the grapefruit steak (`bistec_toronja`), with no recipe, as raw fish does. The steak gives 8 hunger and 5 morale; the morale comes once a day for each player who eats one (a second steak the same day feeds and cheers nobody further). Neither carries a risk. A lone player eats and roasts them as a party does.

#### Scenario: Solo, a grapefruit eaten
- **GIVEN** one offline player at hunger 50 and thirst 50, drains stopped, with a grapefruit
- **WHEN** they eat it
- **THEN** their hunger is 55 and their thirst 48

#### Scenario: Solo, the steak cheers once a day
- **GIVEN** one offline player with two grapefruit steaks, morale 40, drains stopped
- **WHEN** they eat both on the same day, and a third on the next day
- **THEN** the first raises their morale to 45, the second leaves it at 45, and the third raises it to 50; each raises their hunger by 8

#### Scenario: Solo, roasting a grapefruit
- **GIVEN** one offline player at a lit fire with a grapefruit
- **WHEN** they set it on the sticks and wait 20 s
- **THEN** a grapefruit steak comes off the sticks

### Requirement: The bicycle tube
The bicycle tube (`camara_bici`, `docs/ITEMS.md` Materials) SHALL be a material (weight 1, stacks to 4) that does nothing on its own. At a workbench, any player SHALL make one inner tube from 2 bicycle tubes and 1 resin in 30 s ("Empatar cámaras de bici", `camaras_de_bici`). A lone player makes it as a party does.

#### Scenario: Solo, two bicycle tubes make an inner tube
- **GIVEN** one offline player at a workbench with 2 bicycle tubes and 1 resin
- **WHEN** they make the recipe and the 30 s pass
- **THEN** they hold 1 inner tube and no bicycle tube or resin

### Requirement: An effect's limit
An effect that names a limit SHALL fire at most once a day, once a run, or once per reader, as its limit says, for each player it lands on: the host keeps the claims in the run's record and skips the effect for a player who already claimed it within the limit, while the effects beside it still apply. An effect with no limit always fires. A lone player's effects are limited the same way.

#### Scenario: Solo, a limited effect waits for the next day
- **GIVEN** one offline player and an item whose use gives 5 morale limited to once a day
- **WHEN** they use two of it on day 1 and one on day 2
- **THEN** they gain 5 morale on day 1 and 5 on day 2
