# Spec Delta

## ADDED Requirements

### Requirement: Marisol is drawn seven months pregnant
Marisol SHALL be drawn on a panza figure: the grown woman with a belly laid on every walk frame. In profile it SHALL stand 2 px in front of her waist at rest, never behind a grown woman's front, behind an arm swung in front, and on her lap when seated. From the front her shirt's hem SHALL dip over it, and from behind she is the grown woman. Her parts SHALL name that figure, and no other look or lobby choice wears them. Drawing only.

#### Scenario: Marisol on the sandbar, solo
- **GIVEN** one offline player, and a run whose companion lot stands Marisol under her palm on the sandbar
- **WHEN** her figure is drawn
- **THEN** it is her own look on the panza figure, her shirt's hem dips over the belly from the front, and in profile the belly stands 2 px in front of a grown woman's front

#### Scenario: Only the belly changes
- **WHEN** a panza part is compared with the grown part it comes from
- **THEN** every changed walk pixel is a pixel of the recipe's belly moved by its frame's bob, no pixel of a swung arm changes, and the frames from behind are the grown ones

#### Scenario: Seated
- **WHEN** her crouch cells are drawn
- **THEN** the belly rests on her lap at least 2 px in front of a seated grown woman, and her knees and feet are the grown ones

#### Scenario: A part on the wrong figure
- **WHEN** a look mixes a panza part with a grown part
- **THEN** the composed look lists the mismatch among its fallbacks

#### Scenario: The recipe rebuilds her
- **WHEN** the companions tool runs from its recipe with no pack present
- **THEN** it writes her body, her outfit and her headwrap byte for byte
