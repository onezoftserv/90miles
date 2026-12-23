## MODIFIED Requirements

### Requirement: Forcing the lock
A player holding a tool the tool-verb table lets force the lock (pliers, 8 s; a machete, 10 s) SHALL be offered that hold on a closed box instead of the tap, worded as loud. While the hold runs the host SHALL make a noise at the box of the table's radius, times how much noise the one who forces it makes (the Ex-militar's half; the loudest of two), every `force_noise_every_s` seconds, which patrols hear by the existing noise trigger. Letting go opens nothing; the noises already made stand. The finished hold opens the box, spends the tool's wear and drops the same contents the code would have. A lone player forces it by the same rule.

#### Scenario: Solo forces it with pliers
- **GIVEN** one offline player holding pliers at the closed box
- **WHEN** they hold interact for 8 s
- **THEN** the box is shut at 7.9 s and open at 8 s, at least 3 noises of 10 tiles were made at it, and the pliers have one use less

#### Scenario: Letting go
- **GIVEN** the same player 4 s into the hold
- **WHEN** they let go
- **THEN** the box is shut and the noises made so far were made

#### Scenario: Solo, the Ex-militar forces it
- **GIVEN** one offline Ex-militar holding pliers at the closed box
- **WHEN** they hold interact for 1 s
- **THEN** the noise made at the box reaches 5 tiles, not 10

### Requirement: Fixing the broken well
A broken well SHALL give no water. A player with a rope in their inventory holds interact at it for 6 s to fix it: the rope is spent and the well works as the lighthouse well from then on (one cup up every 20 s, never dry). The hold SHALL go at the player's own pace (escape-routes "A repair goes at the mender's pace"): their oficio, their level of Construcción, the pliers in hand, and a companion who mends faster standing within their skill range of the well (Papo, ×2) each divide or lengthen it. A player with no rope gets nothing and keeps nothing spent. The host keeps the well broken or fixed; every client in the run hears the fix, and a joiner reads it with the join state. This changes docs/ISLANDS.md "Chain variants" ("pump broken; Papo fixes it"): any player fixes it, and Papo only shortens the hold. With exactly 1 player, offline, the lone player fixes it the same way.

#### Scenario: Solo fixes the well with the house's rope
- **GIVEN** a 1-player run, offline, on the dark lighthouse, the player carrying the rope from the keeper's house
- **WHEN** the player holds interact at the well for 6 s, then draws
- **THEN** the rope is gone from the inventory, the well is fixed, and the draw gives 1 well cup

#### Scenario: No rope, no fix
- **GIVEN** a player on the dark lighthouse with no rope
- **WHEN** the player holds interact at the broken well for 6 s
- **THEN** the well stays broken and the player's inventory is unchanged

#### Scenario: Papo shortens the hold
- **GIVEN** a player with a rope at the broken well and Papo, a companion with REPAIR_SPEED ×2, standing within his skill range of it
- **WHEN** the player holds interact
- **THEN** the hold takes 3 s

#### Scenario: A client fixes the well
- **GIVEN** a host and a client on the dark lighthouse, the client carrying a rope
- **WHEN** the client fixes the well
- **THEN** the host spends the client's rope and both peers show the well fixed with its bucket up

#### Scenario: A joiner finds it fixed
- **GIVEN** a host who fixed the well on the dark lighthouse
- **WHEN** a client joins the run on that island
- **THEN** the joiner's well is fixed and shows the host's bucket

#### Scenario: Solo, a Mecánico and a Médico
- **GIVEN** one offline player with a rope at the broken well, with no level of Construcción and nothing in hand
- **WHEN** they are a Mecánico, and then a Médico
- **THEN** the hold takes 3 s for the one and 8 s for the other
