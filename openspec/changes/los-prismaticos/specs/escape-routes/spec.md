## MODIFIED Requirements

### Requirement: Route finds
An island that offers a route with `island_finds` SHALL lay those items as host pick-ups, one stack per item, on land a player can walk to from the landing, at least 10 steps from it and 8 apart, never scaled by party size. The binoculars swim SHALL lay one pair of binoculars. Solo alternative: none needed.

#### Scenario: The wreck's parts are on the island
- **GIVEN** an island offering the wreck
- **WHEN** its pick-ups are laid
- **THEN** 4 nails, 2 resin and a fuel drum lie on walkable land

#### Scenario: Binoculars on the sandbar
- **GIVEN** exactly one offline player on the sandbar, which offers the binoculars swim
- **WHEN** its pick-ups are laid
- **THEN** one pair of binoculars lies on walkable land at least 10 steps from the landing

## ADDED Requirements

### Requirement: Routes the last island does not offer
A route MAY say it is not offered on the journey's last island (`RouteData.offered_on_last_island = false`); the binoculars swim says so, because a swimmer cannot reach Florida. On the last island such a route SHALL be left out of the island's offered routes, so nobody can start it and none of its finds are laid; its layout SHALL still name it, so no island's layout or hash changes. Solo alternative: none needed.

#### Scenario: No swim to Florida
- **GIVEN** exactly one offline player holding binoculars on the journey's last island, whose layout names the binoculars swim
- **WHEN** they use the binoculars
- **THEN** nothing starts, no binoculars were laid on that island, and the notice row reads "Aquí eso no sirve de na'."

### Requirement: The binoculars swim is found with the binoculars
The binoculars swim SHALL be discovered when a player on the island holds binoculars on a clear day, and SHALL then show its hint (rutas-claras). The binoculars' use SHALL read "Otear" ("Look out").

#### Scenario: Found on a clear day
- **GIVEN** exactly one offline player on the sandbar who picked up its binoculars
- **WHEN** the day is clear
- **THEN** the swim is found and the notice row shows "Con los prismáticos y el día claro se ve la próxima cayería. Nada quien tenga la energía al tope."
