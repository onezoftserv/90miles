## ADDED Requirements

### Requirement: Set-piece choices as data
A set piece's choices SHALL be data: each `ChoiceData` keeps its words, conditions and effects, and adds `needs` (conditions read when it is asked: a set piece shows the row dimmed and refuses it while they fail), a refusal line and an outcome line (Spanish and English); a `SetPieceData` adds `party_radius_tiles`, the reach within which other players count as present for its choices; a hand-drawn layout's `set_piece_cells` names set pieces by id with their cells; `EffectData.Kind.LAY_VESSEL` (appended) names a vessel recipe in `ref_id` and the fitting it comes with in `param`. The content check SHALL report a set-piece cell naming no set piece, lying off the map or on ground that is not dry and walkable (on a layout or on any of its variants), a `LAY_VESSEL` whose recipe is no vessel built at a site or whose fitting is no vessel fitting, a choice with no id, a repeated id or no words, a choice with needs and no refusal line, and a piece whose panel rows do not fit the panel in Spanish or English.

#### Scenario: The living-room raft loads
- **GIVEN** the content catalog
- **WHEN** it loads `set_pieces/balsa_en_la_sala.tres`
- **THEN** it has three choices with Spanish and English words and outcome lines, the window's needs, a `LAY_VESSEL` of `raft` with `raft_relleno` in two of them, and the content check reports no errors

#### Scenario: A cell naming nothing
- **GIVEN** a drawn layout whose `set_piece_cells` names an id no set piece has
- **WHEN** the content check runs
- **THEN** it reports that cell
