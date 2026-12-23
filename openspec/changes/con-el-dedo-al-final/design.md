# Design

**Reference games.** Shattered Pixel Dungeon plays on phones, and its end-of-run window (`WndRanking`, from memory) is a small page with tabs and one big button. Borrowed: the way on is a button apart from the pages. Rejected: tabs, because the list here is one story read from the player outwards, and scrolling it costs a finger nothing. Brogue CE and DCSS print a page of text. Don't Starve Together puts what the run earned over two buttons (from memory).

**D1. The doors at the right.** Five buttons in the large letters are 640 pixels wide and do not fit a row. Two rows would take 36 pixels from the list. At the right they take a sixth of its width, which only makes some lines wrap once more.

**D2. The extras scroll.** Heading, journey and totals are what a player looks for first and stay. Companions, texts and album are the least read and need a whole line in the large letters.

**D3. One size for the libreta.** On a computer the card grows with each line, and the longest libreta just fits. In the large letters it is 420 pixels high. The card has one size from the start, so it does not jump, and the list under it follows the last line. A press writes the next line wherever it lands, as before, so nobody has to scroll it.
