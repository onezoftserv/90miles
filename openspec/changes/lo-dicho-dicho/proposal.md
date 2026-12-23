## Why

Several changes of the same day speak of the raft: how it is begun, mended, named, boarded and left. Read side by side after they were joined, 1,650 statements of the game told one story but for a few, and those are put right here:

- **"Ya saliste pa'l cayo de la costa."** Only whoever had NOT left ever read it: it is told to who stays ashore, about the moment they read that the raft went without them.
- **"Dale a la balsa, que se la traga el mar"** on the last bar, said over a raft that needs no work, or that can have none there: the goal row was already sending its player to leave.
- **"Si nos vamos es ahora"** in a squall, over a raft so loose that its launch is refused.
- **"Ponerle algo La Ya Casi."** A whole raft with a name lost the "a" of its prompt.
- **A drum left at the far end** of the raft did not sail, though the raft is right beside it: the game measured from a line of three tiles and she is six tiles long.
- **"Ánimo: Low"** came as news when the language was changed and nothing had happened to the player.

## What Changes

- Whoever stays reads that *somebody* left and for where: "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia."
- On the last bar the player says to get to the raft, not to work on it, in every version of the line.
- A squall, or a breeze with a sail, says to leave only with a raft that may leave (30 or more). With a looser one it says that the patrol is in port.
- "Ponerle algo a La Ya Casi."
- What lies on the raft's deck or within two tiles of any part of it, as drawn, rides with it.
- The mark of low spirits is news when it changes, not when its language does.
- Three requirements of today's changes are put right: a tap that leaves the island with one press instead of a hold (`que-le-falta`), a guest whose phone ends the game (`irse-tambien-cuenta`), and what keeps its words when the language changes (`ultima-vuelta`).
- With exactly 1 player, offline: all of it is the same, but for the heading, which nobody alone is ever told.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: who is told that the heading is set.
- `ui-shell`: the line of the last bar, the mark of low spirits, what keeps its words when the language changes.
- `weather-daynight`: a squall says to leave only with a raft that may.
- `inventory-hud`: a whole raft with a name; a use that leaves the island, with one press instead of a hold.
- `endings-progression`: a guest whose phone ends the game.
- `player-movement`: what rides with the raft.

## Impact

- Code: `rumbo_words.gd` (a comment), `weather_watch.gd`, `raft.gd`, `interact_prompt.gd`, `heavy_loads.gd`, `animo_veil.gd`.
- Data: `hud_text.tres`, `final_sandbar.tres`, `voz_propia.tres`.
- Nothing new goes between players, and no number of difficulty changes.
