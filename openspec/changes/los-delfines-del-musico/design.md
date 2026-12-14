# Design: los-delfines-del-musico

## Decisions

- **Closer means a wider reach.** The pod's sighting stays where it surfaces (its place is synced and drawn on every peer); what changes is how far from it a rider may stand and still be taken. +4 tiles (10 instead of 6) is the width of a short swim, which a party that already found the pod at dawn can close.
- **Data, by background.** A dictionary on the route keeps the rule in the route's file, so another route can name its own background later (a fisherman's boat for the Pescador) with no code.
- **Whole party.** Any living Músico in the party widens it for everyone, as his songs reach the whole party (`sabor`).
- **The pod and the tiger.** The dolphins route already sets `shark_multiplier` 0 (no reef shark follows the pod). Her pass is a shark pass, so the same field keeps her off: a route with no shark gets no tiger pass, read in `Crossing.launch` where her hit is applied.

## Reference games

- DCSS: allies and gods whose presence changes what monsters do (Beogh's orcs, Fedhas' plants), and the `Charm` of a song (`spell_fx.cc` "Song of Slaying" for the ally). Borrowed: one character's presence changes how a creature behaves for the party.
- Shattered Pixel Dungeon: the Huntress' innate sight and the Bard-like effects of some artifacts. Little to borrow.
- Brogue CE: allies that keep certain monsters away (`MA_AVOID_CORRIDORS`, discord). Rejected: nothing in Brogue makes one predator flee another.
- Don't Starve Together (wiki pages "Wes", "Dolphin" in the sea content, and "Pan Flute"): music that changes creatures' behaviour. Borrowed only as the idea that music draws or calms animals; nothing else.
