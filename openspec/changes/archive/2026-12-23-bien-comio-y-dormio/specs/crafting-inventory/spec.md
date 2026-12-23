## ADDED Requirements

### Requirement: Hot food heals a little
Food that comes off a fire SHALL give health to whoever eats it, at once, besides its hunger: 5 for a small bite (cooked crab, cooked turtle eggs, the grapefruit steak), 10 for a roast (cooked fish, hutía, iguana) and 15 for a pot dish (sancocho, salted or seasoned too). Food eaten raw, dried, canned or off the tree gives none, and neither does the pot's bad dish; noni and sábila keep their own. Turned food gives its share as it does of every gain ("Spoilage"). A hurt player may eat hot food on a full stomach for the health alone. The numbers are in each item's file. One offline player eats alone.

#### Scenario: Solo, hurt and full
- **GIVEN** one offline player at 50 health with hunger 100 holding a cooked fish
- **WHEN** they eat it
- **THEN** health is 60, hunger is 100 and the fish is gone

#### Scenario: Solo, a fish that has turned
- **GIVEN** one offline player at 50 health holding a cooked fish that is *pasao*
- **WHEN** they eat it
- **THEN** health is 55

## MODIFIED Requirements

### Requirement: Eating the batch's foods
A player SHALL get from each food and edible plant of the batch the hunger and other meter changes `docs/ITEMS.md` gives, and, because it restores hunger, the meal energy (+10). A solo player eats alone, and one unit is used up per meal.

#### Scenario: A solo player eats cooked fish
- **GIVEN** one offline player with hunger 40, energy 40 and health 50 holding 2 cooked fish
- **WHEN** they eat one
- **THEN** hunger is 75, energy is 50, health is 60 and they hold 1 cooked fish

#### Scenario: Guanábana feeds, waters and cheers
- **GIVEN** one offline player with hunger 50, thirst 50 and morale 50 holding a guanábana
- **WHEN** they eat it
- **THEN** hunger is 75, thirst is 65 and morale is 60
