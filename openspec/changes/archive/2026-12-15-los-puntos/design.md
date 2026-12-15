# Design: los-puntos

## References

- **Shattered Pixel Dungeon** (`Badges.java`, `Challenges.java`): no currency between runs; unlocks only. Rejected as the only channel: points give a choice each run.
- **Brogue CE**, **DCSS** (`skills.cc`): no between-run currency; DCSS spends skill points inside a run only. Borrowed: small, legible steps (a rank is one clear number).
- **Don't Starve Together** (wiki: Skill Tree; `docs/REFERENCE_DST.md` "Skill trees"): "more choices than points", free re-spend at character select, points earned by surviving. Borrowed: more boosts than the 12-point bank can hold at once (22 points buy everything, so the bank forces a choice until many runs), and free give-back between runs. Rejected: long grinds per character.

## Decisions

1. **Points per island, sandbar included.** A first run that dies on island 2 still banks 2 points: the novice bot loses most first runs early, and they should still pay a little.
2. **Purchases stay; the bank is capped, refunds are not.** Earning stops at 12; giving a rank back may lift the bank past 12 so a respec never loses points.
3. **Only knobs every peer already shares.** Downed seconds, a thirst factor and start items are host state; a bigger thirst meter or an extra slot would change every peer's HUD and the inventory sync.
4. **Order-free downed seconds.** On the host, a joiner's spawn (Experiencia) and its carry message can arrive in either order, so the meters' bonus is always recomputed as the level's plus `boost_downed_s`.
5. **The host bounds, it cannot verify** (same call as keepsakes and carry-over).
