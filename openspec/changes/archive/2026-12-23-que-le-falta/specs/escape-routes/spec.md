## MODIFIED Requirements

### Requirement: The binoculars swim is found with the binoculars
The binoculars swim SHALL be discovered when a player on the island holds binoculars on a clear day, and SHALL then show its hint (rutas-claras). The binoculars' use SHALL read "Irse a nado" ("Swim away") and SHALL be a hold of 1.5 s.

#### Scenario: Found on a clear day
- **GIVEN** exactly one offline player on the sandbar who picked up its binoculars
- **WHEN** the day is clear
- **THEN** the swim is found and the notice row shows "Con los prismáticos y el día claro se ve la próxima cayería. Nada quien tenga la energía al tope."
