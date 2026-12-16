## ADDED Requirements

### Requirement: Stirring an item into another
An item use MAY have the action *Batir* (`MIX`): the item is stirred into something its conditions ask for, and its effects make the result. Such a use SHALL run like any other use (its conditions, its hold, its effects, spending the item) and SHALL be named *Batir* / *Stir* on the HUD and the item card. The same with one player offline.

#### Scenario: The verb is named
- **GIVEN** an item whose use is *Batir*
- **WHEN** a player looks at it in the inventory, in Spanish or in English
- **THEN** the use reads *Batir* or *Stir*

#### Scenario: No bench needed
- **GIVEN** one offline player on the shipwreck reef, which has no workbench, with a sugar and a rain cup
- **WHEN** they use the sugar's *Batir*
- **THEN** it makes a milordo

#### Scenario: Refused for the ordinary reasons
- **GIVEN** one offline player with a sugar and no rain cup
- **WHEN** they try the sugar's *Batir*
- **THEN** it is refused as any use whose condition fails, and the sugar stays
