## MODIFIED Requirements

### Requirement: Felo's thing ashore
Felo's thing SHALL be a heavy find ("Heavy loads"): dragged by one player at its own share of walking speed (the fridge 0.25, the chair and the bust 0.3, the toilet, the mattress and the cake 0.4, the bike and the backdrop 0.5; data), carried by two at walking speed, the fridge at 0.6 of it (data), never in a bag, never on water. It lies beside Felo from the moment the island is there and is anybody's: to drag it off is all there is to accepting it. It is drawn as what it is, larger than a find's icon, and its prompt names it. No island SHALL roll one among its finds. Only Felo lays it, on island 1; an island 1 begun again after a capture has it beside him again, as it was the first time, with no rope on it and nothing used up. Left ashore when the party goes, it is gone with the island. With exactly 1 player, offline, one player drags it alone.

#### Scenario: Solo drags the bust
- **GIVEN** one offline player on the crescent with the bust beside Felo, 14 tiles from the raft
- **WHEN** they hold on to it and walk to the raft
- **THEN** it takes 11 to 13 s, and it lies where they let go

#### Scenario: Two carry it
- **GIVEN** two players either side of the chair
- **WHEN** both hold on and walk
- **THEN** both go at full walking speed

#### Scenario: Two and a fridge
- **GIVEN** two players either side of the fridge, and then either side of a float drum
- **WHEN** both hold on and walk
- **THEN** both go at 0.6 of walking speed with the fridge, and at walking speed with the drum

#### Scenario: The reefs roll what they rolled
- **GIVEN** 1,000 reef layouts
- **WHEN** their heavy finds are rolled
- **THEN** each has the find and the cell it had before this change

#### Scenario: Solo, captured on the beach
- **GIVEN** one offline player taken by the patrol on island 1 with the chair beside the raft
- **WHEN** the island begins again
- **THEN** the chair lies beside Felo, and there is one

#### Scenario: Solo, sent back from island 2
- **GIVEN** one offline player who tied the backdrop down at sea, was taken for a yacht with it, and is caught on island 2
- **WHEN** island 1 begins again
- **THEN** the backdrop lies beside Felo, and at sea it is loose and fools the cutter once more
