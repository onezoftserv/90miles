## ADDED Requirements

### Requirement: The floating cooler's look and the can's icon
The floating cooler SHALL be drawn on every peer with the closed cooler's own 16×16 icon, on its cell over the water, bobbing 1 px up and down on a slow loop, with a thin ring of foam at the waterline and no ground shadow; it is drawn over the sea and under a swimmer, and it is gone the moment the cooler is taken. No new picture is made for it. The can of beer SHALL have its own hand-drawn 16×16 icon in the master palette: a plain can with a pull tab and a coloured band, no brand, no logo and no lettering, with a silhouette no other item's icon shares. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: Solo, it bobs
- **GIVEN** one offline player on an island where the cooler floats
- **WHEN** its drawing is read over two seconds
- **THEN** it is the closed cooler's icon on the cooler's cell, rising and falling by 1 px, and it draws no shadow

#### Scenario: The can's icon
- **GIVEN** the item icons
- **WHEN** the can of beer's icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette
