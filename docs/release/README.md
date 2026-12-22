# Releasing v1 on Windows

Nothing here is published. The accounts, the price and the "Public" button are the owner's.

- [page.es.md](page.es.md) and [page.en.md](page.en.md): the page's text, and what the store's form asks
- The trailer, the screenshots and the cover are filmed from the running game, never drawn by hand: see below

## Where

**itch.io, free, for v1. Steam waits for v2**, when joining through Steam exists. Read on 2026-12-22; look again before paying for anything.

| Place | It costs | Wait before it is up | For v1 |
| --- | --- | --- | --- |
| [itch.io](https://itch.io/docs/creators/faq) | nothing; on a sale you choose its share (10% by default) | none by its link; a new account waits days or more to show in search | **yes**: a private draft until the day, no company, a tip box if wanted |
| [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) | nothing | none | **yes, as the second door**: the same zip, the same day, linked from the page for whoever cannot get it from itch.io |
| [Microsoft Store](https://learn.microsoft.com/en-us/windows/apps/get-started/sign-up) | nothing | about three business days | later, maybe: it signs the program for free, but wants another package and little swearing |
| [Steam](https://partner.steamgames.com/doc/gettingstarted/appfee) | $100 a game, back only after $1,000 of sales | 30 days from the payment, the Coming Soon page two weeks, reviews of days to weeks | not yet: its reviewers try online play, and today that needs an open port on the router |
| [Epic](https://store.epicgames.com/distribution/revenue-programs/revenue-share) | $100 a game | not published | no |

- **When.** itch.io holds [its own festival in late February 2027](https://itch.io/jam/new-games-demos-and-more), after Steam cancelled the one it had then. Entries close on February 15, a private draft can enter, and it wants games never released before. So the page is made ready and stays private until then.
- **Free**, because these places take no money from some of the players the game is about, and because it spares v1 the tax papers and the refunds. Keep the zip small: not everybody's connection is good.
- **Steam's calendar.** The next Next Fest is [June 14 to 21, 2027](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027) (register by April 25, demo in by May 17). A game gets one, ever, and must not be out on Steam yet. Whether a free release elsewhere counts against it is not clear from the pages read: ask Valve.
- **AI is declared** on itch.io and on Steam: art, sound, text and code were made with its help, and nothing is generated during play. On itch.io that takes the game out of the "No AI" filter. Saying otherwise can get a page hidden.
- **The name** clashes with no other game we found, but alone a search brings up a 2007 record: always write the subtitle beside it.

## The pictures

```
python3 -I tools/page/page.py --godot godot              # everything, about ten minutes a language
python3 -I tools/page/page.py --godot godot --only shots  # or trailer, or covers
```

It writes `build/page/` (not in git): `trailer-es.mp4`, `trailer-en.mp4`, `shots/<language>/` and `covers/`. What is shown, in which order and with which words is `tools/page/cut.json`; the scenes themselves are `game/tests/manual/vidriera_tomas.gd`. After any change of art, sound or text, run it again.

## What is left

In the repository:

- [ ] The credits and the licence texts a player gets, put right (change `las-cuentas-claras`)
- [ ] The final trailer, screenshots and cover, once the art and music of the last pass are in main
- [ ] The first start in the computer's own language, so an English speaker does not land in Spanish
- [ ] The version: `config/version` in `game/project.godot` goes from 0.1 to 1.0 on the build that goes out

By a person:

- [ ] The one sitting in [PLAYTEST.md](../PLAYTEST.md), with a friend in another house
- [ ] The zip opened on a Windows computer that never saw the game, as a player would: the warning, the first start, the sound
- [ ] The itch.io account, and the name that goes on the page as its maker
- [ ] The page as a private draft, read on a phone and on a computer by one Spanish and one English speaker
- [ ] Comments closed the first days, or somebody to read them: the subject brings out politics
- [ ] The draft entered in the festival by February 15, then Public when it opens

Not needed for v1: signing the program. Without it Windows warns at the first start, and the page says what to press. [Microsoft's signing](https://learn.microsoft.com/windows/apps/package-and-deploy/smartscreen-reputation) is $9.99 a month for a person in the United States or Canada, prints that person's legal name on the program, and the warning still takes weeks to go.
