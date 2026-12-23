# Proposal: mijo-y-mija

## Why
Since `se-ve-el-cambio` a player can be a woman and look like one. The game went on speaking to a man. Read whole on 2026-12-23, in both languages, it had about 260 lines that took the player for one ("mijo", "estás mojao", "Devuelto", "you, the fisherman"), said by the companions, the notes, the player's own character and the menus, and four pictures that still drew one: the family's bed, where every sleeper had the same short hair; the window where a trade is picked and the endings kept in *Recuerdos*, which drew the first seat's man for whoever sat elsewhere; and a crew that went on with a saved run, whose looks were dealt again. She also spoke with a man's voice.

## What Changes
- **One wording for everybody first.** Most lines now say the thing and not the person: "Ponche. Y sin desayunar.", "¡Agáchate!", "Quien hospeda guardó el viaje.", "Jugar a solas".
- **Two forms where that would kill the joke.** A text writes both in one mark, `{mojao|mojá}`, and each screen reads the one of its own player, or of whoever the line is about.
- **What people call the player changes by itself**: mijo and mija, socio and socia, compadre and muchacha, in Spanish and in English. "Asere", "mi amor" and "caballero" are for anybody.
- Whoever gives no name is "Balsero" or "Balsera". The nickname, the way they arrived or were lost, and the title of the lone survivor's ending ("Solo", "Sola") are theirs on every screen.
- Whoever sleeps in the family's bed lies there with their own head, one to four of them.
- The window where a trade is picked and *Recuerdos* draw the player's own seat; a kept crew keeps its looks, whoever comes back first.
- A woman's voice is higher than a man's in the same seat.

## Capabilities

### New Capabilities
None.

### Modified Capabilities
- `content-data`: how a text holds both forms.
- `ui-shell`: whose form a screen reads, the name of whoever gave none, the labels.
- `coop-networking`: a kept crew's looks.
- `survival-meters`: who is seen in the family's bed.
- `audio`: the voice.

## Impact
`Habla` (the one place that picks a text), the scripts that picked an `_es` or `_en` by themselves, about 330 lines of content, the menus and their English, the bed's picture and its cover, one number more for each player in a co-op run's save file. Nothing new is sent between players and no rule changes: a copy without this plays with one that has it. A save file from before loads as it did. Solo: everything here is a lone player's too, but the kept crew.
