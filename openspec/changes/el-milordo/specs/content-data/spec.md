## ADDED Requirements

### Requirement: Sugar and the milordo
The game SHALL ship *Azúcar* (`azucar`), a material that stacks to 5 and is never spawned by tag, and the *Milordo* (`milordo`), a drink of +20 thirst and +3 Ánimo, the Ánimo at most once a day per player, with no water tag, no hunger, no energy and no revive. The sugar's one use (*Batir*, 5 s) SHALL need a rain cup in the bag and turn the cup and the sugar into a milordo, with no station; a seawater cup SHALL NOT make one. The freighter hull's galley SHALL lay 1 to 2 sugars by the hull. The same with one player offline.

#### Scenario: The galley's sugar
- **GIVEN** one offline player on the shipwreck reef
- **WHEN** they look by the freighter's hull
- **THEN** 1 to 2 sugars lie there with the galley's pot and cans, and they pick them up alone

#### Scenario: Stirred into a rain cup
- **GIVEN** one offline player with a sugar, a rain cup and a seawater cup in the bag and no bench near
- **WHEN** they use the sugar's *Batir*
- **THEN** they hold a milordo, the rain cup and one sugar are gone and the seawater cup stays

#### Scenario: Seawater makes none
- **GIVEN** one offline player with a sugar and only a seawater cup in the bag
- **WHEN** they try the sugar's *Batir*
- **THEN** the use is refused and nothing changes

#### Scenario: Once a day
- **GIVEN** one offline player at thirst 40 and morale 40 with two milordos
- **WHEN** they drink both on the same day
- **THEN** each gives +20 thirst, the first +3 Ánimo and the second no Ánimo
