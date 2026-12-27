## ADDED Requirements

### Requirement: Heat under a grey sky, and with a wound
The heat and burn sets of "Spoken meter lines" SHALL have words of their own (at least one each, a set named with `_nublao`) for while a norte's clouds cover the sky: they say that the heat goes on although no sun is seen. While the player bleeds, the heat sets' `_bleeding` words SHALL be said in place of any other on an island: they name shade, and never send anybody into the water. On an island where no cell gives shade both SHALL have words of their own (`_nublao_no_shade`, `_bleeding_no_shade`) that send nobody to a roof or to shade: under the grey sky they name the water, and while the player bleeds they name the cut first, and the water only for after it is closed. A speaker with their own set of lines keeps it. A player in the water or on a crossing keeps the words of those places. Words only: the meters are the same. Solo the same.

#### Scenario: Solo, hot under a norte
- **GIVEN** exactly one player, offline, on a reef under a norte's clouds
- **WHEN** their Calor passes 50
- **THEN** what they say calls the sky grey and names a roof or the water

#### Scenario: Solo, hot and bleeding
- **GIVEN** exactly one player, offline, who bleeds in the sun
- **WHEN** their Calor passes 50
- **THEN** what they say sends them to the shade and not to the water
