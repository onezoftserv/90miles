# Spec Delta

## ADDED Requirements

### Requirement: Ánima keys
While the local player is dead and watches a living teammate in co-op, the HUD SHALL show one hint line above the watching line naming three keys (interact: Señalar, use: Avisar, give: Arrimar) for the device in use, and pressing one SHALL ask the host to do it at the spot the player looks at: the mouse's place in the world on a keyboard, the walk stick's lean from the watched teammate on a gamepad, kept within reach of that teammate. The local player sees a faint cursor at that spot; nobody else does. A player who only waits on the shore has no such keys. Solo: the HUD has no ánima keys, hint or cursor.

#### Scenario: Dead and watching
- **GIVEN** a co-op player whose body died and who watches a teammate
- **WHEN** they press interact
- **THEN** one ask to point is sent, at a spot within reach of the watched teammate

#### Scenario: Alive, or solo
- **GIVEN** a living co-op player, or a solo player
- **WHEN** they press interact
- **THEN** no ask is sent and no hint line shows

### Requirement: Ánima marks
Every peer SHALL draw what the host says an ánima did, in the world, faint and brief: a pale ring where they pointed, pale streaks blowing across the spot of a warning from the threat's side with a quiet cue, and a small puff where a nudged item came to rest. Each fades and is gone within the mark's time (data). The marks are drawing only.

#### Scenario: A mark fades
- **GIVEN** a mark just shown
- **WHEN** half its time passes, then the rest
- **THEN** it is fainter, then gone
