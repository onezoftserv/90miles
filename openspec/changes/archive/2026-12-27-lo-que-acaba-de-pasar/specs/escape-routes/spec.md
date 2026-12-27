## MODIFIED Requirements

### Requirement: A found route's hint
When the host finds a route on an island, every peer still on the island SHALL show on its notice row the hint of the island chain's row for that route (a handmade island: the first chain row, by chain id, that names the route with a hint), in pages of at most two rows of the notice, each for the time that inventory-hud "Pages wait their turn" gives it, as few as hold it and about as long as each other, so none is left with a last word alone. It SHALL wait for what the row is already saying (inventory-hud "Pages wait their turn"). It SHALL be told once per run ("A way out is taught once"). A route with no hint SHALL show nothing. A hint that speaks of the hurricane as over (`hint_after_storm`) SHALL wait until it has passed on an island that has one, and then be told.

#### Scenario: The pod at dawn
- **GIVEN** exactly one offline player on an island offering the dolphins
- **WHEN** they find the pod at dawn
- **THEN** the notice row shows "Al amanecer, si 'tá claro, los delfines pasan por la orilla de la balsa. Con fuerza pa' nadar te vas con ellos, que con esa gente no se mete ni el tiburón."

#### Scenario: Solo, the wind after the hurricane
- **GIVEN** exactly one offline player who finds the sail's route on the storm key before the hurricane
- **WHEN** the hurricane has been warned, and then has passed
- **THEN** nothing is said of that route's wind until it has passed, and then its hint shows

#### Scenario: A line one word too long
- **GIVEN** exactly one offline player and a line one word longer than a page
- **WHEN** it shows
- **THEN** its two pages are about as long as each other, broken at the end of a sentence when one lies near

#### Scenario: Two ways off found at once
- **GIVEN** exactly one offline player who finds a second route while the first one's hint is on show
- **WHEN** the row goes on
- **THEN** they read the rest of the first hint, and then the second
