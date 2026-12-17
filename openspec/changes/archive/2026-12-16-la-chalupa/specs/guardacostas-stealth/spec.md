## ADDED Requirements

### Requirement: A boat whose dinghy was stolen
When players steal a squad's dinghy (escape-routes "Steal the guard's dinghy"), the host SHALL leave its boat without it for the rest of the stay: the boat's synced `dinghy_stolen` is set, so no peer draws that dinghy again; its squad, if still searching, heads back to the landing at once with its leaving call; once every soldier is back there they go aboard with no row (the soldiers leave the island as at any row-out, and a captive still sitting on the landing is taken as at any row-out), and the boat resumes its lap where it stopped. Until the island is left, that boat SHALL land no squad again: an alert on land, smoke, a seen launch or the vigilance's sweep does not dock it (its light, its chase at sea and its other boats' squads are unchanged). Solo: the same with the one player gone in the dinghy, or still on the island.

#### Scenario: The squad comes back to nothing
- **GIVEN** a host and a client, the client's player gone in the stolen dinghy and the host's player still on the island, the squad searching inland
- **WHEN** the dinghy leaves
- **THEN** the squad heads back to the landing, no peer draws the dinghy, and once the soldiers are back they are gone and the boat is on its lap

#### Scenario: No second landing
- **GIVEN** a boat whose dinghy was stolen this stay, back on its lap, and a fire lit within its smoke distance
- **WHEN** it sees the smoke
- **THEN** it alerts but docks no squad

#### Scenario: Solo, nobody left behind
- **GIVEN** one offline player who stole the dinghy
- **WHEN** the dinghy leaves
- **THEN** the boat's dinghy is stolen and its squad heads back, and the island is left as after any route

### Requirement: Rodríguez remembers the dinghy
In every capture scene of a run that stole a dinghy (the run flag `set_piece:patrol_dinghy:robada`), Rodríguez SHALL open with the dinghy instead of the first or second-capture opening, in the singular or the plural as any line: «¿Tú no eres el de la chalupa? Esa chalupa 'taba a mi nombre. Todavía 'toy llenando el informe.», with the act's formal note «Se hace constar la sustracción de una embarcación auxiliar propiedad del Estado.» A persuasion check that passes SHALL then not release the party: the pleading player's plea is shown, and Rodríguez answers «Muy bonito to' lo que dices, pero la chalupa no me la devuelve nadie. Pa'trás, pa'l cayo de antes.» and the scene ends as a failed check does (the return to the previous island, the confiscation); a party that crossed in the almendrón gets the car variant instead, as a failed check does. The scene's other ways out are unchanged and still release the party: Marisol's opening, a second acta on one visit, and Caridad's letter (el-trato), which now also plays for a party whose plea the dinghy spoiled. Solo: one player hears it in the singular.

#### Scenario: Solo, remembered
- **GIVEN** a solo player with no background in a run that stole a dinghy
- **WHEN** they are captured
- **THEN** the scene opens with the dinghy line in the singular and ends with the return to the previous island

#### Scenario: No plea after the dinghy
- **GIVEN** a solo Médico with morale 70 in a run that stole a dinghy
- **WHEN** they are captured
- **THEN** the Médico's plea is shown, Rodríguez refuses it with the dinghy, and the player restarts the previous island

#### Scenario: The letter still holds
- **GIVEN** a solo Médico with morale 70 carrying Caridad's letter, in a run that stole a dinghy, the letter's deal unspent
- **WHEN** they are captured
- **THEN** Rodríguez lets them go for the letter

#### Scenario: A second acta still holds
- **GIVEN** a solo Médico with morale 70 in a run that stole a dinghy, restarted on an island by a capture with no crossing since
- **WHEN** they are captured again there
- **THEN** the staying outcome plays (Rodríguez will not sign two actas so close together) and the player stands on that island in play

## MODIFIED Requirements

### Requirement: Persuasion check
The host SHALL decide `la_captura` by one check: it passes when a captured, standing player has the Maestro or Médico background and morale 60 or more, and then that player's plea is shown. A player with no background never passes. A party that used the almendrón and fails gets the car variant (escape-routes "Almendrón capture"). In a run that stole a guard's dinghy a check that passes still shows the plea but releases nobody (guardacostas-stealth "Rodríguez remembers the dinghy"). With 1 player, only that player is checked.

#### Scenario: No background, no way out
- **GIVEN** a solo player with no background and morale 90
- **WHEN** they are captured
- **THEN** the check fails and they restart the previous island

#### Scenario: One good speaker is enough
- **GIVEN** a host and a client both captured: a Maestro with morale 50 and a Médico with morale 70
- **WHEN** the check is made
- **THEN** it passes, and the Médico's plea is shown

#### Scenario: The car went down
- **GIVEN** a solo run that crossed in the almendrón, whose player is captured with the check failing
- **WHEN** the scene plays
- **THEN** the car variant's lines play and `almendron_hundido` is set

#### Scenario: The plea after the dinghy
- **GIVEN** a solo Maestro with morale 80 in a run that stole a guard's dinghy
- **WHEN** they are captured
- **THEN** the check passes and the Maestro's plea is shown, but the party is sent back as when it fails
