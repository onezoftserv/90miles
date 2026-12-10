# Proposal: companion-badge

## Why

`npcs-dialogue` says a rescued balsero follows the nearest player with thirst and health of their own, a need, and a death that marks the ending. The study's "Companion badge" row (wave 2: "rescued companions become a responsibility you can watch"; its HUD table: "each rescued companion gets a row with health, thirst and their need") asks that the HUD carry that weight: a person you took aboard should be on screen like a teammate, not a sprite you check on when you remember.

**What exists today, plainly.** No NPC travels with the party. `NpcData.companion` (`CompanionData`, `CompanionStatusData`) is a data model with no reader: no NPC file in `game/resources/npcs/` has a companion block (Ramón and the other NPCs there are traders and standing characters at their POIs), `EffectData.Kind.JOIN_PARTY` is interpreted by nothing, and no node follows a player or keeps a companion's meters. So this change cannot show a real companion. It builds what the HUD needs and the contract a follower must meet, tested with a stub.

## What Changes

- **A data contract, `CompanionState`** (`game/scripts/npc/companion_state.gd`): what a peer knows about one NPC travelling with the party: the NPC's id, health and its cap, thirst (0 to 100), whether it has meters at all, whether it is alive, and the ids of its active statuses. A companion is any node in the group `party_companions`, inside the run's session, that answers `companion_state()` with that object or its dictionary form. A bad answer (wrong types, no id, a number that is not finite) is no companion. `CompanionState.starting(npc)` gives the starting state from an NPC's companion block.
- **What they need, `CompanionNeed`**: worked out on each peer, most urgent first: gone; an active status that means they must be carried on a crossing ("No puede caminar"); an active status an item cures ("Pide sábila", the item's own name); thirst at or under 30 ("Tiene sed"); health at or under 40 % ("'Tá mal"); else nothing.
- **A badge per companion, `CompanionBadges`**: in the left column under the raft chip (or under the meters window while there is no chip), the meters window's width, one thin window of the kit each, 21 px tall, at most 3 (the run's companion budget): the name, a health bar over a thinner thirst bar as a teammate's block has, and the need in orange. A companion with no meters shows no bars. One who is gone shows the name greyed and "Ya no 'tá", no bars. With no companion the list is hidden, which is every real run today.
- **Numbers and words are data**: `game/resources/companion_badge_tuning.tres` (the two need lines, the size, the colours, the refresh, every word in Spanish and English).

## Solo

The badges are one peer's HUD reading what it holds; a solo player offline sees the same badge for a companion travelling with them (`test_companion_badge.gd`, exactly 1 player). Nothing here needs a teammate. The rule the badge reports that will need one, carrying a companion who cannot walk onto a crossing, belongs to the change that builds followers, and that change must state its solo alternative.

## What is missing (for the change that builds followers)

1. An NPC with a `companion` block (no NPC file has one).
2. A follower: a node that walks after the nearest player, joins `party_companions` and answers `companion_state()`. `NpcBody` is a standing NPC with a talk point; it does neither.
3. The host's side: something that interprets `JOIN_PARTY` and `LEAVE_PARTY`, drains a companion's thirst (`thirst_drain_mult`), applies and cures statuses, and syncs the state to clients (the badge reads only what a peer holds; nothing is synced by this change).
4. The run summary's "Compañeros" counts stay 0 until then.

## Calls made without the owner (review after playing)

1. **Left column, under the raft chip**, not beside the teammates in the top right: the teammates' panel grows downward with the party and is hidden solo; the left column is the player's own "what I am responsible for" stack (my meters, my raft, my people).
2. **No count and no word about death.** A companion who is gone reads "Ya no 'tá", greyed, for as long as their node reports it; nothing is tallied on the HUD.
3. **The need is one line, the most urgent.** A thirsty companion with a twisted ankle shows the ankle's cure.
4. **Read four times a second**, not every frame.
