# Design: alfredo

## Shape

Doctor Alfredo rides on the companion framework (`papo` to `marisol`). He adds:

- **A daily dose**: four pure `CompanionData` fields, `doses` in the state contract (synced on the body), a dawn step in the keeper, a hand-over through the talk point, the need DOSE.
- **A new item**: `pastillas_vencidas`, sold by two traders.
- **Plant identification**: `CompanionSkill.identifies_at`, read by the item card.
- **A swim limit**: `CompanionKeeper.swims_too_far`, giving `max_swim_tiles` its first reader.
- **One ending slot**: `pier`.

## Decisions

1. **Where he stands.** Decided: on the rocks (terrain ROCK, `stand_terrains`) of a reef cay, island 5 or 6, because CHARACTERS has him "on the lighthouse key arguing with Caridad about Martí" and neither the lighthouse key chain nor Caridad is built. A lighthouse stands on rock, the reef cays all have a rock patch (Yusnavy's decision 1), and the rocks keep him off the landing. Islands 5 to 6 because a doctor is worth most late, when wounds pile up, and the pill clock then runs over only a few days.
2. **Chances with six in the lot.** Decided: Alfredo 0.2; Dayana and El Chino from 0.45 to 0.4; Yusnavy and Tania from 0.3 to 0.25; Marisol stays 0.25. Over seeds 1 to 400: 174 runs of one, 126 of two, 100 of three; Dayana 157, El Chino 158, Yusnavy 123, Tania 104, Marisol 104, Alfredo 80 (Dayana and El Chino together in 48; Dayana in 115 of seeds 1 to 300). The lot bounds in `test_el_chino.gd`, `test_dayana.gd`, `test_tania.gd`, `test_yusnavy.gd` and `test_marisol.gd` are re-pinned with dated comments, wide enough for one more companion at the same budget.
3. **Heals at 2x Dayana.** Decided: HEAL_PER_NIGHT ADD 60, Dayana's 30 doubled, through the night's rest she already uses (`CompanionSkill.heal_per_night_at`, best of the companions near). Beside both, the best (his) counts; they do not stack, as Papo's factors do not.
4. **Identifies plants.** Decided: I checked: plants carry `identify_group` and the UNKNOWN tag, and the only thing UNKNOWN does today is hide the item card's notes (`ItemCardText`); no identify game is built. So his skill is: while he stands within his skill range (6 tiles) of a player, that player's card shows an unknown plant's notes and drops the unknown note (new ability IDENTIFY_PLANTS, `CompanionSkill.identifies_at`). The card reads the synced companion bodies, so it works on every peer with no message. The manzanillo's card says "La manzanita de la muerte" beside him and nothing away from him.
5. **Reads expired medicine.** Decided: no expired-medicine pickups exist, so a new small item, `pastillas_vencidas` (MEDICINE, no use of its own: only the doctor knows whether they still work). He reads them: handed to him, a bottle is a day's pill. Its icon is drawn by hand to the master palette (an amber bottle, white cap, a label with a red cross), listed in `art/items/License.txt` and `tools/art/item_icons.json`.
6. **Where pills come from.** Decided: he joins with 3 in his bag (CHARACTERS gives him a bag of pills in the ending), and Mirta (island 4) and Tito (island 6) sell them, value 4, stock 2 each. Traders, not island finds, because a new spawn row would change every generated reef and its pins; traders are data and already on the reef. Recorded as follow-up 6.2.
7. **The daily pill.** Decided: at each dawn (the night's end the keeper already watches for Yusnavy's rest) while he stands on an island with the party, he takes one (`daily_item_id`, `doses` minus one, his `pill` call) or, with none, loses `daily_miss_health` (20) and calls `no_pill`. Aboard a crossing at dawn nothing happens: crossings last a minute and companions have no body at sea. He holds at most 7; a full bag takes none.
8. **No healing without pills.** Decided: while out of pills his health does not regenerate (`CompanionVitals.step`), because a day is 720 s and the companions' slow regeneration (0.05/s) gives back 36 a day, more than the 20 a missed pill takes; without this the need would cost nothing. Thirst still drains and hurts him as usual. From full health, five pill-less dawns kill him.
9. **The state contract.** Decided: `doses`, an int (a whole float reads), absent means NO_DOSES (-1, a companion with no daily dose), any other type is no companion, clamped to 99. Synced on the body, as `fled` and `afraid` are.
10. **The badge.** Decided: a new need DOSE ("Sin pastillas" / "Out of pills"), after HURT and before the fire and the flask, because thirst and a wound kill sooner than a missing pill, which only bites at dawn.
11. **Handing pills over.** Decided: a player holding the pills sees "Darle las pastillas a Doctor Alfredo" on his talk point (`prompt_dose`) and the hold gives one (`dose_given`); with a full bag he says so (`dose_full`). A talk while he has none plays `no_pills_talk`.
12. **His heart: no running, no long swim.** Decided: `can_run` false (the walk only, as Dayana's ankle). `max_swim_tiles` 20 is now read: a swimmers' route whose swim (its shortest length at the crossing's scroll, Yusnavy's measure) is longer is refused, so neither the binoculars swim (120 tiles) nor the dolphins (120) take him; the raft, the boats and the turtle do. CHARACTERS says "cannot swim" and the brief "cannot swim long"; with every built swim over 100 tiles both read the same, and the number leaves room for a short swim later.
13. **Ending: the pier.** Decided: *Los que llegamos* gains a `pier` slot right after "En el muelle alguien trae café", which he fills when he arrived: he speaks at the pier, as he once did in '94. *Todos* gains the same slot after the head count, because a run where nobody is lost and he arrives gets *Todos*, never *Los que llegamos*, and his speech belongs in both.
14. **Ending: the chair.** Decided: dead, his open bag of expired pills on the empty chair (CHARACTERS). Left behind he took his bag with him, so the chair gets a different line: someone says "en Hialeah" and goes quiet.
15. **Flags.** Decided: `companion_alfredo_alive`, `companion_alfredo_left_behind`.
16. **Art.** Decided: composed from the tracked MetroCity people parts (`body_man`, skin row 0, `outfit_tee_shorts`, `hair_0`) with a white guayabera ramp from DB32 (white, pale blue, grey-blue, dark grey). No new pixels.
17. **Voice.** Decided: Spanglish, "en Hialeah" in most lines, swears in English ("shit", "fuck", "damn", each with a soft variant), prays in Spanish (la Virgencita, la Caridad). Satire hits the system (the family doctor with no aspirin, the borders, Cuban tablets that outlast the government); Martí, a 19th-century poet, is quoted only with his own well-known line ("la patria es ara y no pedestal") for the old man to argue with; nothing is invented for a real person.
18. **Run bot.** Decided: no bot rule. He stands on the rocks of a late reef and joins only on a talk the bot never makes.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `items/scrolls/ScrollOfIdentify.java`: an unknown item becomes known through a specific means. Borrowed: an expert who makes the unknown known. Rejected: a consumable that identifies one item for good (his knowledge works only beside him).
- **Brogue CE**, `src/brogue/Items.c`, `identify` and `autoIdentify`: items reveal what they are by use or by an outside source. Borrowed: identification as information shown on the item, not a change to it. Rejected: learning a kind for the rest of the run.
- **DCSS**, `crawl-ref/source/item-name.cc`, `identify_item_type`: an item type known once is shown with its real name and description. Borrowed: the card shows the notes once known. Rejected: per-kind memory.
- **Shattered Pixel Dungeon**, `actors/buffs/Weakness.java` and `Poison.java`: a condition that costs health or strength on a clock until treated. Borrowed: a periodic cost that one item answers. Rejected: per-turn damage (his is once a day, at dawn).
- **DCSS**, `crawl-ref/source/mon-util.cc`, `mons_class_can_regenerate`: some creatures do not regenerate at all. Borrowed: a companion who stops healing by himself while his condition is untreated. Rejected: a permanent flag (it lasts while he has no pills).
- **Don't Starve Together**, wiki page *Wormwood*: a character with an unusual relation to healing items. Borrowed: one character whose health depends on something the party must keep finding. Rejected: everything about plants growing.
- **Don't Starve Together**, wiki page *Healing Salve*: a crafted or found item that restores health. Borrowed: medicine as an item handed over. Rejected: its numbers and recipe.

## Risks

- A party that never meets Mirta or Tito has only his three pills: three days, then five more before his heart gives out. That is the clock CHARACTERS asks for; the badge and his calls make it visible.
- The traders' stock is per island: a party that skips their island gets no pills there.
- The card's identification shows notes the player could not read before; plants still act the same whether known or not.
