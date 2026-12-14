# Spec Delta

## ADDED Requirements

### Requirement: Pool water and boiled water
A cup of pool water (`agua_de_piscina`) SHALL give 25 thirst when drunk (1 s) and, with a 50% chance, make the drinker sick: 20 health lost over 30 s, the status raw meat gives. It never revives a downed player. Set on a lit fire's sticks it becomes a cup of boiled water (`agua_hervida`) in 20 s, as raw food roasts. A cup of boiled water gives 25 thirst and carries no risk, and it revives like the rain cup ("Fresh-water revives"): on a downed teammate within 1 tile, or by a solo player on themselves in a last stand, it stands the player up at 30 health and then applies the drink. Both stack 4 to a slot and weigh 0.5 each. A solo player draws, boils and drinks alone. (`docs/ITEMS.md` gains both rows.)

#### Scenario: Solo, boiling pool water
- **GIVEN** exactly one offline player holding 2 cups of pool water beside a lit fire with empty sticks
- **WHEN** they put the cups on the sticks and take them off 20 s later
- **THEN** they hold 2 cups of boiled water and no pool water

#### Scenario: Raw pool water can make the drinker sick
- **GIVEN** a player at 50 thirst drinking a cup of pool water with the sick roll forced to come up
- **WHEN** the drink is applied
- **THEN** their thirst is 75 and they are sick, losing 20 health over the next 30 s

#### Scenario: A solo last stand on boiled water, not on pool water
- **GIVEN** one offline player in a last stand holding a cup of pool water and a cup of boiled water
- **WHEN** they try the pool water on themselves, then the boiled water
- **THEN** the pool water does nothing and stays in their bag, and the boiled water stands them up at 30 health

### Requirement: An item names the word its sticks prompt says
The sticks' prompt SHALL use the word the held item names for it; an item that names none reads "Asar:" ("Roast:") as before. Pool water names "Hervir:" ("Boil:"). Taking anything off the sticks still says "Quitar del fuego:" ("Take off the fire:"). The word follows the item in the player's hand, on every peer, and is the same for a lone player.

#### Scenario: Boil, not roast
- **GIVEN** a player holding a cup of pool water beside a lit fire with empty sticks
- **WHEN** the sticks' prompt is read
- **THEN** it reads "Hervir: Vaso de agua de piscina" in Spanish and "Boil: Pool water cup" in English, and with raw fish in hand it still reads "Asar:"
