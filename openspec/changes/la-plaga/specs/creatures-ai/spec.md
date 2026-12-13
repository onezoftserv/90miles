## ADDED Requirements

### Requirement: Clouds of biting things at dusk
At dusk a cloud of mosquitoes SHALL hang over the brush and a cloud of jejenes may hang over the beach. A player standing inside a cloud SHALL lose its meters a second (mosquitoes: energy and Ánimo; jejenes: Ánimo) and never health. A player in the water, or covered by a lit fire's light, SHALL be left alone. The clouds SHALL go when night falls, and cannot be struck.

#### Scenario: A lone player waits for night in the brush
- **GIVEN** one offline player on the coast cay at dusk
- **WHEN** they stand ten seconds in a mosquito cloud
- **THEN** they lose about 5 energy and 5 Ánimo, and no health

#### Scenario: A fire keeps them off
- **GIVEN** a lone player in a mosquito cloud beside a lit fire
- **WHEN** time passes
- **THEN** their meters do not drop from the cloud
