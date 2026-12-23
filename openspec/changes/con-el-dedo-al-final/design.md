# Design

**Reference games.** Shattered Pixel Dungeon plays on phones, and its end-of-run window (`WndRanking`, from memory) is a small page with tabs and one big button. Borrowed: the way on is a button apart from the pages. Rejected: tabs, because the list here is one story read from the player outwards, and scrolling it costs a finger nothing. Brogue CE and DCSS print a page of text. Don't Starve Together puts what the run earned over two buttons (from memory).

**D1. The doors at the right.** Five buttons in the large letters are 640 pixels wide and do not fit a row. Two rows would take 36 pixels from the list. At the right they take a sixth of its width, which only makes some lines wrap once more.

**D2. The extras scroll.** Heading, journey and totals are what a player looks for first and stay. Companions, texts and album are the least read and need a whole line in the large letters.

**D3. The libreta turns its own leaves.** It is written down two leaves and turns them when they are full (`la-libreta-de-vuelta`), and it measures what it writes, so in the large letters it only turns more often. The phone gives it nothing but the letters of the line that says to press. A press writes the next line wherever it lands, as before, so nobody has to scroll it.
