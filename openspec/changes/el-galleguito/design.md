## Context

- `creature-perch-ride` (archived 2026-11-14) built everything the gull does, and ships only a test gull, `tests/fixtures/content/creatures/galleguito_prueba.tres`. That covers the `PERCH_RIDE` brain (`perch_ride.gd`), the crossing roll (`CrossingCreatures`), the sighting effects (`Sightings`), the run flag, the carried-item negate counter and the drawing on a rider's head (`CreatureLook._place_on_head`). The owner's call at the time was "fixtures only (data and art in content-batch-12)".
- The spec already holds the shipped gull: creatures-ai "Final gull", "Perch ride", "Perch ride details" and "Carried-item immunity". It rides every final crossing once a run, gives +10 Ánimo per player and the flag, and has a 50% roll per 60 s on one food item from the strip. The *Pluma de galleguito* spares its holder.
- The final family exists since `las-noventa-millas`: island 6 of every run, the final bar or the buoy. `GameShell._on_route_started` attaches the crossing roll with the departing island's family on every crossing, so a creature file with a crossing rule on the final family rides with no code.
- Already waiting on the flag:
  - the five endings' epilogue lines ("El galleguito se baja primero y sube la playa caminando...");
  - `ending_todos`'s picture layer, which draws a gull when `galleguito_a_bordo` is set.
- The island gull's frames (`seagull_frames.tres`) have `idle_*` and `move_*` from `seagull.png` (the TTH cells, standing and flapping), and `swoop_*`, `flee_*` and `return_*` from `seagull_flight.png` (the spread-wing cells). `CreatureAnim.pick` tries `<state>_<facing>`, `<state>`, then `move_*` while the drawn position moves, then `idle_*`.
- The spoken watch lines are said by HUD watches that read synced state and send nothing. Two ways exist:
  - `VariantWatch`, `LightningWatch` and `FloodWatch` speak for the peer's own player only, of what that peer alone met (its island's variant, a strike near it, its tide);
  - `MeterVoices` runs on every peer over every player, from the replicated meters, so a teammate's line shows over them with no message sent.
- The BESTIARY gives four lines and the seagull's codex line ("El mismo que te robó el cangrejo en el primer cayo. Ahora quiere que lo lleves."). That codex line speaks of the galleguito, and the shipped seagull never used it.

## Goals / Non-Goals

**Goals:**
- Every run's last crossing carries the shipped gull with the spec's numbers, and the endings' galleguito lines and picture finally show.
- Its four lines are said by the right player on each peer, solo included, from data.
- It looks right with no new picture: standing on a head, flying round the deck.

**Non-Goals:**
- The pajarito and the pájaro bobo (the other birds of content-batch-12).
- A black-hooded laughing gull sheet, or a laugh sound of its own.
- Theft lines for the island gulls, the pelican or the remora.
- Any change to the endings, the Strait or the perch ride's rules.

## Decisions

### D1. The shipped gull takes the spec's numbers from the test gull

`galleguito.tres` copies `galleguito_prueba.tres`:
- `PERCH_RIDE`, `NEUTRAL`, air, 6 tiles/s, follows the vessel;
- 4 s of circling (two laps of the 2-tile circle at 6 tiles/s);
- held food, 60 s, 50%;
- +10 Ánimo once a run and `galleguito_a_bordo`, both by sighting;
- an INTERACT shoo counter of 5 s;
- a crossing rule on the final family at chance 1, not hostile;
- `max_per_run` 1.

It adds what a shipped creature needs:
- the feather's ITEM_CARRIED → NEGATE counter, as on `seagull.tres`;
- the codex description, the hint, the sight line and the codex order 36 (its BESTIARY number);
- `state_sound_ids` PERCH → `gull_squawk`, so it squawks as it lands;
- a row in `apuntes.tres`.

Rejected:
- **Riding other crossings.** The docs give it only the last one.
- **A distance band on the rule.** The final family is only ever island 6, so the band adds nothing.

### D2. Its own frames, cut from the gull's sheets

`galleguito_frames.tres` points at the two existing sheets:
- `idle_*` and `perch_*` are the standing cells;
- `circle_*`, `hop_*` and `hover_*` are the spread-wing flight cells;
- `move_*` are the TTH flapping cells, kept as the fallback.

Its art entry:
- names `circle`, `hop` and `hover` airborne, lifted 15 px (the island gull's lift);
- names `perch` its perched state, so no shadow is drawn;
- keeps the island gull's shadow numbers.

Why: with the island gull's frames, `CreatureAnim.pick` finds no `perch_*`. The perched gull would play the flapping `move_*` cells whenever its rider walks, since its drawn position moves with them, and the standing cells only when still. Circling would also flap with the small TTH cells rather than the flight cells the island gull swoops with.

Rejected:
- **New art (a black hood).** The BESTIARY makes it "the same one that stole your crab", and the endings' layer draws the island gull's cell. A hood can come with an art pass.
- **Adding the animations to `seagull_frames.tres`.** The island gull would carry states it never enters.

### D3. Its lines are data on the creature

CreatureData gains a "Perch ride" group:
- `perch_rider_line`, `perch_seen_line`, `perch_theft_line` and `perch_dropping_line`, each a `DialogueLineData`;
- `perch_dropping_after_s`.

A `DialogueLineData` already carries Spanish, English, the clean variants and `text_in(locale)`, so las-malas-palabras' setting and the English work unchanged. A line left null is never said. The content check (`check_perch_lines`, public so a test can hand it a creature) reports:
- lines on a creature that does not ride perched (they would never be said);
- a line without both languages;
- a dropping line and its time that do not come together.

Rejected:
- **`beat_galleguito.tres`** (CONTENT_MANIFEST's planned lore beat). A DialogueData is played as a scene (the capture's beat), and a scene would stop the last crossing. The four lines fall at four moments, not in one beat. The manifest's line is closed as "the lines live on the creature".
- **Plain strings like `sight_line_es`/`_en`.** That is ten fields with the clean variants, and the clean pick would be written again.

### D4. A HUD watch says them, on every peer, over every player

`PerchWatch` (scenes/ui) follows `MeterVoices`: every peer runs it over every player. The gull is one shared thing on one raft that everyone sees, and its lines are an exchange between players (the rider says it landed, a teammate answers), so each peer shows the whole exchange. The HUD makes it, binds it to the session and passes it the screen flag. It reads only state every peer already has, for every perch rider in the session:
- `perch_peer`: whose head it sits on;
- `theft_serial` and `theft_peer`: see D5;
- the riders' and the gull's positions, to find a witness of the landing (within 7 tiles, the album's sight).

The moments:
- **Rider line:** `perch_peer` turns to a peer whose head it has not sat on yet. Once per head and gull, so a shoo and a land again on the same head do not repeat it.
- **Seen line:** its first landing. It is due 2 s later, so it answers the rider's line, and its speaker is chosen then: the first living rider in peer order, other than the rider, within sight of the gull. `peer_ids()` is sorted and the positions have settled by then, so every peer names the same one. Chosen at the landing itself, a client could still hold a teammate's position from before the crossing launched (the co-op test found it). Once per gull; alone, nobody says it.
- **Theft line:** `theft_serial` grows; `theft_peer` says it. At each theft; at most two in a crossing.
- **Dropping line:** the watch's own clock of seconds the gull has sat on its rider's head reaches `perch_dropping_after_s`, counted per head. Once per gull.

How it speaks:
- The first look at a gull records its state silently, so a joiner, or a watch bound mid-ride, tells nothing old.
- A line waits while a screen is shown or a bubble is over the player, as MeterVoices waits.
- A waiting line is dropped when its gull is gone.
- A player who cannot speak says nothing (it is flavour, unlike the variant line, which falls back to the notice row).

Rejected:
- **Each peer's own player only (the `VariantWatch` way).** A client would see its player say "Se me sentó en la cabeza..." and never the teammate's answer, and the host would see a gull land on a client in silence. Those watches speak of what one peer met alone; the gull is met by all.
- **Every rider who sees the landing says the seen line.** With four players, three would say the same line at once.
- **Lines sent by the host (an RPC with the text).** That is a new message for flavour text, and every peer already has what it needs.
- **Lines from the brain on the host.** The host would speak for clients' players on its own screen only.

### D5. A theft every peer can see: `theft_serial` and `theft_peer`

The theft is the one moment a client cannot read from what it already has. The robbed player's strip loses a food item, but eating one looks the same. `PerchRide._roll_theft`, after a take, grows `Creature.theft_serial` and sets `theft_peer` to the robbed rider's peer. Both are appended to the creature's sync list only for perch riders, as the patrol boat's serials are only for patrol boats, so no other creature sends more.

The peer rides with the serial because a shoo can land between a theft and the next sync (0.1 s). Read alone, `perch_peer` would then name the wrong head.

Rejected:
- **`voice_serial`.** CreatureMood draws the stray dog's "¡JAU!" as it grows.
- **The carried dictionary.** It is host-only, and syncing a dictionary costs more than two ints.

### D6. The theft line is generic

The BESTIARY's line is "¡Oye, esa galleta era mía! ...Bueno. Peaje es peaje.". No galleta exists: what it takes is the first food in the strip (a coconut, a fish, a can). Naming the item would need gendered Spanish per item. "¡Oye, que eso era mío! ...Bueno. Peaje es peaje." keeps the toll joke.

### D7. The dropping is a line only

No Ánimo, no status, no item and nothing synced: each peer times the rider's head from `perch_peer`, so every peer says it at about the same moment. "Small effect, never a survival lever" (BESTIARY); the +10 Ánimo on landing stays the gull's one effect.

40 s: the last crossing runs up to 150 s (the crossing's 120 s cap plus the Strait's 30 s), and the gull lands about 4 s in. So a rider who keeps it hears the dropping before the first theft roll at 60 s, and a shoo that moves it to another head moves the clock too. The clean variant: "¡Me ensució el galleguito! ...Bueno, dicen que es buena suerte."

### D8. The words

- **Sight line** (said once ever, by the album, as it circles): "¿Un galleguito aquí afuera? Entonces la tierra 'tá cerca." It is under 70 characters for the bubble, and the shore-bird idea comes before the seen line repeats it in full.
- **Rider and seen lines:** the BESTIARY's, with 'tá for está (Cuban speech).
- **Codex description:** the BESTIARY's codex line, plus where and what it takes.
- **Hint:** the shoo, a bundle or cooler keeping food safe (the strip is what it takes from), and the feather.
- **Libreta note:** it picks the head of whoever carries the most food, and a tied bundle keeps food from it.
- **English names:** the gull's name is "Laughing gull", and the feather keeps "Gull feather", as the endings say "the gull".

### D9. Nothing new for the run bot

The gull never changes the crossing's speed, drift, threats or outcome. The bot never shoos, and loses at most two food items. No rule.

### D10. Bands

Every run's last crossing now carries the gull: +10 Ánimo for each rider, and up to two food items gone. The shipped bands were measured on the same seeds, main (7545d17b) against this change: careful (`--policies=attentive --sight=11`) 1–20 and four players 1–10, compared run by run.

| Lane | Main | This change | Band |
|---|---|---|---|
| Careful, 1 player, seeds 1–20 | 9/20 (45%) | 9/20 (45%) | 35–55% |
| Four players, seeds 1–10 | 4/10 (40%) | 4/10 (40%) | 35–55% |

All 30 runs end the same way, on the same path, at the same second, with the same losses by cause (thirst 8, hunger 4, drowning 3, the hammerhead 2). The gull rides every last crossing the bot takes: a probe of careful seed 4 with `steal_chance` set to 1.0 lands without the two grapefruits the shipped run carries. At 0.5 it took food on 7 of the 13 winning runs' last crossings (careful 3 of 9: two raw fish, one raw fish, one sea grape bunch; four players 4 of 4: two conchs, a lobster and an egg, a conch, a raw fish). A run ends at the landing, so what it takes there decides nothing. One careful run (seed 8) landed with one raw fish more than on main: the gull's rolls share the crossing's dice with the other passing creatures, so another roll there came out differently. Nothing tuned.

## References

- **Brogue CE, `Combat.c` `specialHit` (`MA_HIT_STEAL_FLEE`).** Every theft is told in the message log ("%s stole %s!"). Borrowed: a theft is always told, here in the robbed player's own voice. Rejected: the monkey's flight with the item (the perch ride keeps the gull aboard), and naming the item (D6).
- **Shattered Pixel Dungeon, `Thief.steal()`.** The theft is a warning line in the log (`GLog.w`, "stole"). Rejected: a log line; our players speak in bubbles.
- **DCSS, `mon-speak.cc` `maybe_mons_speaks` and `dat/database/monspeak.txt`.** Monster speech is data keyed by monster and situation, rolled by chance each turn. Borrowed: lines as data keyed by moment. Rejected: a chance per turn; each of ours has one moment and is said once.
- **Don't Starve Together, the wiki's "Quotes" page** (our notes, "Examine lines"). A short line overhead carries the tone at little cost. Borrowed. Rejected: one line per character; v1 is handwritten, one line per moment.
- **Don't Starve Together, "Birds".** Birds land near players and flee from them, and the ocean bird never lands on boats. Noted only: ours inverts it on purpose, the one bird that rides a head.

## Risks / Trade-offs

- **[A busy last crossing]** Meter voices or the album's first-sight line may be over the player as the gull lands. → The line waits for the bubble to go, and is dropped only if its gull is gone (the crossing ended).
- **[The theft line on a client comes a sync after the strip changes]** → Up to 0.1 s. Both reach the client on the creature's synchronizer, and the line is flavour.
- **[Bands]** Every run's last crossing changes. → Measured (D10): no lane moved, and every run ends as on main. The gull only adds Ánimo and takes at most two food items on a crossing that ends the run.
- **[Tests that run a last crossing through the shell]** They now meet the gull, and an ending reached in them may now carry its epilogue line. → The full suite runs before the PR, and any test that pins an ending's exact lines is re-pinned with the flag in mind.
