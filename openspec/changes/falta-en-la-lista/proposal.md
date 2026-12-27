# Falta en la lista

## Why

Pull request 745 put everybody a run may meet on "Lo visto". Read against the game, five of its words do not hold for everybody who reads them:

- "Y contigo llegó una vez" is read too by a player who died before the shore: the landing that is counted is the party's. And its two numbers count different runs, so it could say that you had met in one trip and landed together in three.
- "Alguien que no conoces ... en un cayo que todavía no has visto". The page reads the profile, and the profile counts a run once it is over. Put your first run away for another day and the page tells you that you do not know Ramón, whom you talked to an hour ago, on a cay that you slept on.
- Yunior was looked for on the rocky cay and in the mangrove. He stands on dunes and scrub, and neither has any.
- Ramón's card said that he asks everybody about a blue raft. Whoever met him only beside La Esperanza II never heard of it.

## What Changes

- The landings are said as theirs: "Ya llegó a la Florida una vez." / "They've made it to Florida once."
- What is not there is said to be missing from the list, which is always so: "En el cayo de la costa, por la milla 6, puede haber alguien que falta en esta lista." The same for a way off that leaves from a cay that is not on it.
- Yunior's rule names his cays. He stands exactly where he stood; only the page asks less of the reader.
- Ramón's card: "Habla despacio, con la vista en el agua."

## Impact

- Texts: `lo_visto.gd`, `en_menus.json` and `en.po`, `ramon.tres`. Data: `yunior.tres`.
- Specs: `endings-progression`, `npcs-dialogue`.
- Nothing goes over the network, and no profile and no run changes.
