## Why

Something happens to the party (a player dies, a companion is left on a cay, the raft breaks, the coast guard writes them up, a squall comes down) and the next person they meet says the same small talk as on a quiet day. Of the 25 people on the way, three have lines about the hurricane and four about something the player did for them or told them; none says a word about a death, a capture, a lost raft or the rain on their own head. It is also the cheapest way to give a player on their tenth run something new to hear: every run goes differently, so what people say about it does too.

## What Changes

- Everybody who talks has a list of news: lines that hold only while something is true. The ten companions have sixteen topics: a player dead, a player back, a companion dead, a companion left behind, a broken raft, a capture, a squall, fog, a heat wave, the hurricane coming and gone, and the mangrove, the lighthouse with its lamp out, the rocky key, the shipwreck and the last island. Those who stand on an island have the five they could have heard of: a player dead, a capture, a squall, fog and a heat wave.
- In a talk, the news takes the place of the small talk. Each person tells each player a topic once a run. A stranger still introduces himself first, and a talk about a favour, a price or a promise is left alone.
- Ashore, now and then, a companion says its news over its head without being asked, so a player who never presses E hears that somebody noticed.
- The run keeps five new flags about the party (somebody dead, somebody back, a companion dead, a companion left, the raft broken) that any later line can use.
- 230 lines in Spanish and English, in the tone of `reirse-de-to`: the fact stays, the last word is a laugh or a next step.
- The small window over a speaker's head may take four rows instead of three.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "Word gets round" added; "Talk order" names it.
- `guardacostas-stealth`: "Call windows" allows four rows.

## Impact

`game/scripts/npc/news_keeper.gd` (new role), `npc_talk.gd`, `npc_keeper.gd`, `companion_keeper.gd`, `run_snapshot.gd`, `call_windows.gd`, `game/resources/dialogue/*_talk.tres` (25). Words only: no meter, price, route, favour or creature changes.
