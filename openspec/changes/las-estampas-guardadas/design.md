# Design

## Decisions

- **D1 The same picture, built the same way.** `EndingPicture.for_album` writes the small summary a run would have ended with and hands it to the same builder, so a change to an ending's art shows on both.
- **D2 The company is the data's, not the run's.** The profile keeps which endings were read, not who was there. Keeping the party of every run would grow the profile for a picture, so each ending names who stands in its album picture (`album_party`, `album_lost`): three companions for *Todos*, one and an empty chair for *Los que llegamos*, the kid for *El Niño*, nobody for the rest. Whoever looks at it has read that ending, so it tells nothing new.
- **D3 The player is themselves**, in the look picked in "Tu pinta" on the title, or the run's own when the page is opened from its summary.
- **D4 An unread ending shows an empty page with "¿?"**, not a darkened picture: a silhouette on a pier would tell what the hint keeps back.
- **D5 One viewport for each picture, built when first looked at** (up to 33 ms here) and drawn only while it shows, so walking the list costs nothing the second time.
- **D6 One world pixel to a screen pixel**, 320 by 180, the whole picture. On the landing card it is drawn at twice that, but there it fills the screen.
- **D7 The picture stands over the words**, so it does not jump when one hint is three lines long and the next is one.

## Rejected

- Opening the picture full screen: the endings' scene could be read again there, which is a feature of its own.
- Hiding the settings under the two windows: the others dim, and one way is enough.

## Reference games

The clones in `reference/` are not on the machine this was built on, so no file is named here. `lo-ganado` holds what the reference games gave to this page. From **Don't Starve Together** (the wiki's "Compendium" page) the idea kept is that what a player has found is shown as a picture and what is left as a blank; its art, its layout and its words are not used.
