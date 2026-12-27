## MODIFIED Requirements

### Requirement: Telling the hurricane
On the storm key each peer's HUD SHALL tell the hurricane from the synced weather: while it is warned the weather window reads "Ciclón" with the time left before it comes in (minutes and seconds), and while it blows "Ciclón" with a boss bar of the time it has left; this peer's own player says a line in a bubble only this peer sees when the hurricane is warned (on landing), when it comes in and when it passes (or, with no standing player of its own, the notice row shows the line's short hint). A player who joins or comes back while it is still on its way SHALL say the warning too, for there is time to heed it; one who comes while it blows, or after, is not told what already came. As it comes in, the bar SHALL wait while it would cover something the storm is seen to take (art-pass "The hurricane is seen to take what it takes"), and that line, whose bubble goes wherever there is room, while any of that is in this peer's picture: at most the second and a half that it lasts. On a peer whose own count gets there first, both SHALL also wait for the host's word that the storm is in, 2 s at most. What a player says who has never seen a hurricane (its line in the album) SHALL come after that line and never over it. A refused launch shows the line that nothing leaves until the hurricane passes. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player's HUD tells the same.

#### Scenario: Solo reads the countdown
- **GIVEN** one offline player 30 s after landing on the storm key
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 2:00" and the player said the warning line once

#### Scenario: The storm's bar
- **GIVEN** one offline player 60 s into the hurricane
- **WHEN** the HUD is drawn
- **THEN** a boss bar named "El ciclón" stands three quarters full

#### Scenario: Joining before it comes
- **GIVEN** a host on the storm key with the hurricane warned
- **WHEN** a client's HUD comes up there before it breaks
- **THEN** the client's player says the warning line once, and with the hurricane already blowing it is not said

#### Scenario: Solo, the raft is under the bar's place
- **GIVEN** one offline player whose raft lies where the storm's bar opens
- **WHEN** the hurricane takes it
- **THEN** the bar comes once the raft's pieces are gone, and not before

#### Scenario: Solo, the raft at their feet
- **GIVEN** one offline player who stands north of their untied raft and has never seen a hurricane
- **WHEN** it comes in
- **THEN** no bubble opens while the raft is going, then they say what to do about the storm, and the line for the first sight of it after that

#### Scenario: A guest ahead of the host
- **GIVEN** a client beside the party's untied raft whose own count reaches the storm half a second before the host's word
- **WHEN** the hurricane comes in
- **THEN** on the client's screen the bar opens once and the line is said once, both after the raft has gone
