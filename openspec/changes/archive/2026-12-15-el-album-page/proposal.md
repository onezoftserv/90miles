# Proposal: el-album-page

## Why

el-album keeps the creatures met across runs but shows only a count on the summary screen. Don't Starve Together's scrapbook is a page you open and fill: blank slots for what you have not met pull you towards it. The libreta page is where our notes already live, so the album goes there.

## What Changes

- The libreta page (run menu, "Libreta") lists the album after the notes: a heading "Álbum · N de M", then one row per creature kind that has a sight line, in catalog order.
- A kind met shows its name and the line said when it was first seen, with "(cazado)" once one was killed. A kind never met shows "· ¿...? To'avía no lo has visto." in faded ink.
- `Perfil.album_listing(locale)` builds the rows. Read-only and local: nothing is sent.

## Solo

Works the same for one player offline; `test_el_album_page.gd` has exactly one player.

## Calls made without the owner

1. Unmet kinds are counted and hinted, not named: a name would spoil the first meeting, a blank slot invites it.
2. No pictures yet: the page is text like the rest of the libreta. Drawn portraits are an art task.
3. The listing lives on `Perfil`, not on `AlbumKeeper`: the page naming the keeper's class made a load cycle through the island scenes.
