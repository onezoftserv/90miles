## Context

`de-tu-a-tu` made what others say to a lone player speak to one person, and `test_de_tu_a_tu.gd` holds it. Nothing held what the player says themselves.

## Reference games

- **Shattered Pixel Dungeon**: borrowed. The hero is "you" everywhere (`actors.hero.hero.name` in `actors.properties`), with an ally beside or without.
- **DCSS**: borrowed. An ally is "your" somebody (`DESC_YOUR`, `mon-info.cc`), and what the player does is "you" all the same.
- **Brogue CE**: borrowed. Freeing a captive (`freeCaptive`, `Movement.c`) says what "you" did and what you gained, and never "we".
- **Don't Starve Together** (wiki: Character quotes): borrowed. The same quotes serve alone and in company, and each character speaks for themselves.

## Decisions

1. **One wording and not two.** A second line for a party would have to be written, translated and tested for each, and one that fits both is there every time.
2. **The feats stay everybody's.** The libreta of each player in the party holds the feat; "Cayó el Tigre" is true for whoever hit it and for whoever watched.
3. **The rule is a test** that reads feats, weather, norte, sight lines, landing lines, the bat and the set pieces, in both languages.
4. **Aboard it stays.** The raft and whoever is on it move as one, and "nos dejó la atarraya" is how a Cuban alone on a raft talks.
