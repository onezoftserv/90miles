## Context

`nadie-empieza-de-cero` made people stop opening with the same line every run, and `otra-vez-tu` gave them a greeting for a known face. Both are about the past. This change is about the present: what the party has just been through.

## Decisions

- **D1. News is data.** One state `noticias` in a person's dialogue. A line's `slot` is its topic and its `conditions` say when it holds, with the kinds the game already had (a flag, the weather, the kind of island). A new topic is a new line, not a new script. File order is the order of weight: a death is told before the rain.
- **D2. Once a run, for each player, by each person.** A fact told twice is the very thing this work is against. What was told is in the run's save.
- **D3. It takes the place of the small talk, never of business.** The news replaces an ordinary `chat` line, goes before a price or a warning that must be heard, and after the greeting of somebody the person knows. A stranger's introduction, a favour offered or done, a promise and a chat that is itself about the hour (the hurricane blowing) are left as they are.
- **D4. Companions speak up.** They are the ones who were there. The first word comes ten seconds after landing and the next no sooner than a hundred later, from whoever has spoken least, only to players within seven tiles, never in the hurricane and never from somebody frightened, hiding or in the water. After a loss there is a minute with no words. It is a call over the head, heard by all near, and counts as told.
- **D5. The host keeps five flags.** `alguien_murio` holds while a player lies dead, and `alguien_volvio` once one has come back (`el-que-vuelve`); `murio_un_companero`, `se_quedo_un_companero` and `se_partio_la_balsa` (this landing only). Captures, the hurricane and the lamp already had theirs.
- **D6. Two companions may both speak of a death, in their own way.** Sixteen topics for ten companions, and a run has three at most, so a player hears a different voice each time. Four or five of these come up in an ordinary run.
- **D7. The tone.** Nobody laughs at a death, nobody says how it happened, and nobody is silent: Papo saves the drink, Dayana sips her water slowly, El Chino keeps the contact. `test_reirse_de_to.gd` lists the ones that name a death with their laugh.
- **D8. Four rows.** At a hundred and sixty pixels a row, three rows cut a joke short in Spanish. The window already grows with its text and keeps clear of the HUD's windows; the coast guard's own calls stay within three.

## Reference games

- Don't Starve Together (wiki "Quotes" pages, read only for how lines are arranged, as noted in `meter-voices` and `la-esperanza`): each character has their own words for the same event, said over the head. Borrowed: one voice for each event. Rejected: a line for each thing looked at; ours are about what happened to the party.
- DCSS (`mon-speak.cc` `maybe_mons_speaks`, noted in `el-galleguito`): speech is data keyed by speaker and situation, with a chance each turn. Borrowed: the data. Rejected: the chance; ours has a gap, a first say for whoever has been quiet, and says a thing once.
- Shattered Pixel Dungeon (`Ghost.java` and `Shopkeeper.java`, noted in `te-conozco`): what is said depends on the hero and the depth. Borrowed: business first, small talk after.
- Brogue CE: its captives and allies say nothing after they join. Rejected.

No code or text was taken from any of them.

## Risks

- A companion's window over a busy moment: it is a small window, once in a hundred seconds at most, and the HUD's notices keep their place. The hurricane, the one time a player reads the sky every second, is left quiet.
- A line may no longer be true a moment after it is said (the fog lifts). It was true when it was picked.
