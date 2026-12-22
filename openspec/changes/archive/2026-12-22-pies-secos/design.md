## Context

- `IslandSign.read()` runs on the host for a sign whose POI names read effects, after checking its own copy of the reader. The piling's lands +5 Ánimo and the run flag `pilote_leido`.
- An NPC on an island is one of two bodies: a standing `NpcBody` (`NpcKeeper.body_of`) or, once it has joined, a `CompanionBody` (`CompanionKeeper.body_of`). Both call out over their heads through `CoopSession.call_shown`, drawn by the HUD's `CallWindows`; players speak in `CoopSession.show_bubble`.
- `NpcRole` is the pattern for a keeper of one people rule: a child of `NpcKeeper` at a fixed name on every peer, with its own RPCs.
- Tomás on the last island takes the status `quedarse` and does not walk. Ramón stands on the last island of every run (`last_island` rule), three or more cells from the landing, unless he already travels with the party. The board is six tiles out in the flats.
- `docs/ISLANDS.md` says "Tomás or Ramón in the party"; `docs/CHARACTERS.md` gives Ramón's lines "at El pilote without Tomás", with no word of the party.

## Goals / Non-Goals

**Goals:** the two written exchanges, heard by every peer, in most runs that read the board, solo included, from data.

**Non-Goals:** effects of any kind; choices; lines for other companions or signs; a run-bot rule.

## Decisions

### D1. Ramón counts standing, not only in the party
He joins only through his photo, and on the last island at that, so "in the party" would hide the exchange from nearly every run. `CHARACTERS.md` asks only for Tomás's absence. `ISLANDS.md` is reworded to match. Rejected: requiring the party (the lines would almost never be heard).

### D2. The order is data: Tomás, then Ramón
`PoiData.sign_talk_npcs` lists NPC ids; the first with a living body on the island speaks. It is chosen when the exchange starts, so if Tomás dies before it, Ramón takes it. Rejected: both exchanges in one run (the second repeats the joke).

### D3. The lines live in each NPC's own talk file
The state `call_sign_<poi id>`, played in order, holds the NPC's lines and the player's (`speaker_id` `player`, as in `beat_la_captura`). The `call_` prefix puts them under the people tests' call-window limit (three rows of 30). Rejected: lines on the POI (its data would hold two people's speech) and a new dialogue file (no reader needs one).

### D4. It waits for earshot: 8 tiles
The host remembers who read the board on this island and checks each physics step: a reader who can act and speak and is not held, within 8 tiles of the speaker, starts it. Eight tiles keep both speakers on screen (the view is 40×22) and is reached on the way back to the raft, since Ramón stands near the landing. Rejected: playing at the read itself (Tomás does not walk and Ramón may be a screen away, so the calls would point off screen) and letting any nearby player answer (the middle lines answer someone who has read the ruling).

### D5. The host starts it, each peer paces it
One RPC names the POI, the NPC and the reader's peer. Every peer plays the state's lines in turn, each after the one before has had its time (`CallWindows.show_s`, or the bubble's own reading time). A peer holds its queue while its HUD has a screen, a note or a panel up, so the reader never misses a line under the board's own note. If a speaker's body goes, or this peer's player leaves the island, the rest is dropped. Rejected: the host sending each line on its own clock (it cannot know a client's note is open).

### D6. Once a run, kept by the host
The role lives under the run's travel, so a plain record of the POIs already talked about lasts the run. No run flag: nothing reads one. Readers are forgotten with the island; a board read again after the island loads anew counts again.

### D7. The words
Tomás's come from `CHARACTERS.md`. His first line opens with a year, as every story of his does ("En el noventa y cinco": the accord of May 1995, `docs/LORE.md`), and the year of its end is spelled out. Ramón's "aquí arriba" becomes "ahí arriba", since he says it from the bar.

## References

The reference clones are not in this container; the entries below come from notes in earlier archived changes and `docs/REFERENCE_DST.md`, not a fresh reading.

- **DCSS, `mon-speak.cc` `maybe_mons_speaks`** (noted in `el-galleguito`): speech as data keyed by speaker and situation. Borrowed. Rejected: its chance per turn; this has one moment.
- **Brogue CE** (noted in `el-galleguito`): events are told in the message log. Rejected: a log line; our people speak over their heads.
- **Shattered Pixel Dungeon** (noted in `el-galleguito`): events are told as log lines (`GLog`). Rejected for the same reason.
- **Don't Starve Together, "Quotes"** (noted in `el-galleguito`): a short line overhead carries the tone at little cost. Borrowed.

## Risks / Trade-offs

- [A reader leaves by the raft without passing within 8 tiles] → the exchange is not heard; it is flavour and carries nothing.
- [The last tide's warning or a meter line is over the player] → the player's line waits until the bubble goes.
- [Two peers pace apart] → by the time a note stays open; nothing depends on it.
