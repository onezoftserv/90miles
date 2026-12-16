## ADDED Requirements

### Requirement: The bale's data
The bale SHALL be data. Its set piece (`set_pieces/the_bale.tres`): its name and text in Spanish and English, the crossing context, `min_island` 1, `chance` 0.05 and once a run. Its tuning (`fardo_tuning.tres`): the set piece it rolls (`the_bale`), the flotsam piece it floats (`fardo`), the run flags it sets (`set_piece:the_bale:adrift`, `set_piece:the_bale:agarrado`), how long each line shows (3.5 s) and its two lines in Spanish and English. The crossing tuning's flotsam table lists `fardo` last with weight 0, and the table's weighted draw never deals a row of weight 0. A smugglers file MAY name `comes_for_flag` (the run flag its crew comes for), `met_flag` (the run flag set when they leave after meeting the party) and `price_item` (the item their deal takes, one, instead of everything carried); each is empty by default, and the run's own smugglers name none. The bale's owners are a standing NPC (`npcs/lancheros_del_fardo.tres`) with a smugglers file naming `set_piece:the_bale:agarrado`, `set_piece:the_bale:cerrado` and `fardo`, their own talk file (with an `arrive_notice`), and their own look. Adding them needs no script edit beyond the fields. Solo: read the same.

#### Scenario: The bale's data loads
- **GIVEN** the game's content
- **WHEN** the bale's set piece, tuning, item and owners are loaded
- **THEN** the set piece is a crossing's at 0.05 from island 1, the tuning names `the_bale`, `fardo` and both flags, and the owners' smugglers file names the flag they come for, their met flag and the bale as their price

#### Scenario: A weight-0 row is never dealt
- **GIVEN** the crossing tuning's flotsam table with the bale last at weight 0
- **WHEN** ten thousand pieces are drawn by weight, the rounding fallback included
- **THEN** none of them is the bale

#### Scenario: The run's own smugglers are unchanged
- **GIVEN** the smugglers' file (`npc_smugglers_lancheros.tres`)
- **WHEN** it is loaded
- **THEN** it names no flag to come for, no met flag and no price item
