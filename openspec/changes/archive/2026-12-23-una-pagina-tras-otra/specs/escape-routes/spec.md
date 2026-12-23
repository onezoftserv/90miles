## MODIFIED Requirements

### Requirement: A found route's hint
When the host finds a route on an island, every peer still on the island SHALL show on its notice row the hint of the island chain's row for that route (a handmade island: the first chain row, by chain id, that names the route with a hint), in pages of at most two rows of the notice, 6 s each, as few as hold it and about as long as each other, so none is left with a last word alone. It SHALL wait for what the row is already saying (inventory-hud "Pages wait their turn"). A route SHALL be told once per island. A route with no hint SHALL show nothing.

#### Scenario: The pod at dawn
- **GIVEN** exactly one offline player on an island offering the dolphins
- **WHEN** they find the pod at dawn
- **THEN** the notice row shows "Al amanecer, si 'tá claro, los delfines pasan por la orilla de la balsa."

#### Scenario: A line one word too long
- **GIVEN** exactly one offline player and a line one word longer than a page
- **WHEN** it shows
- **THEN** its two pages are about as long as each other, broken at the end of a sentence when one lies near

#### Scenario: Two ways off found at once
- **GIVEN** exactly one offline player who finds a second route while the first one's hint is on show
- **WHEN** the row goes on
- **THEN** they read the rest of the first hint, and then the second
