# Spec Delta

## ADDED Requirements

### Requirement: Recipes of a background
A recipe MAY name the backgrounds that know it (`RecipeData.backgrounds`). A recipe that names none SHALL be known to every player. A recipe that names some SHALL be known only to players of those backgrounds and to players the run has taught it. A player SHALL be offered, at a workbench, at a raft and as a ground craft, only recipes they know, and the host SHALL refuse to start any other recipe for them whatever the request says, spending nothing. Working a build site or a raft job a teammate opened is not gated. No recipe a run needs to be won (the raft, a mend, a fire, a water structure, the refining recipes) SHALL name a background. Solo: one offline player has their own background's recipes, what the run teaches them, and every recipe a run needs. Co-op: each player is checked by their own background, so a mixed party covers more.

#### Scenario: A solo Médico makes suero and no maracas
- **GIVEN** one offline player whose background is Médico at a workbench with 2 cocos, 1 driftwood and 1 sea grape
- **WHEN** the host is asked for Maracas de coco, then for Suero casero
- **THEN** the first starts nothing and spends nothing, and the second starts and, 12 s later, gives 1 suero casero

#### Scenario: Every background can win
- **GIVEN** each of the six backgrounds in turn, alone and offline
- **WHEN** the player's known recipes are listed
- **THEN** the raft, its mend, the fire, the fogatica, the rain catcher, twisting rope, braiding rags and splitting hardwood are all there, and exactly one recipe that names a background

#### Scenario: The host checks a client's own background
- **GIVEN** a host who is a Mecánico and a client who is a Médico at the bench with the inputs
- **WHEN** the client asks the host for the Músico's recipe
- **THEN** nothing starts on the host, and the client's own recipe starts when asked

### Requirement: Learning a recipe in a run
An effect of kind TEACH_RECIPE SHALL make its subject know the recipe it names for the rest of the run; with the target PARTY or ALL_PLAYERS every player of the session learns it. Learning happens on the host, is told to the peer that owns the player, and is never kept between runs. Teaching a recipe the player already knows, or an id that is no recipe, changes nothing. An NPC's favour and a found text MAY carry the effect: Ramón's favour teaches the party to salt the catch, and the mechanic's page teaches its reader the caulking and is not used up, so it can be handed to a teammate. Solo: the one player learns from both alone.

#### Scenario: Ramón teaches a solo Médico
- **GIVEN** one offline Médico on the first reef who has met Ramón and carries 2 driftwood
- **WHEN** they hand the wood over
- **THEN** Ramón says how the catch is salted, and the player can now make Salar la pesca and still no maracas

#### Scenario: The page teaches and stays
- **GIVEN** one offline Maestro carrying the mechanic's page
- **WHEN** they read it
- **THEN** they know Calafateo, the raft's list offers it, the page is still in their inventory and the notice row reads "Aprendiste: Calafateo"

### Requirement: A found page
The run SHALL lay each found text of `found_pages.tres` as a pick-up beside its point of interest, on a dry cell a player can walk to, on the first islands of the run that have that point (as many as the entry says; the mechanic's page: one, beside the empty raft). The host lays it after the island loads; the island's shape and its other pick-ups do not change. An island that loads again gets its page again. Solo and co-op are the same.

#### Scenario: Once a run, beside the first empty raft
- **GIVEN** one offline player
- **WHEN** they reach the sandbar, the coast cay, the first reef and the second reef
- **THEN** only the first reef has the page, within 6 tiles of its empty raft; restarting that reef lays it again
