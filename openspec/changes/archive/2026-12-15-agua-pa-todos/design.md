# Design: agua-pa-todos

## Context

`CompanionVitals.step` already runs a flask: at or under `flask_sip_below` thirst it moves up to `flask_sip` units from the flask into thirst. `CompanionKeeper.used` already pours a held item listed in `flask_fills` into the flask and plays `flask_<item>` or `flask_filled`, `flask_full` or `flask_empty`; `prompt_for` already shows the `prompt_flask` form while the held item would pour in. Only Papo's block sets `flask_max`. So the fix is data plus one fallback in `aura_of`, which today returns the flask's aura whenever there is a flask, even an empty id.

## Decisions

- **A flask, not a new "drink" verb.** Handing water straight into thirst would need a new intent, prompt and sync field; the flask needs none and already syncs (`CompanionState.flask`). It also buffers: a cup handed over at thirst 70 is not wasted.
- **60 units, not Papo's 100.** Papo is the man with the flask, and his thirst drains half again as fast; the two later companions carry less so a full flask is about 600 s of thirst, a top-up per island at the reef's pace. Fills are capped at the flask: still and well water fill it (60), a coconut half (30).
- **No rum.** The rum line belongs to Papo's flask and his story.
- **Their own aura stays on.** An empty `flask_full_aura_id` or `flask_empty_aura_id` falls back to `aura_id`, so a flask is additive: Dayana's and El Chino's company does not depend on it, and a dry flask is the badge's job, not an Ánimo penalty. Papo keeps both auras.
- **The badge order is unchanged:** water (thirst at or under 30) before the dry flask, so a dry flask on a well-watered companion reads "El pomo vacío" and a parched one "Tiene sed".

## Reference games

- Shattered Pixel Dungeon, `items/artifacts/DriedRose.java` (`roseRecharge.act`, `charge`): the ghost ally is backed by a resource the player can see and that refills; borrowed: the ally's upkeep is a visible store the player manages. Rejected: refilling from the player's own regeneration, which hides the cost.
- Brogue CE, `Movement.c` `becomeAllyWith` and `freeCaptive`: freed allies have no upkeep and heal like any monster. Rejected: thirst is this game's main pressure, and an ally exempt from it breaks the theme. Borrowed: no ally dies of a rule the player cannot touch.
- DCSS, `monster.cc` `monster::heal`: allies regenerate and eat nothing. Rejected for the same reason as Brogue.
- Don't Starve Together, wiki pages "Follower" and "Pig": a follower stays while the player keeps handing it food, and leaves when the player stops; borrowed: the party keeps a companion going by handing it what it needs, with the time it buys shown. Rejected: a follower that walks away; ours dies, and the ending counts it.

## Risks

- Companions now live past the reef in more runs, so endings with companions (Todos) come more often. The thirst thread's bot cannot recruit companions, so its numbers do not move.
