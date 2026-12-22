## MODIFIED Requirements

### Requirement: Effect line
While the selected item has a use, the row above its line (the refusal row) SHALL say what the use the button would send does. The text is built from that use's effects by the rules the host applies:
- signed meter changes ("Sed +15");
- a meal's energy;
- a change over time ("Salud -50 en 60 s");
- statuses cured ("Cura sangrado y quemadura");
- a revive ("Levanta").

Gains of one meter at once (not a meal) are said together ("Ánimo +10"), and a gain for the players nearby that lands only under a condition (the botija's 5 more with a Músico among them) is said only while the condition holds now, read over the players near the one who would use it, as the host reads it (la-botija). Kinds the host does not apply are left out. A line longer than the row SHALL say first the harm the use may do ("A veces veneno", "Sometimes poison"), so what the row cuts is never the risk. A refusal replaces the row for 2 s. Solo the same.

#### Scenario: A coconut's line, solo
- **GIVEN** a solo player, offline, holding a knife and a coconut, the coconut selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Sed +15 · Hambre +5 · Energía +10"

#### Scenario: Waste shows before use
- **GIVEN** a solo player at thirst 94, hunger 50 and energy 50, holding a knife and a coconut, the coconut selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Sed +15 (+6 útil) · Hambre +5 · Energía +10"

#### Scenario: Sábila's line
- **GIVEN** a solo player at 90 health with sábila selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Cura quemadura y sangrado · Salud +5", in the order of sábila's effects (its heal added by `bleeding-and-sabila`)

#### Scenario: A drain over time
- **GIVEN** a solo player with manzanillo selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Salud -50 en 60 s"

#### Scenario: The line follows the use the button picks
- **GIVEN** a co-op player with a coconut selected, 0.5 tiles from a downed teammate
- **WHEN** the strip is drawn
- **THEN** the row reads "Levanta · Sed +15 · Hambre +5 · Energía +10"

#### Scenario: Nothing to use
- **GIVEN** a solo player with driftwood selected
- **WHEN** the strip is drawn
- **THEN** the row is empty

#### Scenario: A refusal takes the row
- **GIVEN** a solo player with a coconut selected and no blade
- **WHEN** they press F
- **THEN** "Te falta con qué abrir el coco." shows in the row for 2 s, then the effect line returns

#### Scenario: The line never drifts from the effects
- **GIVEN** every item in the content catalog
- **WHEN** its uses' lines are built
- **THEN** each effect kind the host applies has its words in `hud_text.tres`, and no line names a kind the host skips

#### Scenario: The botija's line names the Músico's five only beside him
- **GIVEN** a player at morale 50 with a botija selected, with no Músico within 5 tiles
- **WHEN** the strip is drawn, and again with a Músico 3 tiles away
- **THEN** the row reads "Ánimo +5 · Hace ruido", then "Ánimo +10 · Hace ruido"; with the Músico 6 tiles away it reads "Ánimo +5 · Hace ruido" again

#### Scenario: Solo, a raw fish nearly full
- **GIVEN** a solo player at hunger 90 and energy 95 with a raw fish selected
- **WHEN** the strip is drawn in Spanish or in English
- **THEN** the row starts with "A veces veneno" or "Sometimes poison", whole, and stays within the row's width
