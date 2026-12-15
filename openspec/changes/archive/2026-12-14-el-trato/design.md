# Design: el-trato

## Context

docs/CHARACTERS.md, Rodríguez: "*El trato del capitán:* on a later island, if Caridad's letter is in your inventory, he recognizes the handwriting and lets you pass once." His backstory says why: he grew up in Baracoa, was Caridad's student, and keeps her old navigation textbook on his bridge.

What is built:

- Rodríguez is met only in a whole-party capture (`npcs/rodriguez.tres`, presence aboard the vessel, dialogue `beat_la_captura`). `CaptureScene._resolve` walks the states open → act → plea → outcome; each state plays its highest-priority entry whose conditions hold for the scene's party (ties: the first listed), and the entry with no next state is the outcome whose effects run in `_finish`. A player's line is said by the standing player who passes the entry's first ANY_PLAYER condition (higher morale, then join order).
- The table today: open has Marisol's softening (priority 10, closes the scene with the release, once a run, flag `captura_marisol`) and four openings; act has the formal reading; plea has the Médico (2), the Maestro (1) and nobody (0); outcome has the release (3: a standing Maestro or Médico at morale 60 or more; flags, TRAVEL_NEXT_ISLAND), el-acta's stay (2), the car's return (1) and the return (0).
- Caridad's letter `carta_de_caridad` (la-farera): one a run, kept when its carrier goes overboard, read by her ending roles (told, kept, *Devuelto*).
- The final crossing's whole-party capture ends the run as *Devuelto* with no scene (el-estrecho).
- `IslandTravel.release()` lands the party on the next island; when none is named it calls `end_off_the_chain`, which ends the run without marking a landing, so `EndingScene.pick` returns NONE and the summary has no ending card.

## Goals / Non-Goals

**Goals:**

- The favour as data on `la_captura`: who triggers it, once a run, what it does, what it says, in Spanish and English, singular and plural.
- It never costs the party a better outcome, and it never ends a run with no ending.
- The endings remember it.
- Solo, offline, plays it all; on a host and clients every peer sees the same lines and gets the same ending.

**Non-Goals:**

- No talk with Rodríguez outside a capture, no new item, no art, no sound.
- No change to the final crossing (still *Devuelto*, no scene).
- No change to what a taken captive loses (the letter is no keepsake and goes with everything else, as la-farera built it).

## Decisions

### D1. The favour is a plea of `la_captura`

"On a later island" reads as "in a capture after the lighthouse key": Rodríguez only meets the party when he catches it. So the favour is one more plea entry, data only, and it plays wherever the scene plays (islands, and crossings that are not the final one). Rejected: an island talk with Rodríguez, which would need him standing somewhere he never is.

### D2. A standing carrier shows the letter

The entry's first condition is ANY_PLAYER HAS_ITEM `carta_de_caridad`, so the carrier is the one who answers him (if two players held one, the plea's rule picks: higher morale, then join order). As with the plea, the carrier must be standing: a downed carrier's letter is not seen. Solo, the lone player carries it or nobody does.

### D3. Once a run: `captura_trato`

The entry sets run flag `captura_trato`, and holds only while it is unset, like `captura_marisol`. Run flags already mirror to every peer and travel into the run summary (los-finales), so the endings can read it.

### D4. Precedence: Marisol, then a plea that passes, then the letter

- Marisol's softening (open, priority 10) closes the scene before any plea, so with her aboard the first capture is hers and the letter waits.
- A standing Maestro or Médico at morale 60 or more pleads as before: the favour's entry carries a negated copy of the release's check (ANY_PLAYER, negate: nobody passes), so it holds only when nobody would plead. The plea is free and can pass at every capture; the letter passes once. Spending it when a plea would pass anyway wastes it.
- Otherwise the favour (plea, priority 3, above the Médico's 2) plays and closes the scene itself, so el-acta's stay, the car's return and the return never come.

Rejected: the letter first (it would burn the once-a-run favour on a capture the party wins anyway).

### D5. The outcome is a release

Same effects as a passed plea: `captura_previa`, then TRAVEL_NEXT_ISLAND; nothing is taken, the fire sources included, and the car is not sunk. His off-to-port line (el-acta: every outcome ends with it) and a formal acta line close it. His own line says "Sigue pa'lante, que yo no te vi", which holds on any island, the last one included (D8). The favour's entry closes the scene by itself, so its conditions are written once and plea and outcome can never disagree.

### D6. He hands the letter back

"Guárdala, que esa carta tiene que llegar": the carrier keeps it, so Caridad's letter roles in the endings still play. Rejected: Rodríguez keeping it to post himself, which would take the letter's own ending lines away.

### D7. Spent, said aloud

After the favour, a capture of a party that still carries the letter, when nobody can plead, plays one line from him in the plea step ("Y ese sobre guárdalo, que lo de la maestra ya 'tá paga'o. Una vez es una vez.") and goes on to the outcome as without it. The entry also carries the negated plea check, so a passing plea is never hidden behind it. Without the line, a player would show the letter at the second capture and learn nothing.

### D8. A release with no island ahead sets the party down where it was caught

Guardacostas-capture wrote "the run ends as leaving that island does" when the coast cay was the last island. With the journey, leaving the last island is the final crossing, but the release ends the run off the chain: no landing, no ending card. A favour, a plea or Marisol that frees the party on the last island would end its run with nothing.

Now, when an outcome travels onward and no island follows (IslandTravel's `next_id` is empty), `CaptureScene._finish` treats it as el-acta's stay: every living player stands on this island's landing cells (`release_here`, the patrol sent to port), the scene ends, the outcome's effects run except TRAVEL_NEXT_ISLAND, nothing is taken, and the visit's acta flag (`ya_hay_acta`) is set, as a capture's travel sets it. The party makes the final crossing itself.

The scene asks through a seam, `has_next_island` (a `func() -> bool`), which IslandTravel sets where it sets `in_final_crossing`; CaptureScene never names IslandTravel (the load-cycle rule). Unset, it reads true, so a scene with no travel behaves as before. `IslandTravel.release()` keeps its own fallback (end off the chain) for a direct call or an island that fails to resolve.

Rejected: counting the release as a landing (Rodríguez does not ferry anyone to Florida, and it would skip the final crossing); keeping the old rule (a run with no ending after the best outcome).

### D9. One line in each ending, not a credits role

Each of the five scenes gets a narrator line gated on `captura_trato`, after its other epilogue lines and before the credits slot (Todos: before Yusnavy's `inning`). The four landings share one text, as the galleguito, almendrón and piling lines do: that night Rodríguez draws a little star in the margin of Caridad's book, like the ones she gave students who learned (her lesson's Polaris). *Devuelto* has its own: no handwriting helps on the boat that takes the party back (the final crossing's cutter, el-estrecho).

Rejected: an `EndingRoleData` on Rodríguez. Roles fill a slot in NPC id order and `rodriguez` sorts after `el_chino`, whose "Fin de la transmisión" must stay the last credit; and his dialogue file is the capture scene.

### D10. Text rules

Spanish first. In person Rodríguez speaks Baracoa Spanish with contractions (pa'lante, 'tá, to'l, paga'o), and the acta line is formal (the `_acta` suffix, no contractions). Singular and plural by PLAYERS_AT_LEAST 2, as the rest of the scene. No digits. Every line fits the scene panel (seven rows of 49 glyphs) in both languages. No real people.

## Reference games

- Shattered Pixel Dungeon, `Blacksmith.Quest` (`actors/mobs/npcs/Blacksmith.java`): the quest's reward is a stored `favor` the player spends, and `completed()` gates what he says afterwards. Borrowed: an NPC's help as a favour spent once, and his lines changing once it is spent (D3, D7). Rejected: a favour spent in parts (ours is one release).
- DCSS, pacification (`monster::pacified()` in `monster.cc`, `pacified_leave_level` in `mon-movetarget.cc`, the `_pacification_*` helpers in `spl-goditem.cc`): a hostile made peaceful stops fighting and leaves the level instead of dying. Borrowed: the enemy lets the party go and walks away, no fight (D5, with el-acta's patrol standing off). Rejected: pacifying as a repeatable roll (ours is a fixed condition, once).
- Brogue CE, `freeCaptive` and `becomeAllyWith` (`src/brogue/Movement.c`): freeing a shackled captive is one deliberate act with a message. Borrowed: release from captivity as one scripted beat the game names. Rejected: the freed side becoming an ally (Rodríguez never joins).
- Don't Starve Together, wiki page "Bunnyman": what a player carries changes how an NPC treats them. Borrowed: a carried item (the letter) changes the captor's treatment, checked when he meets the party (D2). Rejected: an aura that holds all the time (ours is read once, in the capture).

## Risks / Trade-offs

- [The favour's entry closes the scene from the plea state, which `test_capture_data.gd` pins as always going to the outcome] → re-pin with a dated exception, as Marisol's open entry has.
- [The negated plea check is a copy of the release's check; if the plea's bar moves, the copy must move too] → `test_el_trato.gd` compares the two checks' children so a change to one fails until the other follows.
- [D8 changes the old "Released from the last island" scenario] → the two tests that pin it are re-pinned with the reason; the direct `release()` fallback keeps its own test.
- [A capture on the last island now stays on the last island] → the visit's acta flag is set, so a second capture there that fails sets the party down again with fire taken (el-acta), and the patrol stands off after each: the loop stays bounded as on any island.
