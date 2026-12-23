## Why

Three readers of the second look (2026-12-23) stopped at the same place, the first landing:

> Puntos de experiencia: +6 (tienes 6). Gástalos en Recuerdos.
> Nivel 0 (era 2). Llegaste, y el mar se picó: eso es respeto.

One press later the Recuerdos page opens on "Experiencia 0 de 8". Whoever has played another game reads that they won 6 experience, are level 0 of 8 and went down two for winning. The number is not theirs: it is how much the sea eases for somebody who keeps losing. Two opposite things had one name, and one thing had two.

Then, for whoever has every boost:

- "Tienes 12. Ya compraste todo lo que ayuda: ahora le ponen nombre a la balsa", after runs 5, 6, 7, 8 and 9. What each run brought was no longer said, nor that nothing more fits: some 25 points were lost without a word. In English, "now they name your raft" read as if somebody else did it.
- "El mar todavía no te afloja nada" to a player with eight landings.
- "Lo aprendido: Pes 1 · Con 2 · Nav 2", which nobody can read who has not seen the menu.

## What Changes

- **The level is "Ayuda del mar"** on the summary and on the Recuerdos page: "Ayuda del mar: 0 (antes 2). Llegaste, y el mar se picó: eso es respeto.", "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles."
- **Points are "Puntos"** everywhere, as they already were on their own page. "Experiencia" stays in code and in the design documents.
- **The points line has two parts: what there is, and what it is for.** What the run banked is always said, and so is a full bank, on both pages.
- **With every boost bought it names what they buy:** "Te alcanza pa' ponerle a la balsa «La Insumergible», en Recuerdos.", another name each run, until the first thing for the raft is bought.
- **What was learned is in whole words** on the Recuerdos page, as on the summary.
- After a landing the page no longer says the sea has eased nothing "yet".

## Impact

- Specs: `endings-progression` "Experiencia levels (world easing)", "Experiencia points": words only.
- Code: `summary_screen.gd`, `recuerdos_screen.gd`, `run_summary.gd`, `raft_shop.gd`, `herencia.gd`, the title's hint for Recuerdos.
- No level, price, cap or saved value changes.
