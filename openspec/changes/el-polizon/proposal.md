# Proposal: el-polizon

## Why
Three real windows, played on 2026-12-22. A friend who joined while the others were at sea was put on the island they had just left, alone, with a whole raft to build. The others landed and stood on the next shore, out of play, watching them do it. The co-op review had written "appears at once with the whole state of the run" and missed it. On the island nobody was told that somebody had come, and late in a run a newcomer arrived with nothing while the raft grew by their share.

## What Changes
- With everybody else gone from the island, a newcomer turns up aboard their vessel, as a stowaway. With no place on it (broken, a board, four aboard, a swim) they wait on the next shore and land with the rest.
- Everybody reads who came, with a joke, and the newcomer reads where they are.
- From the second island on they bring their share of a raft: 2 driftwood and 1 rope, once a run.

## Capabilities

### Modified Capabilities
- `coop-networking`: "A newcomer goes where the party is", "A newcomer is announced and brings their share".

## Impact
`game/scripts/net/llegadas.gd` and its tuning, `Crossing.take_on`, `IslandRoutes.join_departed`, the session's join answer, HUD lines, tests. A player who comes back to their own body is untouched. Solo: nobody joins, nothing changes.
