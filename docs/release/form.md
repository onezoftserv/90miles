# itch.io's form, box by box

What to put in each box when the page is made (January), so that it takes minutes. The names are those of [itch.io's own help](https://itch.io/docs/creators/getting-started), read on 2026-12-22; the form may say one or two a little differently, and its help does not name every box. Save it as **Draft**: nothing is public until somebody presses Public.

| Box | What goes in it |
| --- | --- |
| Title | `90 Millas` |
| Project URL | `90-millas` |
| Short description or tagline | `Ninety miles from Cuba to Florida on a raft you built yourself. A survival roguelite for 1 to 4. En español e inglés.` It is what the listings show beside the name |
| Classification | Games |
| Kind of project | Downloadable |
| Release status | Released, on the day. Until then whatever it offers for a game that is not out |
| Pricing | `$0 or donate`, suggested donation `4.99` |
| Uploads | the zip that the Build workflow makes, one file, with **Windows** ticked and nothing else: tick only what we tested. Not marked as a demo. The one put here in January is changed for the final one ("The day, in order", in [README.md](README.md)) |
| Description | [page.en.md](page.en.md) and under it [page.es.md](page.es.md), what stands between the two rules: from "You told your mom it was a hotel job in Varadero." ("Le dijiste a tu vieja que era un trabajo en Varadero.") to the paragraph in italics. **Copy them from github.com as they are shown there, not from the file:** the box does not read Markdown. Afterwards check that the titles are "Header 2" and the table came out whole; if not, write it as a list. First line of all: `En español, más abajo.` The page has one description for everybody, and most of its visitors read English |
| Genre | Survival, if it is there; if not, Adventure |
| Tags (10 at most) | roguelite, co-op, singleplayer, pixel-art, 2d, top-down, comedy, crafting, procedural-generation, cuba. If the Genre had to be Adventure, `survival` in place of `2d`. The language goes in Metadata, not here. Take the ones it suggests as you type; no name of ours among them |
| AI disclosure | yes: graphics, sound, text and code were made with its help. Nothing is generated during play |
| Community | Comments. The page tells players to paste there what broke |
| Visibility | Draft |

After the first save there is a second page of boxes, **Metadata**:

| Box | What goes in it |
| --- | --- |
| Languages | Spanish, English |
| Inputs | keyboard, mouse, gamepad |
| Average session | about an hour, if it asks |
| Multiplayer | 1 to 4 players; local network and online, each on their own computer. Not on one screen |
| Accessibility | what is true today: configurable controls, colour-blind friendly marks, subtitles for sounds. To see them before ticking: "Controles", "Cambiar teclas" for the first, and "Ajustes", "Sonido", "Escribir en pantalla lo que suena" for the third. The marks have no setting: a shape, a word or a number always says what their colour says |
| Adult content | no. The page itself says 16 and up, and why |

## Pictures

The Claude makes them and sends them to you in the chat. (They come out of `python3 -I tools/page/page.py --godot godot`, in `build/page/`.)

| Box | File |
| --- | --- |
| Cover image | `covers/itch-cover.gif` (630×500, the size it advises). In its lists it plays when the mouse is over it: the raft rides the swell and a fin goes by. If the box refuses it, or it shows badly on a phone, the same one standing still: `covers/itch-cover.png` |
| Gameplay video | the address of the final `trailer-en.mp4` on YouTube, as **Unlisted** until the day and Public then (a Private one does not play on the page). `trailer-es.mp4` goes up too, and its link goes on the first line of the Spanish text |
| Screenshots | it advises three to five: `01-almendron`, `02-guardacostas`, `03-pelota`, `04-balsa`, `05-patrulla`, from `shots/en/` |
| Banner, in "Edit theme" | `covers/itch-banner.gif`, or `covers/itch-banner.png` if something moving over the text bothers whoever reads it. It takes the place of the title, so the name is in it |
| Inside the description | three that move and have no words, from `moving/`: `almendron.gif` under "What you're in for", `cangrejos.gif` after that list, `caguama.gif` above "Playing together". Only in the English text, which comes first: the Spanish one is the same page. Each is 560 wide, the whole column, and under the 3 MB that itch.io takes |

## YouTube, twice

One film for each language, uploaded as soon as the final trailers exist, because itch.io's form asks for the address. In YouTube Studio: "Create", "Upload videos". A new account has to confirm a phone number before YouTube takes your own picture for the film, and the page's address may show there as plain text that nobody can press: both are normal.

| Box | `trailer-es.mp4` | `trailer-en.mp4` |
| --- | --- | --- |
| Title | `90 Millas: tráiler` | `90 Millas: trailer` |
| Description | `Son noventa millas en una balsa que armaste tú. Solo o con tres socios. Y tu vieja no sabe na'.` and the page's address on a line of its own: go back and add it as soon as the draft exists | `Ninety miles on a raft you built yourself. Alone, or with three friends. And your mom has no idea.` and the page's address too |
| Thumbnail | `covers/trailer-card.png` | the same |
| Made for kids | No | No |
| Visibility | Unlisted; Public on the day | the same |

## Colours, in "Edit theme"

The title screen's own evening. Text and links stand 12 to 1 against the column.

| Box | Colour |
| --- | --- |
| BG | `#202031` |
| BG2, the column of the text | `#22293f`, opaque |
| Text | `#fdecdf` |
| Link | `#f9f235` |
| Buttons | `#9f5629` |
| Headers | `#f9f235` |
| Fonts | a plain one for everything: the pixels are in the pictures, and the text is long |

## Before showing it to anybody

1. Get the draft's **secret link**: press "Save & view page"; it is at the top right of the page while the page is not public. Copy it and open it in a private window (Ctrl+Shift+N in Edge or Chrome). Whoever has it can see the page and cannot download anything: that is how a draft is.
2. Read it on a phone and on a computer, once in each language.
3. For somebody who has to try the game before the day, send them the zip yourself, or make the page **Restricted** and give them a download key.
4. A page that is not Public, or has no cover or no file, does not show in the site's search. The first page of somebody who sells waits some business days for a person to look at it, counted from the day it goes Public, not while it is a draft. So it goes Public about a week before the festival opens.

## The second door: GitHub Releases

The same day and never before it, because the festival wants a game that was not out anywhere. In the repository: Releases, "Draft a new release", and **Save draft** until the day.

| Box | What goes in it |
| --- | --- |
| Tag | `v1.0`, on the commit the zip was made from. It is put on the day ("The day, in order", step 4, in [README.md](README.md)): in January leave the box empty, or as GitHub lets you save it |
| Title | `90 Millas 1.0` |
| Text | the one below |
| Files | none in January. On the day, the same zip as itch.io's, not another made later |

> **90 Millas**, un roguelite de supervivencia para 1 a 4 balseros. Para Windows 10 y 11 de 64 bits. Baja el zip de aquí abajo (no el que dice "Source code"), saca la carpeta y abre «90 Millas.exe». Lo demás está en LEAME.txt. La página del juego, con el tráiler: [enlace de itch.io]. Los fallos se cuentan ahí o, si no te abre, aquí mismo en «Issues».
>
> **90 Millas**, a survival roguelite for 1 to 4 rafters. For 64-bit Windows 10 and 11. Download the zip below (not the one that says "Source code"), extract the folder and open "90 Millas.exe". The rest is in LEAME.txt, in English too. The game's page, with the trailer: [itch.io link]. Report what breaks there or, if it won't open for you, right here under "Issues".
