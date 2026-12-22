## ADDED Requirements

### Requirement: Pliers make repairs quicker
A player with a tool in hand whose verb works repairs (the pliers' REPAIR: half the hold, no wear) SHALL hold half as long on a repair hold: a repair route's freeing hold and its care steps that have a hold of their own (the ones a mending companion shortens), a broken well's fix and a cut generator's fix. It multiplies with a mending companion's shortening. A stage whose own tool verb already sets its hold (the almendrón's shaft) keeps that hold with no second half. The tool never wears for it, and the hold's ring on every peer shows the host's hold. Solo: the one offline player bails, fixes and mends alone at that pace.

#### Scenario: Solo bails the wreck in half the hold
- **GIVEN** one offline player at the sandbar's wreck, which bails in 10 s
- **WHEN** they take pliers in hand and hold interact 5.2 s
- **THEN** the wreck is bailed and asks for nails, and the pliers lost no use

#### Scenario: A broken well
- **GIVEN** a broken well whose fix holds 6 s and a player carrying its rope
- **WHEN** the player takes pliers in hand
- **THEN** the fix holds 3 s, and fixing it wears the pliers nothing
