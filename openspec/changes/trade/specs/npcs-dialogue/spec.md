# Spec Delta

## ADDED Requirements

### Requirement: Traders
A standing NPC with a trader file SHALL trade. The file lists his offers (an item and count, or a favour applied as effects to the buyer), each offer's worth and stock, how wary he starts, and his reach. When a player's talk with a trader ends, that player's trade panel SHALL open and list the offers with their price in units of the item the player holds out. Ramón (rope, fishing line), Mirta (island 4) and Tito (island 6) are the first three; their lines are handwritten in Spanish and English. One offline player trades alone; no rule needs a teammate.

#### Scenario: Solo, the panel follows the talk
- **GIVEN** one offline player who has done Ramón's favour and holds coconuts
- **WHEN** they talk to him and the talk's last line is dismissed
- **THEN** the trade panel opens with a row for rope, a row for fishing line and a gift row

### Requirement: Paying with what you hold out
A trade SHALL be an intent: the player picks a row and the host decides. The host SHALL check that the asker is alive, standing, has met the trader and is within his reach, read the held item from its own copy of the inventory, and price the offer as its worth times (1 + markup x wariness), rounded up. The player pays in units of the one held item, rounded up, with no change given. On success the host takes the units, gives the goods (what does not fit lies at the trader's feet) or applies the favour, counts the stock, and answers the asker alone with the trader's own line. An item worth nothing, too few units, and an offer with no stock left SHALL each be refused with their own line and take nothing. A client SHALL never change an inventory itself.

#### Scenario: Solo buys rope from a calm Ramón
- **GIVEN** one offline player holding 3 coconuts (worth 2 each) and Ramón with wariness 0
- **WHEN** they choose the rope (worth 4)
- **THEN** 2 coconuts are gone, 1 rope is theirs, and Ramón answers with his `trade_ok` line

#### Scenario: Not enough
- **GIVEN** the same player holding 1 coconut
- **WHEN** they choose the rope
- **THEN** nothing is taken and Ramón answers with his `trade_short` line

#### Scenario: A client's count is not trusted
- **GIVEN** a host and a client whose player holds 1 coconut
- **WHEN** the client asks for the rope
- **THEN** the host refuses from its own copy of that inventory and the client's inventory is unchanged

### Requirement: A gift calms a wary trader
Each trader SHALL start a run with the wariness his file names (0 to 1), shared by the party, and a wary trader's prices are dearer. The panel's gift row hands over one unit of the held item for nothing and lowers his wariness by its worth times his `calm_per_value`. Completing the NPC's own favour SHALL remove the wariness his file says a favour calms. The panel SHALL say when he is wary. NPCs have no group hostility; wariness changes prices only. A lone player calms a trader by the same rule.

#### Scenario: A gift lowers the price
- **GIVEN** one offline player holding chavitos (worth 5) and Ramón at wariness 0.5 (rope costs 5)
- **WHEN** they choose the gift row
- **THEN** one chavito is gone, his wariness is 0 and the rope costs 4

#### Scenario: Stock runs out
- **GIVEN** Ramón has sold his 1 fishing line
- **WHEN** a player chooses it again
- **THEN** nothing is taken and the row reads that it is all gone
